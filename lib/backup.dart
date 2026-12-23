import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'app_lock.dart';
import 'state.dart';

/// Backup file layout (version 1), gzip-compressed UTF-8 text, one JSON
/// object per line so photos can be streamed one at a time:
///
///   {"format":"mama-journey-backup","version":1,"createdAt":…,
///    "photoCount":n,"data":{…journal JSON…}}
///   {"photo":"<uuid>.jpg","jpeg":"<base64>"}   (one line per photo)
///
/// A password-protected file wraps those bytes in the native AES-256 +
/// HMAC-SHA256 envelope (see BackupCrypto.kt); it is detected by its magic.
enum BackupError {
  unavailable,
  invalidFile,
  newerVersion,
  wrongPassword,
  failed,
}

class BackupException implements Exception {
  final BackupError error;
  const BackupException(this.error);
  @override
  String toString() => 'BackupException($error)';
}

class PickedBackup {
  final File file;
  final bool encrypted;
  const PickedBackup(this.file, this.encrypted);
}

class ParsedBackup {
  final DateTime createdAt;
  final Map<String, dynamic> data;
  final Directory? photos;
  final int photoCount;
  const ParsedBackup(
      {required this.createdAt,
      required this.data,
      required this.photos,
      required this.photoCount});
  String get name => data['name'] as String? ?? '';
  DateTime? get dueDate => DateTime.tryParse(data['dueDate'] as String? ?? '');
  int get entryCount =>
      ['logs', 'vitals', 'kickHistory', 'contractions', 'glucoseReadings']
          .map((k) => (data[k] as List?)?.length ?? 0)
          .fold(0, (a, b) => a + b) +
      ((data['daily'] as List?)?.length ?? 0);
}

class BackupService {
  static const channel = MethodChannel('com.mitora.mama_journey/backup');
  static const format = 'mama-journey-backup';
  static const version = 1;
  static const extension = 'mamabackup';
  static const _maxPhotoBytes = 30 * 1024 * 1024;

  final MamaState state;
  final Future<Directory> Function()? workDirOverride;
  const BackupService(this.state, {this.workDirOverride});

  static bool get supported => Platform.isAndroid;

  Future<Directory> _workDir() async {
    if (workDirOverride != null) return workDirOverride!();
    try {
      final path = await channel.invokeMethod<String>('workDir');
      if (path == null || path.isEmpty)
        throw const BackupException(BackupError.unavailable);
      return Directory(path);
    } on MissingPluginException {
      throw const BackupException(BackupError.unavailable);
    }
  }

  static String fileNameFor(DateTime d) =>
      'mama-journey-${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}.$extension';

  /// Writes an unencrypted backup of the current data into [dir].
  Future<File> writeBackupFile(Directory dir, {DateTime? now}) async {
    final created = now ?? DateTime.now();
    final data = state.backupData();
    final photoFiles = <String, File>{};
    for (final p in state.photos) {
      try {
        final f = await state.photoStore.file(p.fileName);
        if (await f.exists()) photoFiles[p.fileName] = f;
      } catch (_) {
        // A photo that cannot be read is left out; the journal still saves.
      }
    }
    final out = File('${dir.path}${Platform.pathSeparator}backup.gz');
    final sink = out.openWrite();
    final gz = gzip.encoder.startChunkedConversion(sink);
    void line(Map<String, dynamic> j) =>
        gz.add(utf8.encode('${jsonEncode(j)}\n'));
    try {
      line({
        'format': format,
        'version': version,
        'createdAt': created.toIso8601String(),
        'photoCount': photoFiles.length,
        'data': data,
      });
      for (final e in photoFiles.entries) {
        line({
          'photo': e.key,
          'jpeg': base64Encode(await e.value.readAsBytes())
        });
      }
    } finally {
      gz.close();
      await sink.done;
    }
    return out;
  }

  /// Creates a backup and lets the user choose where to save it.
  /// Returns false when the user cancels the save dialog.
  Future<bool> export({String? password}) async {
    final dir = await _workDir();
    File? file;
    try {
      file = await writeBackupFile(dir);
      final saved =
          await AppLock.external(() => channel.invokeMethod<bool>('save', {
                'path': file!.path,
                'fileName': fileNameFor(DateTime.now()),
                'password':
                    (password == null || password.isEmpty) ? null : password,
              }));
      return saved == true;
    } on PlatformException {
      throw const BackupException(BackupError.failed);
    } on MissingPluginException {
      throw const BackupException(BackupError.unavailable);
    } on FileSystemException {
      throw const BackupException(BackupError.failed);
    } finally {
      await _delete(file);
    }
  }

  /// Lets the user pick a backup file. Returns null when cancelled.
  Future<PickedBackup?> pick() async {
    await _workDir();
    try {
      final r = await AppLock.external(
          () => channel.invokeMapMethod<String, dynamic>('open'));
      if (r == null) return null;
      return PickedBackup(File(r['path'] as String), r['encrypted'] == true);
    } on PlatformException {
      throw const BackupException(BackupError.invalidFile);
    } on MissingPluginException {
      throw const BackupException(BackupError.unavailable);
    }
  }

  /// Decrypts a password-protected backup into a plain file.
  Future<File> decrypt(PickedBackup picked, String password) async {
    try {
      final path = await channel.invokeMethod<String>(
          'decrypt', {'path': picked.file.path, 'password': password});
      if (path == null) throw const BackupException(BackupError.invalidFile);
      return File(path);
    } on PlatformException catch (e) {
      throw BackupException(e.code == 'WRONG_PASSWORD'
          ? BackupError.wrongPassword
          : BackupError.invalidFile);
    }
  }

  /// Reads and validates a plain backup. Photos are written to a staging
  /// directory; the current data is not touched.
  Future<ParsedBackup> read(File plain) async {
    final lines = plain
        .openRead()
        .transform(gzip.decoder)
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    Map<String, dynamic>? header;
    Directory? staged;
    var photoCount = 0;
    final seen = <String>{};
    try {
      await for (final raw in lines) {
        if (raw.trim().isEmpty) continue;
        final j = jsonDecode(raw);
        if (j is! Map) throw const FormatException('Not an object');
        if (header == null) {
          if (j['format'] != format || j['data'] is! Map)
            throw const FormatException('Not a Mamá Journey backup');
          final v = j['version'];
          if (v is! int) throw const FormatException('No version');
          if (v > version)
            throw const BackupException(BackupError.newerVersion);
          header = Map<String, dynamic>.from(j);
          try {
            staged = await state.photoStore.stagingDirectory();
          } on MissingPluginException {
            staged = null;
          }
          continue;
        }
        final name = j['photo'];
        final b64 = j['jpeg'];
        if (name is! String || b64 is! String)
          throw const FormatException('Bad photo entry');
        if (!PhotoStore.validFileName(name) || !seen.add(name)) continue;
        if (seen.length > PhotoStore.maxPhotoCount) continue;
        final bytes = base64Decode(b64);
        if (bytes.isEmpty || bytes.length > _maxPhotoBytes) continue;
        if (staged != null) {
          await File('${staged.path}${Platform.pathSeparator}$name')
              .writeAsBytes(bytes, flush: true);
        }
        photoCount++;
      }
    } on BackupException {
      await _deleteDir(staged);
      rethrow;
    } catch (_) {
      await _deleteDir(staged);
      throw const BackupException(BackupError.invalidFile);
    }
    if (header == null) throw const BackupException(BackupError.invalidFile);
    final data = Map<String, dynamic>.from(header['data'] as Map);
    if (DateTime.tryParse(data['dueDate'] as String? ?? '') == null) {
      await _deleteDir(staged);
      throw const BackupException(BackupError.invalidFile);
    }
    return ParsedBackup(
      createdAt: DateTime.tryParse(header['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      data: data,
      photos: staged,
      photoCount: photoCount,
    );
  }

  /// Replaces the current data with [backup].
  Future<bool> apply(ParsedBackup backup) async {
    final ok = await state.restoreBackup(backup.data, backup.photos);
    if (!ok) await _deleteDir(backup.photos);
    return ok;
  }

  Future<void> discard(ParsedBackup? backup) => _deleteDir(backup?.photos);

  /// Removes temporary copies; backups hold private health data.
  Future<void> cleanup(Iterable<File?> files) async {
    for (final f in files) {
      await _delete(f);
    }
  }

  static Future<void> _delete(File? f) async {
    try {
      if (f != null && await f.exists()) await f.delete();
    } catch (_) {}
  }

  static Future<void> _deleteDir(Directory? d) async {
    try {
      if (d != null && await d.exists()) await d.delete(recursive: true);
    } catch (_) {}
  }
}

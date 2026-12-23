import 'dart:io';
import 'package:flutter/services.dart';
import 'app_lock.dart';

/// Photo bytes are kept outside SharedPreferences in the app-private directory.
/// Only safe basenames are persisted; an iOS container path can change.
class PhotoStore {
  static const channel = MethodChannel('com.mitora.mama_journey/photos');
  static const maxPhotoCount = 300;
  final Future<Directory> Function()? directoryOverride;
  final Future<String?> Function()? pickerOverride;
  const PhotoStore({this.directoryOverride, this.pickerOverride});

  static bool validFileName(String name) =>
      RegExp(r'^[a-zA-Z0-9_-]{1,100}\.jpg$').hasMatch(name);
  Future<Directory> directory() async {
    if (directoryOverride != null) return directoryOverride!();
    final path = await channel.invokeMethod<String>('directory');
    if (path == null || path.isEmpty)
      throw StateError('Photo storage unavailable');
    return Directory(path);
  }

  Future<File> file(String name) async {
    if (!validFileName(name)) throw ArgumentError('Invalid photo filename');
    final dir = await directory();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }

  Future<String?> pick() async {
    final name = pickerOverride != null
        ? await pickerOverride!()
        : await AppLock.external<String?>(
            () => channel.invokeMethod<String>('pick'));
    if (name == null) return null;
    if (!validFileName(name)) throw StateError('Invalid imported photo');
    final f = await file(name);
    if (!await f.exists() || await f.length() == 0)
      throw StateError('Photo unavailable');
    return name;
  }

  Future<void> remove(String name) async {
    final f = await file(name);
    if (await f.exists()) await f.delete();
  }

  /// On cold start no pending pickers exist, so discard files left behind by
  /// an interrupted import. Do not call when metadata failed to restore.
  Future<void> collectOrphans(Set<String> retained) async {
    if (directoryOverride == null && !Platform.isAndroid && !Platform.isIOS)
      return;
    try {
      final d = await directory();
      if (!await d.exists()) return;
      await for (final e in d.list(followLinks: false)) {
        final name = e.uri.pathSegments.last;
        if (e is File && validFileName(name) && !retained.contains(name))
          await e.delete();
      }
    } on MissingPluginException {
      if (directoryOverride != null) rethrow;
    }
  }

  /// A fresh, empty sibling of [directory] for photos read from a backup.
  /// Being on the same volume lets [replaceAll] swap it in with a rename.
  Future<Directory> stagingDirectory() async {
    final dir = await directory();
    final staged = Directory('${dir.path}_incoming');
    if (await staged.exists()) await staged.delete(recursive: true);
    return staged.create(recursive: true);
  }

  /// Swaps the photo directory for [staged]. The old photos are only deleted
  /// after the new directory is in place; on failure they are put back.
  Future<void> replaceAll(Directory staged) async {
    if (directoryOverride == null && !Platform.isAndroid && !Platform.isIOS)
      throw MissingPluginException('No native photo storage');
    final dir = await directory();
    final previous = Directory('${dir.path}_previous');
    if (await previous.exists()) await previous.delete(recursive: true);
    if (await dir.exists()) await dir.rename(previous.path);
    try {
      if (await staged.exists()) {
        await staged.rename(dir.path);
      } else {
        await dir.create(recursive: true);
      }
    } catch (_) {
      if (await previous.exists() && !await dir.exists())
        await previous.rename(dir.path);
      rethrow;
    }
    if (await previous.exists()) await previous.delete(recursive: true);
  }

  Future<void> clear() async {
    if (directoryOverride == null && !Platform.isAndroid && !Platform.isIOS)
      return;
    try {
      final d = await directory();
      if (await d.exists()) await d.delete(recursive: true);
    } on MissingPluginException {
      // Unit/widget tests and unsupported platforms cannot own a native directory.
      if (directoryOverride != null) rethrow;
    }
  }
}

class MemoryPhoto {
  final String id, fileName, category, note;
  final DateTime date;
  final int? week;
  const MemoryPhoto(
      {required this.id,
      required this.fileName,
      required this.category,
      required this.note,
      required this.date,
      this.week});
  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'category': category,
        'note': note,
        'date': date.toIso8601String(),
        'week': week
      };
  static MemoryPhoto? tryFromJson(Object? raw) {
    try {
      final j = Map<String, dynamic>.from(raw as Map);
      final id = j['id'] as String;
      final file = j['fileName'] as String;
      final category = j['category'] as String;
      final date = DateTime.parse(j['date'] as String);
      final week = j['week'] as int?;
      if (id.isEmpty ||
          !PhotoStore.validFileName(file) ||
          !['bump', 'scan', 'memory'].contains(category) ||
          (week != null && (week < 0 || week > 42))) return null;
      return MemoryPhoto(
          id: id,
          fileName: file,
          category: category,
          note: j['note'] as String? ?? '',
          date: date,
          week: week);
    } catch (_) {
      return null;
    }
  }
}

import 'translations_extra.dart';

/// English is the stable message key. Nontranslated content falls back to
/// the English original rather than displaying a blank or fabricated string.
/// Column order: English, Spanish, Portuguese, French, German, Indonesian, Hindi.
/// The catalog is offline; no network or translation service is involved.
const _locales = ['es', 'pt', 'fr', 'de', 'id', 'hi'];

/// Template count, for checks that extra languages cover every template.
int get translationTemplateCount => _templates.length;

/// English keys of the catalog, for completeness checks.
Iterable<String> get translationKeys => _messages.keys;
final Map<String, List<String>> _messages = {
  for (final line in _catalog.trim().split('\n'))
    if (line.split('|').length == 7)
      line.split('|').first.replaceAll(r'\n', '\n'): line
          .split('|')
          .skip(1)
          .map((v) => v.replaceAll(r'\n', '\n'))
          .toList(),
};

String translatedText(String locale, String english) {
  final extra = extraMessages[locale];
  if (extra != null) {
    final exact = extra[english];
    if (exact != null && exact.isNotEmpty) return exact;
    return _fromTemplate(english, (j) {
      final list = extraTemplates[locale]!;
      return j < list.length ? list[j] : '';
    });
  }
  final i = _locales.indexOf(locale);
  if (i < 0) return english;
  final exact = _messages[english];
  if (exact != null && exact[i].isNotEmpty) return exact[i];
  return _fromTemplate(english, (j) => _templates[j].$2[i]);
}

/// Only fixed, numeric app templates are matched; user-entered text is never
/// transformed by regex or sent elsewhere.
String _fromTemplate(String english, String Function(int index) pick) {
  for (var j = 0; j < _templates.length; j++) {
    final match = _templates[j].$1.firstMatch(english);
    if (match == null) continue;
    var result = pick(j);
    if (result.isEmpty) return english;
    for (var n = 1; n <= match.groupCount; n++) {
      result = result.replaceAll('{$n}', match.group(n)!);
    }
    return result;
  }
  return english;
}

final _templates = <(RegExp, List<String>)>[
  (
    RegExp(r'^Read (\d+)/(\d+)$'),
    [
      'Leídos {1}/{2}',
      'Lidos {1}/{2}',
      'Lus {1}/{2}',
      'Gelesen {1}/{2}',
      'Dibaca {1}/{2}',
      'पढ़े {1}/{2}'
    ]
  ),
  (
    RegExp(r'^Reading for week (\d+)$'),
    [
      'Lecturas de la semana {1}',
      'Leituras da semana {1}',
      'À lire en semaine {1}',
      'Lesestoff für Woche {1}',
      'Bacaan minggu {1}',
      'सप्ताह {1} के लिए पढ़ें'
    ]
  ),
  (
    RegExp(r'^(\d+)/(\d+) sections filled$'),
    [
      '{1}/{2} secciones completas',
      '{1}/{2} seções preenchidas',
      '{1}/{2} sections remplies',
      '{1}/{2} Abschnitte ausgefüllt',
      '{1}/{2} bagian terisi',
      '{1}/{2} भाग भरे'
    ]
  ),
  (
    RegExp(r'^In (\d+) days$'),
    [
      'En {1} días',
      'Em {1} dias',
      'Dans {1} jours',
      'In {1} Tagen',
      '{1} hari lagi',
      '{1} दिन में'
    ]
  ),
  (
    RegExp(r'^(\d+) to ask$'),
    [
      '{1} por preguntar',
      '{1} para perguntar',
      '{1} à poser',
      '{1} offen',
      '{1} belum ditanyakan',
      '{1} पूछने हैं'
    ]
  ),
  (
    RegExp(r'^(\d+) memories$'),
    [
      '{1} recuerdos',
      '{1} lembranças',
      '{1} souvenirs',
      '{1} Erinnerungen',
      '{1} kenangan',
      '{1} यादें'
    ]
  ),
  (
    RegExp(r'^Now in week (\d+)$'),
    [
      'Ahora en la semana {1}',
      'Agora na semana {1}',
      'Semaine {1} en cours',
      'Jetzt in Woche {1}',
      'Sekarang minggu {1}',
      'अभी सप्ताह {1}'
    ]
  ),
  (
    RegExp(r'^(\d+) kicks$'),
    [
      '{1} patadas',
      '{1} chutes',
      '{1} coups',
      '{1} Tritte',
      '{1} tendangan',
      '{1} किक'
    ]
  ),
  (
    RegExp(r'^(\d+) favorites$'),
    [
      '{1} favoritos',
      '{1} favoritos',
      '{1} favoris',
      '{1} Favoriten',
      '{1} favorit',
      '{1} पसंदीदा'
    ]
  ),
  (
    RegExp(r'^(\d+) today$'),
    [
      '{1} hoy',
      '{1} hoje',
      '{1} aujourd’hui',
      '{1} heute',
      '{1} hari ini',
      'आज {1}'
    ]
  ),
  (
    RegExp(r'^(\d+)/(\d+) done$'),
    [
      '{1}/{2} hechas',
      '{1}/{2} feitas',
      '{1}/{2} faites',
      '{1}/{2} erledigt',
      '{1}/{2} selesai',
      '{1}/{2} पूरे'
    ]
  ),
  (
    RegExp(r'^(\d+)/(\d+) bought$'),
    [
      '{1}/{2} comprados',
      '{1}/{2} comprados',
      '{1}/{2} achetés',
      '{1}/{2} gekauft',
      '{1}/{2} dibeli',
      '{1}/{2} खरीदे'
    ]
  ),
  (
    RegExp(r'^(\d+) contacts$'),
    [
      '{1} contactos',
      '{1} contatos',
      '{1} contacts',
      '{1} Kontakte',
      '{1} kontak',
      '{1} संपर्क'
    ]
  ),
  (
    RegExp(r'^Picked for week (\d+)$'),
    [
      'Para tu semana {1}',
      'Para sua semana {1}',
      'Pour votre semaine {1}',
      'Für Woche {1}',
      'Pilihan minggu {1}',
      'सप्ताह {1} के लिए'
    ]
  ),
  (
    RegExp(r'^Week (\d+) · Trimester (\d+)$'),
    [
      'Semana {1} · Trimestre {2}',
      'Semana {1} · Trimestre {2}',
      'Semaine {1} · Trimestre {2}',
      'Woche {1} · Trimester {2}',
      'Minggu {1} · Trimester {2}',
      'सप्ताह {1} · तिमाही {2}'
    ]
  ),
  (
    RegExp(r'^(\d+) days old$'),
    ['{1} días de vida', '{1} dias de vida', '{1} jours', '{1} Tage alt', '{1} hari', '{1} दिन का']
  ),
  (
    RegExp(r'^(\d+) weeks old$'),
    ['{1} semanas de vida', '{1} semanas de vida', '{1} semaines', '{1} Wochen alt', '{1} minggu', '{1} सप्ताह का']
  ),
  (
    RegExp(r'^(\d+) months old$'),
    ['{1} meses de vida', '{1} meses de vida', '{1} mois', '{1} Monate alt', '{1} bulan', '{1} महीने का']
  ),
  (
    RegExp(r'^(\d+) days ago$'),
    [
      'hace {1} días',
      'há {1} dias',
      'il y a {1} jours',
      'vor {1} Tagen',
      '{1} hari lalu',
      '{1} दिन पहले'
    ]
  ),
  (
    RegExp(r'^(\d+) saved records$'),
    [
      '{1} registros guardados',
      '{1} registros salvos',
      '{1} dossiers enregistrés',
      '{1} gespeicherte Einträge',
      '{1} catatan tersimpan',
      '{1} सहेजे गए रिकॉर्ड'
    ]
  ),
  (
    RegExp(r'^Week (\d+)$'),
    [
      'Semana {1}',
      'Semana {1}',
      'Semaine {1}',
      'Woche {1}',
      'Minggu {1}',
      'सप्ताह {1}'
    ]
  ),
  (
    RegExp(r'^(\d+) weeks (\d+) days$'),
    [
      '{1} semanas y {2} días',
      '{1} semanas e {2} dias',
      '{1} sem. et {2} j.',
      '{1} Wo. {2} Tg.',
      '{1} minggu {2} hari',
      '{1} सप्ताह {2} दिन'
    ]
  ),
  (
    RegExp(r'^Today: (\d+) weeks (\d+) days$'),
    [
      'Hoy: {1} sem. {2} días',
      'Hoje: {1} sem. {2} dias',
      'Aujourd’hui : {1} sem. {2} j.',
      'Heute: {1} Wo. {2} Tg.',
      'Hari ini: {1} minggu {2} hari',
      'आज: {1} सप्ताह {2} दिन'
    ]
  ),
  (
    RegExp(r'^(\d+) days$'),
    ['{1} días', '{1} dias', '{1} jours', '{1} Tage', '{1} hari', '{1} दिन']
  ),
  (
    RegExp(r'^\+ (\d+) days$'),
    [
      '+ {1} días',
      '+ {1} dias',
      '+ {1} jours',
      '+ {1} Tage',
      '+ {1} hari',
      '+ {1} दिन'
    ]
  ),
  (
    RegExp(r'^Trimester (\d+)$'),
    [
      'Trimestre {1}',
      'Trimestre {1}',
      'Trimestre {1}',
      'Trimester {1}',
      'Trimester {1}',
      'तिमाही {1}'
    ]
  ),
  (
    RegExp(r'^(\d+) articles$'),
    [
      '{1} artículos',
      '{1} artigos',
      '{1} articles',
      '{1} Artikel',
      '{1} artikel',
      '{1} लेख'
    ]
  ),
  (
    RegExp(r'^(\d+) memories$'),
    [
      '{1} recuerdos',
      '{1} memórias',
      '{1} souvenirs',
      '{1} Erinnerungen',
      '{1} kenangan',
      '{1} यादें'
    ]
  ),
  (
    RegExp(r'^(\d+) min read$'),
    [
      '{1} min de lectura',
      '{1} min de leitura',
      '{1} min de lecture',
      '{1} Min. Lesezeit',
      '{1} menit baca',
      '{1} मिनट पढ़ें'
    ]
  ),
  (
    RegExp(r'^Intro page (\d+) of 3$'),
    [
      'Introducción {1} de 3',
      'Introdução {1} de 3',
      'Introduction {1} sur 3',
      'Einführung {1} von 3',
      'Pengenalan {1} dari 3',
      'परिचय {1} में से 3'
    ]
  ),
  (
    RegExp(r'^(\d+)/(\d+) completed$'),
    [
      '{1}/{2} completado',
      '{1}/{2} concluído',
      '{1}/{2} terminé',
      '{1}/{2} erledigt',
      '{1}/{2} selesai',
      '{1}/{2} पूर्ण'
    ]
  ),
  (
    RegExp(r'^(\d+)/(\d+) packed$'),
    [
      '{1}/{2} preparado',
      '{1}/{2} preparado',
      '{1}/{2} prêt',
      '{1}/{2} gepackt',
      '{1}/{2} dikemas',
      '{1}/{2} तैयार'
    ]
  ),
  (
    RegExp(r'^(\d+) readings$'),
    [
      '{1} registros',
      '{1} registros',
      '{1} mesures',
      '{1} Messungen',
      '{1} pengukuran',
      '{1} माप'
    ]
  ),
  (
    RegExp(r'^Too many attempts\. Try again in (\d+) seconds\.$'),
    [
      'Demasiados intentos. Inténtalo de nuevo en {1} segundos.',
      'Muitas tentativas. Tente novamente em {1} segundos.',
      'Trop de tentatives. Réessayez dans {1} secondes.',
      'Zu viele Versuche. Erneut versuchen in {1} Sekunden.',
      'Terlalu banyak percobaan. Coba lagi dalam {1} detik.',
      'बहुत ज़्यादा प्रयास। {1} सेकंड बाद फिर कोशिश करें।'
    ]
  ),
  (
    RegExp(r'^Wrong PIN\. (\d+) attempts left\.$'),
    [
      'PIN incorrecto. Quedan {1} intentos.',
      'PIN incorreto. Restam {1} tentativas.',
      'Code PIN incorrect. {1} tentatives restantes.',
      'Falsche PIN. Noch {1} Versuche.',
      'PIN salah. Sisa {1} percobaan.',
      'गलत PIN। {1} प्रयास बाकी।'
    ]
  ),
  (
    RegExp(
        r'^Includes your profile, journal, measurements, appointments and (\d+) photos\. Save it to Downloads, Google Drive or send it to another device\.$'),
    [
      'Incluye tu perfil, diario, medidas, citas y {1} fotos. Guárdalo en Descargas, Google Drive o envíalo a otro dispositivo.',
      'Inclui seu perfil, diário, medidas, consultas e {1} fotos. Salve em Downloads, Google Drive ou envie para outro dispositivo.',
      'Comprend votre profil, journal, mesures, rendez-vous et {1} photos. Enregistrez-la dans Téléchargements, Google Drive ou envoyez-la vers un autre appareil.',
      'Enthält Profil, Tagebuch, Messwerte, Termine und {1} Fotos. Speichere sie in Downloads, Google Drive oder sende sie an ein anderes Gerät.',
      'Berisi profil, jurnal, pengukuran, janji temu, dan {1} foto. Simpan ke Unduhan, Google Drive, atau kirim ke perangkat lain.',
      'इसमें आपकी प्रोफ़ाइल, जर्नल, माप, अपॉइंटमेंट और {1} फ़ोटो शामिल हैं। इसे Downloads, Google Drive में सहेजें या दूसरे डिवाइस पर भेजें।'
    ]
  ),
  (
    RegExp(r'^Due (\d{2}/\d{2}/\d{4})$'),
    [
      'Fecha prevista {1}',
      'Data prevista {1}',
      'Terme prévu {1}',
      'Termin {1}',
      'HPL {1}',
      'नियत तिथि {1}'
    ]
  ),
  (
    RegExp(r'^(\d+) photos$'),
    [
      '{1} fotos',
      '{1} fotos',
      '{1} photos',
      '{1} Fotos',
      '{1} foto',
      '{1} फ़ोटो'
    ]
  ),
  (
    RegExp(
        r'^Backup from (\d{2}/\d{2}/\d{4})\. Current data will be replaced\. This cannot be undone\.$'),
    [
      'Copia del {1}. Los datos actuales se reemplazarán. No se puede deshacer.',
      'Backup de {1}. Os dados atuais serão substituídos. Não é possível desfazer.',
      'Sauvegarde du {1}. Les données actuelles seront remplacées. Action irréversible.',
      'Sicherung vom {1}. Die aktuellen Daten werden ersetzt. Dies kann nicht rückgängig gemacht werden.',
      'Cadangan dari {1}. Data saat ini akan diganti. Tidak dapat dibatalkan.',
      '{1} का बैकअप। मौजूदा डेटा बदल दिया जाएगा। इसे पूर्ववत नहीं किया जा सकता।'
    ]
  ),
  (
    RegExp(r'^Routines: (\d+)/(\d+)$'),
    [
      'Rutinas: {1}/{2}',
      'Rotinas: {1}/{2}',
      'Routines : {1}/{2}',
      'Routinen: {1}/{2}',
      'Rutinitas: {1}/{2}',
      'रूटीन: {1}/{2}',
    ]
  ),
  (
    RegExp(r'^(\d+) entries$'),
    [
      '{1} registros',
      '{1} registros',
      '{1} entrées',
      '{1} Einträge',
      '{1} catatan',
      '{1} एंट्री',
    ]
  ),
  (
    RegExp(r'^Hello, (.+)!$'),
    [
      '¡Hola, {1}!',
      'Olá, {1}!',
      'Bonjour {1} !',
      'Hallo, {1}!',
      'Halo, {1}!',
      'नमस्ते, {1}!',
    ]
  ),
  (
    RegExp(r'^(\d+) days until due date$'),
    [
      'Faltan {1} días para la fecha probable de parto',
      'Faltam {1} dias para a data prevista do parto',
      'Plus que {1} jours avant le terme',
      'Noch {1} Tage bis zum Geburtstermin',
      '{1} hari lagi menuju HPL',
      'ड्यू डेट में {1} दिन बाकी',
    ]
  ),
  (
    RegExp(r'^(\d+) days past due date$'),
    [
      '{1} días después de la fecha probable de parto',
      '{1} dias após a data prevista do parto',
      '{1} jours après le terme',
      '{1} Tage über dem Geburtstermin',
      '{1} hari lewat HPL',
      'ड्यू डेट से {1} दिन ऊपर',
    ]
  ),
  (
    RegExp(r'^Based on: (.+)$'),
    [
      'Según: {1}',
      'Com base em: {1}',
      'Selon : {1}',
      'Basierend auf: {1}',
      'Berdasarkan: {1}',
      'आधार: {1}',
    ]
  ),
  (
    RegExp(r'^Week (\d+) · (\d+) days$'),
    [
      'Semana {1} · {2} días',
      'Semana {1} · {2} dias',
      'Semaine {1} · {2} jours',
      'Woche {1} · {2} Tage',
      'Minggu {1} · {2} hari',
      'हफ़्ता {1} · {2} दिन',
    ]
  ),
  (
    RegExp(r'^Due: (.+)$'),
    [
      'FPP: {1}',
      'DPP: {1}',
      'Terme : {1}',
      'ET: {1}',
      'HPL: {1}',
      'ड्यू डेट: {1}',
    ]
  ),
  (
    RegExp(r'^(\d+) expenses$'),
    [
      '{1} gastos',
      '{1} despesas',
      '{1} dépenses',
      '{1} Ausgaben',
      '{1} pengeluaran',
      '{1} ख़र्च',
    ]
  ),
  (
    RegExp(r'^(\d+)/(\d+) items completed$'),
    [
      '{1}/{2} elementos completados',
      '{1}/{2} itens concluídos',
      '{1}/{2} éléments terminés',
      '{1}/{2} erledigt',
      '{1}/{2} item selesai',
      '{1}/{2} पूरे हुए',
    ]
  ),
  (
    RegExp(r'^(\d+) days marked$'),
    [
      '{1} días marcados',
      '{1} dias marcados',
      '{1} jours cochés',
      '{1} Tage abgehakt',
      '{1} hari ditandai',
      '{1} दिन निशान लगे',
    ]
  ),
  (
    RegExp(r'^Starts: (.+)$'),
    [
      'Empieza: {1}',
      'Início: {1}',
      'Début : {1}',
      'Beginn: {1}',
      'Mulai: {1}',
      'शुरुआत: {1}',
    ]
  ),
  (
    RegExp(r'^New date: (.+)$'),
    [
      'Nueva fecha: {1}',
      'Nova data: {1}',
      'Nouvelle date : {1}',
      'Neues Datum: {1}',
      'Tanggal baru: {1}',
      'नई तारीख: {1}',
    ]
  ),
  (
    RegExp(r'^(\d+) days with mood entries$'),
    [
      '{1} días con registro de ánimo',
      '{1} dias com registro de humor',
      '{1} jours avec humeur notée',
      '{1} Tage mit Stimmungseintrag',
      '{1} hari dengan catatan suasana hati',
      '{1} दिन मूड दर्ज',
    ]
  ),
  (
    RegExp(r'^Charts group recorded values into (\d+)-day blocks; missing days are not zero\.$'),
    [
      'Los gráficos agrupan los valores registrados en bloques de {1} días; los días sin datos no cuentan como cero.',
      'Os gráficos agrupam os valores registrados em blocos de {1} dias; dias sem registro não contam como zero.',
      'Les graphiques regroupent les valeurs par blocs de {1} jours ; les jours manquants ne valent pas zéro.',
      'Diagramme fassen erfasste Werte in {1}-Tages-Blöcken zusammen; fehlende Tage zählen nicht als null.',
      'Grafik mengelompokkan nilai tercatat per {1} hari; hari kosong tidak dihitung nol.',
      'चार्ट दर्ज मानों को {1}-दिन के समूहों में दिखाते हैं; छूटे दिन शून्य नहीं गिने जाते।',
    ]
  ),
  (
    RegExp(r'^Self-rated severe: (\d+) days$'),
    [
      'Graves (autoevaluación): {1} días',
      'Graves (autoavaliação): {1} dias',
      'Sévères (auto-évalués) : {1} jours',
      'Selbst als stark eingestuft: {1} Tage',
      'Dinilai berat sendiri: {1} hari',
      'खुद आँका गंभीर: {1} दिन',
    ]
  ),
  (
    RegExp(r'^(\d+) symptoms$'),
    [
      '{1} síntomas',
      '{1} sintomas',
      '{1} symptômes',
      '{1} Beschwerden',
      '{1} gejala',
      '{1} लक्षण',
    ]
  ),
  (
    RegExp(r'^(\d+) pending appointments$'),
    [
      '{1} citas pendientes',
      '{1} consultas pendentes',
      '{1} rendez-vous à venir',
      '{1} offene Termine',
      '{1} jadwal kontrol mendatang',
      '{1} बाकी अपॉइंटमेंट',
    ]
  ),
  (
    RegExp(r'^Suggested week (\d+)$'),
    [
      'Semana sugerida {1}',
      'Semana sugerida {1}',
      'Semaine suggérée {1}',
      'Empfohlene Woche {1}',
      'Saran minggu {1}',
      'सुझाया गया हफ़्ता {1}',
    ]
  ),
  (
    RegExp(r'^Done (.+)$'),
    [
      'Hecho {1}',
      'Concluído {1}',
      'Fait {1}',
      'Erledigt {1}',
      'Selesai {1}',
      'पूरा {1}',
    ]
  ),
  (
    RegExp(r'^Goal (\d+)$'),
    [
      'Meta {1}',
      'Meta {1}',
      'Objectif {1}',
      'Ziel {1}',
      'Target {1}',
      'लक्ष्य {1}',
    ]
  ),
  (
    RegExp(r'^(\d+) movements$'),
    [
      '{1} movimientos',
      '{1} movimentos',
      '{1} mouvements',
      '{1} Bewegungen',
      '{1} gerakan',
      '{1} हलचलें',
    ]
  ),
  (
    RegExp(r'^(\d+) photos · (\d+) weeks$'),
    [
      '{1} fotos · {2} semanas',
      '{1} fotos · {2} semanas',
      '{1} photos · {2} semaines',
      '{1} Fotos · {2} Wochen',
      '{1} foto · {2} minggu',
      '{1} फ़ोटो · {2} हफ़्ते',
    ]
  ),
  (
    RegExp(r'^(\d+) photos for week (\d+)$'),
    [
      '{1} fotos de la semana {2}',
      '{1} fotos da semana {2}',
      '{1} photos pour la semaine {2}',
      '{1} Fotos für Woche {2}',
      '{1} foto untuk minggu {2}',
      'हफ़्ता {2} की {1} फ़ोटो',
    ]
  ),
  (
    RegExp(r'^(\d+) articles for your journey$'),
    [
      '{1} artículos para tu camino',
      '{1} artigos para sua jornada',
      '{1} articles pour votre parcours',
      '{1} Artikel für deine Reise',
      '{1} artikel untuk perjalananmu',
      'आपके सफ़र के लिए {1} लेख',
    ]
  ),
  (
    RegExp(r'^Baby at week (\d+)$'),
    [
      'Bebé en la semana {1}',
      'Bebê na semana {1}',
      'Bébé à la semaine {1}',
      'Baby in Woche {1}',
      'Bayi di minggu {1}',
      'हफ़्ता {1} में शिशु',
    ]
  ),
  (
    RegExp(r'^(\d+)-day free trial$'),
    [
      '{1} días de prueba gratis',
      '{1} dias de teste grátis',
      'Essai gratuit de {1} jours',
      '{1} Tage kostenlos testen',
      'Uji coba gratis {1} hari',
      '{1} दिन का मुफ़्त ट्रायल',
    ]
  ),
  (
    RegExp(r'^(.+)/month$'),
    [
      '{1}/mes',
      '{1}/mês',
      '{1}/mois',
      '{1}/Monat',
      '{1}/bulan',
      '{1}/महीना',
    ]
  ),
  (
    RegExp(r'^Save (\d+)%$'),
    [
      'Ahorra {1}%',
      'Economize {1}%',
      'Économisez {1} %',
      '{1} % sparen',
      'Hemat {1}%',
      '{1}% बचाएँ',
    ]
  ),
  (
    RegExp(r'^Free for (\d+) days\. Cancel before the trial ends and you will not be charged\.$'),
    [
      'Gratis durante {1} días. Cancela antes de que termine la prueba y no se te cobrará.',
      'Grátis por {1} dias. Cancele antes do fim do teste e você não será cobrada.',
      'Gratuit pendant {1} jours. Résiliez avant la fin de l’essai et vous ne serez pas débitée.',
      '{1} Tage kostenlos. Kündige vor Ende des Tests, dann wird dir nichts berechnet.',
      'Gratis selama {1} hari. Batalkan sebelum uji coba berakhir dan Bunda tidak akan dikenai biaya.',
      '{1} दिन तक मुफ़्त। ट्रायल ख़त्म होने से पहले रद्द करें, तो आपसे कोई शुल्क नहीं लिया जाएगा।',
    ]
  ),
  (
    RegExp(r'^Last (\d+) days · (\d+) logged$'),
    [
      'Últimos {1} días · {2} registros',
      'Últimos {1} dias · {2} registros',
      '{1} derniers jours · {2} enregistrements',
      'Letzte {1} Tage · {2} Einträge',
      '{1} hari terakhir · {2} tercatat',
      'पिछले {1} दिन · {2} दर्ज',
    ]
  ),
  (
    RegExp(r'^Most from (\d\d:\d\d) to (\d\d:\d\d)$'),
    [
      'Más entre {1} y {2}',
      'Mais entre {1} e {2}',
      'Surtout de {1} à {2}',
      'Meist von {1} bis {2}',
      'Paling banyak pukul {1}–{2}',
      'सबसे ज़्यादा {1} से {2}',
    ]
  ),
  (
    RegExp(r'^You logged the most between (\d\d:\d\d) and (\d\d:\d\d)\.$'),
    [
      'Registraste más entre {1} y {2}.',
      'Você registrou mais entre {1} e {2}.',
      'Vous avez noté le plus entre {1} et {2}.',
      'Am meisten hast du zwischen {1} und {2} eingetragen.',
      'Bunda paling banyak mencatat antara {1} dan {2}.',
      'आपने सबसे ज़्यादा {1} से {2} के बीच दर्ज किया।',
    ]
  ),
  (
    RegExp(r'^Duration of the last (\d+) \(seconds\)$'),
    [
      'Duración de las últimas {1} (segundos)',
      'Duração das últimas {1} (segundos)',
      'Durée des {1} dernières (secondes)',
      'Dauer der letzten {1} (Sekunden)',
      'Durasi {1} kontraksi terakhir (detik)',
      'पिछले {1} की अवधि (सेकंड)',
    ]
  ),
  (
    RegExp(r'^(\d+) h$'),
    [
      '{1} h',
      '{1} h',
      '{1} h',
      '{1} Std.',
      '{1} jam',
      '{1} घंटे',
    ]
  ),
  (
    RegExp(r'^(\d+) times a day: (.+)$'),
    [
      '{1} veces al día: {2}',
      '{1} vezes por dia: {2}',
      '{1} fois par jour : {2}',
      '{1}-mal täglich: {2}',
      '{1} kali sehari: {2}',
      'दिन में {1} बार: {2}',
    ]
  ),
  (
    RegExp(r'^End time must be after start time\. For now, one reminder at (\d\d:\d\d)\.$'),
    [
      'La hora de fin debe ser posterior a la de inicio. Por ahora, un recordatorio a las {1}.',
      'O horário final deve ser depois do inicial. Por enquanto, um lembrete às {1}.',
      'L\'heure de fin doit suivre l\'heure de début. Pour l\'instant, un rappel à {1}.',
      'Die Endzeit muss nach der Startzeit liegen. Vorerst eine Erinnerung um {1}.',
      'Waktu selesai harus setelah waktu mulai. Untuk sementara, satu pengingat pukul {1}.',
      'समाप्ति समय शुरुआत के बाद होना चाहिए। अभी {1} पर एक रिमाइंडर।',
    ]
  ),
  (
    RegExp(r'^Starts from week 28 \((.+)\)\.$'),
    [
      'Empieza desde la semana 28 ({1}).',
      'Começa na semana 28 ({1}).',
      'À partir de la semaine 28 ({1}).',
      'Ab Woche 28 ({1}).',
      'Mulai dari minggu ke-28 ({1}).',
      'सप्ताह 28 से शुरू ({1})।',
    ]
  ),
  (
    RegExp(r'^At (\d\d:\d\d)$'),
    [
      'A las {1}',
      'Às {1}',
      'À {1}',
      'Um {1}',
      'Pukul {1}',
      '{1} बजे',
    ]
  ),
  (
    RegExp(r'^Every (\d+) h, (\d\d:\d\d)–(\d\d:\d\d)$'),
    [
      'Cada {1} h, {2}–{3}',
      'A cada {1} h, {2}–{3}',
      'Toutes les {1} h, {2}–{3}',
      'Alle {1} Std., {2}–{3}',
      'Setiap {1} jam, {2}–{3}',
      'हर {1} घंटे, {2}–{3}',
    ]
  ),
  (
    RegExp(r'^(\d+) reminders on$'),
    [
      '{1} recordatorios activos',
      '{1} lembretes ativos',
      '{1} rappels activés',
      '{1} Erinnerungen aktiv',
      '{1} pengingat aktif',
      '{1} रिमाइंडर चालू',
    ]
  ),
  (
    RegExp(r'^Mamá will remind you to count movements at (\d\d:\d\d) every day, from week 28\.$'),
    [
      'Mamá te recordará contar los movimientos a las {1} cada día, desde la semana 28.',
      'Mamá vai lembrar você de contar os movimentos às {1} todos os dias, a partir da semana 28.',
      'Mamá vous rappellera de compter les mouvements à {1} chaque jour, dès la semaine 28.',
      'Mamá erinnert dich täglich um {1} ans Zählen der Bewegungen, ab Woche 28.',
      'Mamá akan mengingatkan Anda menghitung gerakan pukul {1} setiap hari, mulai minggu ke-28.',
      'Mamá सप्ताह 28 से रोज़ {1} बजे हलचल गिनने की याद दिलाएगा।',
    ]
  ),
  (
    RegExp(r'^Mamá will remind you every (\d+) h, from (\d\d:\d\d) to (\d\d:\d\d)\.$'),
    [
      'Mamá te recordará cada {1} h, de {2} a {3}.',
      'Mamá vai lembrar você a cada {1} h, das {2} às {3}.',
      'Mamá vous le rappellera toutes les {1} h, de {2} à {3}.',
      'Mamá erinnert dich alle {1} Std., von {2} bis {3}.',
      'Mamá akan mengingatkan setiap {1} jam, dari {2} sampai {3}.',
      'Mamá हर {1} घंटे, {2} से {3} तक याद दिलाएगा।',
    ]
  ),
  (
    RegExp(r'^Mamá will tell you at (\d\d:\d\d) on the first day of each week\.$'),
    [
      'Mamá te avisará a las {1} el primer día de cada semana.',
      'Mamá vai avisar às {1} no primeiro dia de cada semana.',
      'Mamá vous préviendra à {1} le premier jour de chaque semaine.',
      'Mamá meldet sich um {1} am ersten Tag jeder Woche.',
      'Mamá akan memberi tahu pukul {1} pada hari pertama setiap minggu.',
      'Mamá हर सप्ताह के पहले दिन {1} बजे बताएगा।',
    ]
  ),
];

const _catalog = r'''
Now|Ahora|Agora|Maintenant|Jetzt|Sekarang|अभी
due now|toca ahora|hora de fazer|à faire maintenant|jetzt fällig|saatnya|अब करें
Other tasks|Otras tareas|Outras tarefas|Autres tâches|Weitere Aufgaben|Tugas lain|अन्य काम
Mama|Mamá|Mamãe|Maman|Mama|Ibu|माँ
Ask about an epidural|Preguntar por la epidural|Perguntar sobre a peridural|Demander pour la péridurale|Nach PDA fragen|Tanyakan tentang epidural|एपिड्यूरल के बारे में पूछें
Ask about drug-free pain relief|Preguntar por alivio sin fármacos|Perguntar sobre alívio sem remédios|Demander des méthodes sans médicament|Nach Schmerzlinderung ohne Medikamente fragen|Tanyakan pereda nyeri tanpa obat|बिना दवा दर्द राहत के बारे में पूछें
Stay mobile during labour|Moverme durante el parto|Me movimentar no trabalho de parto|Pouvoir bouger pendant le travail|In den Wehen in Bewegung bleiben|Tetap bergerak saat persalinan|प्रसव के दौरान चलती-फिरती रहूँ
Skin-to-skin right after birth|Piel con piel al nacer|Pele a pele logo após o parto|Peau à peau dès la naissance|Hautkontakt direkt nach der Geburt|Kontak kulit segera setelah lahir|जन्म के तुरंत बाद त्वचा से त्वचा संपर्क
Early first feed|Primera toma temprana|Primeira mamada cedo|Première tétée précoce|Frühes erstes Stillen|Menyusui dini|जल्दी पहला स्तनपान
Ask about delayed cord clamping|Preguntar por pinzamiento tardío del cordón|Perguntar sobre clampeamento tardio|Demander le clampage retardé du cordon|Nach spätem Abnabeln fragen|Tanyakan penjepitan tali pusat tertunda|देर से नाल काटने के बारे में पूछें
Your day|Tu día|Seu dia|Votre journée|Dein Tag|Hari Anda|आपका दिन
Logged today|Registrado hoy|Registrado hoje|Noté aujourd’hui|Heute erfasst|Sudah dicatat hari ini|आज दर्ज किया
Not logged today|Sin registro hoy|Sem registro hoje|Rien noté aujourd’hui|Heute nicht erfasst|Belum dicatat hari ini|आज दर्ज नहीं
No readings yet|Aún sin mediciones|Ainda sem medições|Aucune mesure|Noch keine Messwerte|Belum ada pengukuran|अभी कोई माप नहीं
No upcoming visit|Sin citas próximas|Sem consultas próximas|Aucun rendez-vous prévu|Kein Termin geplant|Belum ada jadwal kunjungan|कोई आगामी मुलाकात नहीं
Visit today|Cita hoy|Consulta hoje|Rendez-vous aujourd’hui|Termin heute|Kunjungan hari ini|आज मुलाकात
Visit tomorrow|Cita mañana|Consulta amanhã|Rendez-vous demain|Termin morgen|Kunjungan besok|कल मुलाकात
today|hoy|hoje|aujourd’hui|heute|hari ini|आज
yesterday|ayer|ontem|hier|gestern|kemarin|कल
Language|Idioma|Idioma|Langue|Sprache|Bahasa|भाषा
Choose your language|Elige tu idioma|Escolha seu idioma|Choisissez votre langue|Wähle deine Sprache|Pilih bahasa Anda|अपनी भाषा चुनें
You can change it at any time in Settings.|Puedes cambiarlo en Ajustes cuando quieras.|Você pode mudar em Configurações a qualquer momento.|Vous pouvez la modifier à tout moment dans les paramètres.|Du kannst sie jederzeit in den Einstellungen ändern.|Anda dapat mengubahnya kapan saja di Pengaturan.|आप इसे कभी भी सेटिंग्स में बदल सकती हैं।
Search language|Buscar idioma|Buscar idioma|Rechercher une langue|Sprache suchen|Cari bahasa|भाषा खोजें
No matching languages|No se encontraron idiomas|Nenhum idioma encontrado|Aucune langue trouvée|Keine passende Sprache|Tidak ada bahasa yang cocok|कोई भाषा नहीं मिली
Interface translation in progress. Some screens and educational articles remain in English.|Traducción en curso. Algunas pantallas y artículos educativos están en inglés.|Tradução em andamento. Algumas telas e artigos educativos estão em inglês.|Traduction en cours. Certains écrans et articles éducatifs restent en anglais.|Übersetzung in Arbeit. Einige Ansichten und Ratgeber sind auf Englisch.|Terjemahan sedang dilengkapi. Beberapa layar dan artikel edukasi masih dalam bahasa Inggris.|अनुवाद जारी है। कुछ स्क्रीन और शैक्षिक लेख अंग्रेज़ी में हैं।
Welcome to Mamá Journey|Te damos la bienvenida a Mamá Journey|Boas-vindas ao Mamá Journey|Bienvenue dans Mamá Journey|Willkommen bei Mamá Journey|Selamat datang di Mamá Journey|Mamá Journey में आपका स्वागत है
Every little moment matters.|Cada pequeño momento cuenta.|Cada pequeno momento importa.|Chaque petit moment compte.|Jeder kleine Moment zählt.|Setiap momen kecil berarti.|हर छोटा पल मायने रखता है।
Your gentle companion from the first weeks to your baby's arrival.|Tu compañía desde las primeras semanas hasta la llegada de tu bebé.|Sua companhia das primeiras semanas à chegada do bebê.|Votre compagnon des premières semaines à l’arrivée de bébé.|Deine Begleitung von den ersten Wochen bis zur Geburt.|Teman perjalanan sejak minggu pertama hingga kelahiran bayi Anda.|शुरुआती हफ़्तों से शिशु के आगमन तक आपका साथी।
Follow baby's growth|Sigue el crecimiento del bebé|Acompanhe o crescimento do bebê|Suivez la croissance de bébé|Babys Wachstum verfolgen|Pantau pertumbuhan bayi|शिशु की वृद्धि देखें
Care for yourself|Cuídate|Cuide de você|Prenez soin de vous|Achte auf dich|Rawat diri Anda|अपना ध्यान रखें
Keep your memories|Guarda tus recuerdos|Guarde suas memórias|Gardez vos souvenirs|Erinnerungen bewahren|Simpan kenangan Anda|अपनी यादें संजोएँ
Get started|Empezar|Começar|Commencer|Loslegen|Mulai|शुरू करें
Continue|Continuar|Continuar|Continuer|Weiter|Lanjutkan|जारी रखें
Next|Siguiente|Próximo|Suivant|Weiter|Berikutnya|आगे
Back|Atrás|Voltar|Retour|Zurück|Kembali|वापस
Skip|Omitir|Pular|Passer|Überspringen|Lewati|छोड़ें
Apply|Aplicar|Aplicar|Appliquer|Übernehmen|Terapkan|लागू करें
Save|Guardar|Salvar|Enregistrer|Speichern|Simpan|सहेजें
Save changes|Guardar cambios|Salvar alterações|Enregistrer|Änderungen speichern|Simpan perubahan|बदलाव सहेजें
Cancel|Cancelar|Cancelar|Annuler|Abbrechen|Batal|रद्द करें
Close|Cerrar|Fechar|Fermer|Schließen|Tutup|बंद करें
Done|Listo|Concluído|Terminé|Fertig|Selesai|हो गया
Edit|Editar|Editar|Modifier|Bearbeiten|Edit|संपादित करें
Delete|Eliminar|Excluir|Supprimer|Löschen|Hapus|हटाएँ
Undo|Deshacer|Desfazer|Annuler|Rückgängig|Urungkan|पूर्ववत करें
Add|Añadir|Adicionar|Ajouter|Hinzufügen|Tambah|जोड़ें
See all|Ver todo|Ver tudo|Tout voir|Alle ansehen|Lihat semua|सभी देखें
Explore|Explorar|Explorar|Découvrir|Entdecken|Jelajahi|देखें
Start|Iniciar|Iniciar|Démarrer|Starten|Mulai|शुरू करें
Today|Hoy|Hoje|Aujourd’hui|Heute|Hari ini|आज
Calendar|Calendario|Calendário|Calendrier|Kalender|Kalender|कैलेंडर
Tools|Herramientas|Ferramentas|Outils|Tools|Alat|उपकरण
Learn|Aprender|Aprender|Découvrir|Wissen|Belajar|जानकारी
Profile|Perfil|Perfil|Profil|Profil|Profil|प्रोफ़ाइल
My profile|Mi perfil|Meu perfil|Mon profil|Mein Profil|Profil saya|मेरी प्रोफ़ाइल
Settings|Ajustes|Configurações|Paramètres|Einstellungen|Pengaturan|सेटिंग्स
Edit profile|Editar perfil|Editar perfil|Modifier le profil|Profil bearbeiten|Edit profil|प्रोफ़ाइल बदलें
Choose display language|Elige el idioma|Escolha o idioma|Choisissez la langue|Anzeigesprache wählen|Pilih bahasa tampilan|प्रदर्शन भाषा चुनें
Privacy|Privacidad|Privacidade|Confidentialité|Datenschutz|Privasi|गोपनीयता
Your data stays on this device.|Tus datos permanecen en este dispositivo.|Seus dados ficam neste dispositivo.|Vos données restent sur cet appareil.|Deine Daten bleiben auf diesem Gerät.|Data Anda tersimpan di perangkat ini.|आपका डेटा इसी डिवाइस पर रहता है।
On-device storage|Almacenamiento local|Armazenamento local|Stockage local|Lokaler Speicher|Penyimpanan lokal|डिवाइस पर संग्रह
Data stored on this device|Datos en este dispositivo|Dados neste dispositivo|Données sur cet appareil|Daten auf diesem Gerät|Data di perangkat ini|इस डिवाइस पर डेटा
Erase all data|Borrar todos los datos|Apagar todos os dados|Effacer toutes les données|Alle Daten löschen|Hapus semua data|सभी डेटा मिटाएँ
Erase all data?|¿Borrar todos los datos?|Apagar todos os dados?|Effacer toutes les données ?|Alle Daten löschen?|Hapus semua data?|सभी डेटा मिटाएँ?
Keep data|Conservar datos|Manter dados|Conserver les données|Daten behalten|Simpan data|डेटा रखें
Erase data|Borrar datos|Apagar dados|Effacer les données|Daten löschen|Hapus data|डेटा मिटाएँ
Information & support|Información y soporte|Informações e suporte|Informations et aide|Information & Hilfe|Informasi dan dukungan|जानकारी और सहायता
Your profile, photos, history and all entries will be erased. This cannot be undone.|Se borrarán tu perfil, fotos, historial y todos los registros. No se puede deshacer.|Seu perfil, fotos, histórico e registros serão apagados. Isso não pode ser desfeito.|Votre profil, photos, historique et toutes les entrées seront effacés. Cette action est irréversible.|Profil, Fotos, Verlauf und Einträge werden gelöscht. Das ist nicht rückgängig zu machen.|Profil, foto, riwayat, dan semua catatan akan dihapus. Tindakan ini tidak dapat dibatalkan.|आपकी प्रोफ़ाइल, फ़ोटो, इतिहास और सभी रिकॉर्ड मिट जाएँगे। इसे वापस नहीं किया जा सकता।
Watch your baby\ngrow week by week|Mira crecer a tu bebé\nsemana a semana|Veja seu bebê crescer\nsemana a semana|Regardez bébé grandir\nsemaine après semaine|Sieh dein Baby\nWoche für Woche wachsen|Lihat bayi tumbuh\nsetiap minggu|शिशु को हफ़्ते दर हफ़्ते\nबढ़ते देखें
Explore baby’s development, size comparisons and pregnancy milestones.|Descubre el desarrollo, tamaño y etapas del embarazo.|Explore o desenvolvimento, tamanho e marcos do bebê.|Découvrez le développement, la taille et les étapes de bébé.|Entdecke Entwicklung, Größenvergleiche und Meilensteine.|Jelajahi perkembangan bayi, ukuran, dan tahap kehamilan.|शिशु का विकास, आकार और गर्भावस्था के पड़ाव जानें।
Care for yourself\nevery day|Cuídate\ncada día|Cuide de você\ntodos os dias|Prenez soin de vous\nchaque jour|Achte jeden Tag\nauf dich|Rawat diri Anda\nsetiap hari|हर दिन\nअपना ध्यान रखें
Journal your days, record measurements and organize prenatal appointments.|Escribe tu diario, registra mediciones y organiza citas prenatales.|Escreva seu diário, registre medidas e organize consultas pré-natais.|Tenez votre journal, notez vos mesures et organisez vos rendez-vous prénataux.|Führe Tagebuch, notiere Messwerte und plane Vorsorgetermine.|Tulis jurnal, catat pengukuran, dan atur jadwal pemeriksaan.|डायरी लिखें, माप दर्ज करें और प्रसवपूर्व जाँच तय करें।
Keep the moments\nyou will treasure|Guarda momentos\ninolvidables|Guarde momentos\ninesquecíveis|Gardez les moments\nqui vous sont chers|Bewahre besondere\nMomente|Simpan momen\nberharga|अनमोल पल\nसंजोकर रखें
Save bump photos, ultrasound pictures and memories for your little one.|Guarda fotos de tu embarazo, ecografías y recuerdos para tu bebé.|Salve fotos da barriga, ultrassons e lembranças para seu bebê.|Gardez les photos de grossesse, échographies et souvenirs pour bébé.|Speichere Babybauchfotos, Ultraschallbilder und Erinnerungen.|Simpan foto kehamilan, USG, dan kenangan untuk si kecil.|बेबी बंप, अल्ट्रासाउंड और शिशु की यादें सहेजें।
Pregnancy profile|Perfil de embarazo|Perfil da gravidez|Profil de grossesse|Schwangerschaftsprofil|Profil kehamilan|गर्भावस्था प्रोफ़ाइल
Set up pregnancy|Configura tu embarazo|Configure sua gravidez|Configurer la grossesse|Schwangerschaft einrichten|Atur kehamilan|गर्भावस्था सेट करें
Create your private profile.|Crea tu perfil privado.|Crie seu perfil privado.|Créez votre profil privé.|Erstelle dein privates Profil.|Buat profil pribadi Anda.|अपनी निजी प्रोफ़ाइल बनाएँ।
Your name (optional)|Tu nombre (opcional)|Seu nome (opcional)|Votre prénom (facultatif)|Dein Name (optional)|Nama Anda (opsional)|आपका नाम (वैकल्पिक)
e.g. Anna|p. ej., Ana|ex.: Ana|p. ex. Anna|z. B. Anna|mis. Anna|जैसे अन्ना
Estimated due date|Fecha probable de parto|Data prevista do parto|Date prévue d’accouchement|Voraussichtlicher Geburtstermin|Perkiraan lahir|प्रसव की अनुमानित तिथि
Calculate or enter due date|Calcula o introduce la fecha de parto|Calcule ou informe a data do parto|Calculer ou saisir la date prévue|Termin berechnen oder eingeben|Hitung atau masukkan perkiraan lahir|प्रसव तिथि निकालें या भरें
Last period · Gestational age · Conception|Última regla · Edad gestacional · Concepción|Última menstruação · Idade gestacional · Concepção|Dernières règles · Âge gestationnel · Conception|Letzte Periode · Schwangerschaftsalter · Empfängnis|Haid terakhir · Usia kehamilan · Pembuahan|अंतिम माहवारी · गर्भकाल · गर्भाधान
Your due date is an estimate. Update it using your maternity care team’s guidance.|La fecha de parto es estimada. Actualízala según tu equipo médico.|A data do parto é estimada. Atualize conforme a orientação da equipe de saúde.|La date prévue est une estimation. Mettez-la à jour avec votre équipe de soins.|Der Geburtstermin ist geschätzt. Aktualisiere ihn nach ärztlichem Rat.|Tanggal lahir adalah perkiraan. Perbarui sesuai arahan tenaga kesehatan.|यह तिथि अनुमानित है। अपने स्वास्थ्य दल के मार्गदर्शन से बदलें।
Start my journey|Empezar mi viaje|Iniciar minha jornada|Commencer mon parcours|Meine Reise beginnen|Mulai perjalanan saya|मेरी यात्रा शुरू करें
Medical disclaimer|Aviso médico|Aviso médico|Avertissement médical|Medizinischer Hinweis|Penafian medis|चिकित्सकीय अस्वीकरण
For information only, not a substitute for medical advice.|Solo para información, no sustituye al consejo médico.|Apenas informativo, não substitui orientação médica.|À titre informatif, ne remplace pas un avis médical.|Nur zur Information, kein Ersatz für ärztlichen Rat.|Hanya informasi, bukan pengganti nasihat medis.|केवल जानकारी हेतु, चिकित्सकीय सलाह का विकल्प नहीं।
Disclaimer|Aviso legal|Aviso legal|Avertissement|Hinweis|Penafian|अस्वीकरण
Important health information|Información sanitaria importante|Informações de saúde importantes|Informations de santé importantes|Wichtige Gesundheitsinformationen|Informasi kesehatan penting|महत्वपूर्ण स्वास्थ्य जानकारी
Consult a qualified healthcare professional before making health decisions.|Consulta a un profesional de salud antes de tomar decisiones médicas.|Consulte um profissional de saúde antes de tomar decisões.|Consultez un professionnel qualifié avant toute décision de santé.|Hole vor Gesundheitsentscheidungen ärztlichen Rat ein.|Konsultasikan dengan tenaga kesehatan sebelum mengambil keputusan.|स्वास्थ्य संबंधी निर्णयों से पहले योग्य चिकित्सक से परामर्श लें।
Last period|Última regla|Última menstruação|Dernières règles|Letzte Periode|Haid terakhir|अंतिम माहवारी
Due date|Fecha de parto|Data do parto|Date prévue|Geburtstermin|Tanggal lahir|प्रसव तिथि
Conception|Concepción|Concepção|Conception|Empfängnis|Pembuahan|गर्भाधान
Known gestational age|Edad gestacional conocida|Idade gestacional conhecida|Âge gestationnel connu|Bekanntes Schwangerschaftsalter|Usia kehamilan diketahui|ज्ञात गर्भकाल
First day of last period|Primer día de la última regla|Primeiro dia da última menstruação|Premier jour des dernières règles|Erster Tag der letzten Periode|Hari pertama haid terakhir|अंतिम माहवारी का पहला दिन
Known due date|Fecha de parto conocida|Data do parto conhecida|Date prévue connue|Bekannter Geburtstermin|Tanggal lahir diketahui|ज्ञात प्रसव तिथि
Estimated conception date|Fecha estimada de concepción|Data estimada da concepção|Date estimée de conception|Geschätzter Empfängnistermin|Perkiraan tanggal pembuahan|अनुमानित गर्भाधान तिथि
Date age was assessed|Fecha de evaluación gestacional|Data da avaliação gestacional|Date de l’évaluation|Datum der Altersbestimmung|Tanggal penilaian usia|गर्भकाल आकलन की तिथि
Use the first day of bleeding, not the last. If cycles are irregular, prefer your clinician’s due date.|Usa el primer día del sangrado, no el último. Si tu ciclo es irregular, usa la fecha indicada por tu médico.|Use o primeiro dia do sangramento, não o último. Se o ciclo for irregular, prefira a data indicada pelo médico.|Utilisez le premier jour des règles, pas le dernier. Si le cycle est irrégulier, privilégiez la date donnée par le médecin.|Nutze den ersten Blutungstag, nicht den letzten. Bei unregelmäßigem Zyklus gilt bevorzugt der ärztliche Termin.|Gunakan hari pertama perdarahan, bukan terakhir. Jika siklus tidak teratur, gunakan tanggal dari dokter.|रक्तस्राव का पहला दिन चुनें, अंतिम नहीं। अनियमित चक्र में चिकित्सक की तिथि को प्राथमिकता दें।
Enter the due date provided by your maternity care team.|Introduce la fecha que te indicó tu equipo médico.|Informe a data dada pela sua equipe de saúde.|Saisissez la date donnée par votre équipe de soins.|Gib den Termin deines Betreuungsteams ein.|Masukkan tanggal dari tenaga kesehatan Anda.|अपने स्वास्थ्य दल द्वारा बताई तिथि भरें।
Use only a known or estimated conception date; the date of intercourse is not necessarily conception. For IVF, use your clinician’s due date.|Usa solo la fecha de concepción conocida o estimada; no siempre coincide con la relación sexual. Para FIV, usa la fecha médica.|Use apenas a data de concepção conhecida ou estimada; pode não coincidir com a relação sexual. Para FIV, use a data indicada pelo médico.|Utilisez une date connue ou estimée de conception ; elle peut différer du rapport sexuel. En cas de FIV, utilisez la date médicale.|Nutze nur ein bekanntes oder geschätztes Empfängnisdatum; Geschlechtsverkehr und Empfängnis können sich zeitlich unterscheiden. Bei IVF nutze den ärztlichen Termin.|Gunakan tanggal pembuahan yang diketahui atau diperkirakan; tanggal hubungan seksual belum tentu sama. Untuk IVF, gunakan tanggal dari dokter.|केवल ज्ञात या अनुमानित गर्भाधान तिथि चुनें; संभोग का दिन आवश्यक रूप से गर्भाधान का दिन नहीं है। IVF में डॉक्टर की तिथि लें।
Enter the gestational weeks and days recorded at an assessment, using that assessment date.|Introduce las semanas y días de gestación registrados en la evaluación y su fecha.|Informe as semanas e dias gestacionais registrados na avaliação e sua data.|Saisissez les semaines et jours notés lors de l’évaluation, à la date de celle-ci.|Gib die bei der Untersuchung ermittelten Wochen und Tage sowie das Untersuchungsdatum ein.|Masukkan minggu dan hari kehamilan yang tercatat pada tanggal pemeriksaan.|जाँच में दर्ज गर्भकाल के सप्ताह व दिन और जाँच की तिथि भरें।
Set your due date|Establece tu fecha de parto|Defina a data do parto|Définir la date prévue|Geburtstermin festlegen|Atur perkiraan lahir|प्रसव तिथि तय करें
Choose the information you know|Elige la información que conoces|Escolha a informação que você sabe|Choisissez les informations connues|Wähle die bekannten Angaben|Pilih informasi yang diketahui|ज्ञात जानकारी चुनें
Apply due date|Aplicar fecha de parto|Aplicar data do parto|Appliquer la date|Termin übernehmen|Terapkan tanggal lahir|प्रसव तिथि लागू करें
Dating method|Método de cálculo|Método de cálculo|Méthode de calcul|Berechnungsmethode|Metode perhitungan|गणना की विधि
Choose date|Elige una fecha|Escolher data|Choisir une date|Datum wählen|Pilih tanggal|तिथि चुनें
Choose a date|Elige una fecha|Escolher data|Choisir une date|Datum wählen|Pilih tanggal|तिथि चुनें
Choose a time|Elegir hora|Escolher horário|Choisir une heure|Uhrzeit wählen|Pilih waktu|समय चुनें
Menstrual cycle length|Duración del ciclo|Duração do ciclo|Durée du cycle|Zykluslänge|Lama siklus haid|माहवारी चक्र की अवधि
Regular cycles · default 28 days|Ciclos regulares · 28 días por defecto|Ciclos regulares · padrão 28 dias|Cycles réguliers · 28 jours par défaut|Regelmäßig · Standard 28 Tage|Siklus teratur · standar 28 hari|नियमित चक्र · सामान्य 28 दिन
Decrease cycle length|Reducir duración|Diminuir duração|Réduire la durée|Zyklus verkürzen|Kurangi lama siklus|चक्र अवधि घटाएँ
Increase cycle length|Aumentar duración|Aumentar duração|Augmenter la durée|Zyklus verlängern|Tambah lama siklus|चक्र अवधि बढ़ाएँ
Gestational age on selected date|Edad gestacional en esa fecha|Idade gestacional na data|Âge gestationnel à la date choisie|Schwangerschaftsalter am Datum|Usia kehamilan pada tanggal terpilih|चुनी हुई तिथि पर गर्भकाल
Weeks and days|Semanas y días|Semanas e dias|Semaines et jours|Wochen und Tage|Minggu dan hari|सप्ताह और दिन
Choose gestational age|Elige la edad gestacional|Escolha a idade gestacional|Choisir l’âge gestationnel|Schwangerschaftsalter wählen|Pilih usia kehamilan|गर्भकाल चुनें
Gestational age|Edad gestacional|Idade gestacional|Âge gestationnel|Schwangerschaftsalter|Usia kehamilan|गर्भकाल
Age at the chosen assessment date|Edad en la fecha de evaluación|Idade na data da avaliação|Âge à la date d’évaluation|Alter am Untersuchungsdatum|Usia pada tanggal pemeriksaan|जाँच की चुनी हुई तिथि पर गर्भकाल
Confirm age|Confirmar edad|Confirmar idade|Confirmer l’âge|Alter bestätigen|Konfirmasi usia|गर्भकाल की पुष्टि करें
Weeks|Semanas|Semanas|Semaines|Wochen|Minggu|सप्ताह
Days|Días|Dias|Jours|Tage|Hari|दिन
Gestational weeks|Semanas de gestación|Semanas gestacionais|Semaines de grossesse|Schwangerschaftswochen|Minggu kehamilan|गर्भावस्था के सप्ताह
Gestational days|Días de gestación|Dias gestacionais|Jours de grossesse|Schwangerschaftstage|Hari kehamilan|गर्भावस्था के दिन
Scroll to choose weeks and days from the assessment.|Desliza para elegir las semanas y días de la evaluación.|Role para escolher as semanas e dias da avaliação.|Faites défiler pour choisir les semaines et jours de l’évaluation.|Wische, um Wochen und Tage der Untersuchung auszuwählen.|Gulir untuk memilih minggu dan hari dari pemeriksaan.|जाँच के सप्ताह और दिन चुनने के लिए स्क्रॉल करें।
Enter the information to preview your due date and pregnancy week.|Introduce los datos para ver tu fecha y semana de embarazo.|Informe os dados para visualizar a data e semana da gravidez.|Saisissez les informations pour voir la date et la semaine.|Gib Angaben ein, um Termin und Schwangerschaftswoche zu sehen.|Masukkan informasi untuk melihat perkiraan lahir dan minggu kehamilan.|प्रसव तिथि और गर्भावस्था सप्ताह देखने के लिए जानकारी भरें।
This estimate is outside the app’s tracking range. Check the dates or enter the due date given to you.|La estimación está fuera del rango. Revisa las fechas o introduce la fecha indicada por tu médico.|A estimativa está fora da faixa. Confira as datas ou informe a data médica.|L’estimation est hors plage. Vérifiez les dates ou saisissez celle donnée par votre médecin.|Die Schätzung liegt außerhalb des Bereichs. Prüfe die Daten oder gib den ärztlichen Termin ein.|Perkiraan di luar rentang aplikasi. Periksa tanggal atau masukkan tanggal dari dokter.|अनुमान ऐप की सीमा से बाहर है। तिथियाँ जाँचें या चिकित्सक की तिथि भरें।
An estimate only. Use your clinician’s estimated due date when available.|Es solo una estimación. Usa la fecha de tu médico si la tienes.|Apenas estimativa. Use a data indicada pelo médico, se disponível.|Estimation uniquement. Privilégiez la date donnée par votre médecin.|Nur eine Schätzung. Nutze wenn möglich den ärztlichen Termin.|Hanya perkiraan. Gunakan tanggal dari dokter jika tersedia.|केवल अनुमान। उपलब्ध होने पर डॉक्टर की अनुमानित प्रसव तिथि लें।
Confirm date|Confirmar fecha|Confirmar data|Confirmer la date|Datum bestätigen|Konfirmasi tanggal|तिथि की पुष्टि करें
Confirm time|Confirmar hora|Confirmar horário|Confirmer l’heure|Uhrzeit bestätigen|Konfirmasi waktu|समय की पुष्टि करें
Previous month|Mes anterior|Mês anterior|Mois précédent|Vorheriger Monat|Bulan sebelumnya|पिछला महीना
Next month|Mes siguiente|Próximo mês|Mois suivant|Nächster Monat|Bulan berikutnya|अगला महीना
Yesterday|Ayer|Ontem|Hier|Gestern|Kemarin|कल (बीता)
Tomorrow|Mañana|Amanhã|Demain|Morgen|Besok|कल (आने वाला)
Choose a month or year to go back to the calendar.|Elige un mes o año para volver al calendario.|Escolha mês ou ano para voltar ao calendário.|Choisissez un mois ou une année pour revenir au calendrier.|Wähle Monat oder Jahr, um zum Kalender zurückzukehren.|Pilih bulan atau tahun untuk kembali ke kalender.|कैलेंडर पर लौटने के लिए महीना या वर्ष चुनें।
Local time · 24-hour|Hora local · 24 horas|Hora local · 24 horas|Heure locale · 24 h|Ortszeit · 24 Std.|Waktu lokal · 24 jam|स्थानीय समय · 24 घंटे
Hour|Hora|Hora|Heure|Stunde|Jam|घंटा
Minute|Minuto|Minuto|Minute|Minute|Menit|मिनट
Scroll to choose hour and minute|Desliza para elegir hora y minuto|Role para escolher hora e minuto|Défilez pour choisir heure et minute|Wische, um Stunde und Minute zu wählen|Gulir untuk memilih jam dan menit|घंटा और मिनट चुनने के लिए स्क्रॉल करें
Pregnancy|Embarazo|Gravidez|Grossesse|Schwangerschaft|Kehamilan|गर्भावस्था
Open calendar|Abrir calendario|Abrir calendário|Ouvrir le calendrier|Kalender öffnen|Buka kalender|कैलेंडर खोलें
Baby this week|Bebé esta semana|Bebê nesta semana|Bébé cette semaine|Baby diese Woche|Bayi minggu ini|इस सप्ताह शिशु
Quick capture today|Registro rápido de hoy|Registro rápido de hoje|Note rapide du jour|Heute schnell erfassen|Catat cepat hari ini|आज का त्वरित रिकॉर्ड
Today’s care|Cuidados de hoy|Cuidados de hoje|Soins du jour|Heutige Pflege|Perawatan hari ini|आज की देखभाल
Report|Informe|Relatório|Rapport|Bericht|Laporan|रिपोर्ट
Check-in recorded|Registro guardado|Registro salvo|Suivi enregistré|Check-in erfasst|Catatan tersimpan|रिकॉर्ड सहेजा गया
Daily check-in|Registro diario|Registro diário|Suivi quotidien|Täglicher Check-in|Catatan harian|दैनिक रिकॉर्ड
Mood · Symptoms · Sleep|Ánimo · Síntomas · Sueño|Humor · Sintomas · Sono|Humeur · Symptômes · Sommeil|Stimmung · Symptome · Schlaf|Mood · Gejala · Tidur|मूड · लक्षण · नींद
Water|Agua|Água|Eau|Wasser|Air|पानी
Remove 250 ml|Quitar 250 ml|Remover 250 ml|Retirer 250 ml|250 ml entfernen|Kurangi 250 ml|250 मिली हटाएँ
My routines|Mis rutinas|Minhas rotinas|Mes routines|Meine Routinen|Rutinitas saya|मेरी दिनचर्या
Create a daily care plan|Crea tu plan diario|Crie um plano diário|Créez un plan quotidien|Täglichen Pflegeplan erstellen|Buat rencana harian|दैनिक देखभाल योजना बनाएँ
Upcoming appointments|Próximas citas|Próximas consultas|Prochains rendez-vous|Nächste Termine|Janji mendatang|आगामी अपॉइंटमेंट
Add appointment and reminder|Añadir cita y recordatorio|Adicionar consulta e lembrete|Ajouter rendez-vous et rappel|Termin und Erinnerung hinzufügen|Tambah janji dan pengingat|अपॉइंटमेंट और रिमाइंडर जोड़ें
Journey from week 0–42|Viaje de la semana 0 a 42|Jornada da semana 0–42|Parcours semaines 0–42|Reise von Woche 0–42|Perjalanan minggu 0–42|सप्ताह 0–42 की यात्रा
Pregnancy album|Álbum del embarazo|Álbum da gravidez|Album de grossesse|Schwangerschaftsalbum|Album kehamilan|गर्भावस्था एल्बम
Get ready for the journey|Prepárate para el viaje|Prepare-se para a jornada|Préparez votre parcours|Bereite dich auf die Reise vor|Siapkan perjalanan Anda|यात्रा के लिए तैयार हों
To-do list|Lista de tareas|Lista de tarefas|Liste de tâches|Aufgabenliste|Daftar tugas|कार्य सूची
Birth plan|Plan de parto|Plano de parto|Projet de naissance|Geburtsplan|Rencana persalinan|जन्म योजना
Your preferences|Tus preferencias|Suas preferências|Vos préférences|Deine Vorlieben|Preferensi Anda|आपकी प्राथमिकताएँ
Your tools|Tus herramientas|Suas ferramentas|Vos outils|Deine Tools|Alat Anda|आपके उपकरण
Kick counter|Contador de patadas|Contador de chutes|Compteur de mouvements|Trittzähler|Penghitung gerakan|शिशु की हलचल गिनें
Baby movements|Movimientos del bebé|Movimentos do bebê|Mouvements de bébé|Kindsbewegungen|Gerakan bayi|शिशु की हलचल
Contractions|Contracciones|Contrações|Contractions|Wehen|Kontraksi|संकुचन
Time and record|Cronometra y registra|Cronometre e registre|Chronométrez et notez|Zeit messen und notieren|Ukur dan catat|समय और रिकॉर्ड
Hospital bag|Bolsa del hospital|Mala da maternidade|Valise maternité|Kliniktasche|Tas persalinan|अस्पताल बैग
Your checklist|Tu lista|Sua lista|Votre liste|Deine Checkliste|Daftar Anda|आपकी चेकलिस्ट
Weight log|Registro de peso|Registro de peso|Suivi du poids|Gewichtsprotokoll|Catatan berat badan|वज़न रिकॉर्ड
Record weight|Registrar peso|Registrar peso|Noter le poids|Gewicht erfassen|Catat berat badan|वज़न दर्ज करें
Today’s diary|Diario de hoy|Diário de hoje|Journal du jour|Heutiges Tagebuch|Jurnal hari ini|आज की डायरी
Pregnancy insights|Guía del embarazo|Guia da gravidez|Infos grossesse|Schwangerschaftswissen|Info kehamilan|गर्भावस्था की जानकारी
Health check-in|Registro de salud|Registro de saúde|Suivi santé|Gesundheits-Check-in|Catatan kesehatan|स्वास्थ्य रिकॉर्ड
Log today|Registrar hoy|Registrar hoje|Noter aujourd’hui|Heute erfassen|Catat hari ini|आज दर्ज करें
Health reports|Informes de salud|Relatórios de saúde|Rapports de santé|Gesundheitsberichte|Laporan kesehatan|स्वास्थ्य रिपोर्ट
Health trends|Tendencias de salud|Tendências de saúde|Tendances de santé|Gesundheitstrends|Tren kesehatan|स्वास्थ्य रुझान
Measurement history|Historial de mediciones|Histórico de medidas|Historique des mesures|Messwertverlauf|Riwayat pengukuran|माप का इतिहास
Blood pressure|Presión arterial|Pressão arterial|Tension artérielle|Blutdruck|Tekanan darah|रक्तचाप
Record readings|Registrar mediciones|Registrar medições|Noter les mesures|Messwerte erfassen|Catat pengukuran|माप दर्ज करें
Appointments|Citas|Consultas|Rendez-vous|Termine|Janji temu|अपॉइंटमेंट
Visits & reminders|Visitas y recordatorios|Consultas e lembretes|Visites et rappels|Besuche & Erinnerungen|Kunjungan & pengingat|जाँच और रिमाइंडर
Medical records|Historial médico|Registros médicos|Dossier médical|Arztunterlagen|Rekam medis|मेडिकल रिकॉर्ड
Scans & tests|Ecografías y pruebas|Ultrassons e exames|Échographies et tests|Ultraschall & Tests|USG & tes|स्कैन और जाँच
Baby size|Tamaño del bebé|Tamanho do bebê|Taille de bébé|Babygröße|Ukuran bayi|शिशु का आकार
Weekly comparison|Comparación semanal|Comparação semanal|Comparaison hebdomadaire|Wochenvergleich|Perbandingan mingguan|साप्ताहिक तुलना
Save memories|Guardar recuerdos|Salvar memórias|Garder les souvenirs|Erinnerungen speichern|Simpan kenangan|यादें सहेजें
Baby week by week|Bebé semana a semana|Bebê semana a semana|Bébé semaine après semaine|Baby Woche für Woche|Bayi setiap minggu|हफ़्ते दर हफ़्ते शिशु
Weeks 0–42|Semanas 0–42|Semanas 0–42|Semaines 0–42|Wochen 0–42|Minggu 0–42|सप्ताह 0–42
Contraction timer|Cronómetro de contracciones|Cronômetro de contrações|Chronomètre contractions|Wehentimer|Pengukur kontraksi|संकुचन टाइमर
Weekly checklist|Lista semanal|Lista semanal|Liste hebdomadaire|Wochencheckliste|Daftar mingguan|साप्ताहिक सूची
Baby shopping|Compras para el bebé|Compras do bebê|Achats bébé|Baby-Einkäufe|Belanja bayi|शिशु की खरीदारी
Shopping list|Lista de compras|Lista de compras|Liste d’achats|Einkaufsliste|Daftar belanja|खरीदारी सूची
Pregnancy expenses|Gastos del embarazo|Despesas da gravidez|Dépenses de grossesse|Schwangerschaftskosten|Pengeluaran kehamilan|गर्भावस्था खर्च
Monthly spending|Gasto mensual|Gastos mensais|Dépenses mensuelles|Monatliche Ausgaben|Pengeluaran bulanan|मासिक खर्च
Health tracking|Seguimiento de salud|Acompanhamento de saúde|Suivi de santé|Gesundheitsübersicht|Pelacakan kesehatan|स्वास्थ्य ट्रैकिंग
Baby tracking|Seguimiento del bebé|Acompanhamento do bebê|Suivi de bébé|Baby-Tracking|Pelacakan bayi|शिशु ट्रैकिंग
Birth preparation|Preparación del parto|Preparação para o parto|Préparation à la naissance|Geburtsvorbereitung|Persiapan persalinan|जन्म की तैयारी
Personal goal|Objetivo personal|Meta pessoal|Objectif personnel|Persönliches Ziel|Target pribadi|व्यक्तिगत लक्ष्य
Current session|Sesión actual|Sessão atual|Session actuelle|Aktuelle Sitzung|Sesi saat ini|वर्तमान सत्र
Baby just moved|El bebé se movió|O bebê se mexeu|Bébé vient de bouger|Baby hat sich bewegt|Bayi baru bergerak|शिशु अभी हिला
Session saved|Sesión guardada|Sessão salva|Session enregistrée|Sitzung gespeichert|Sesi tersimpan|सत्र सहेजा गया
Save session|Guardar sesión|Salvar sessão|Enregistrer la session|Sitzung speichern|Simpan sesi|सत्र सहेजें
History|Historial|Histórico|Historique|Verlauf|Riwayat|इतिहास
Start timer|Iniciar cronómetro|Iniciar cronômetro|Lancer le chrono|Timer starten|Mulai timer|टाइमर शुरू करें
Stop & save|Detener y guardar|Parar e salvar|Arrêter et enregistrer|Stoppen & speichern|Hentikan & simpan|रोकें और सहेजें
Duration|Duración|Duração|Durée|Dauer|Durasi|अवधि
Interval|Intervalo|Intervalo|Intervalle|Intervall|Interval|अंतराल
For mama|Para mamá|Para mamãe|Pour maman|Für Mama|Untuk ibu|माँ के लिए
For baby|Para bebé|Para bebê|Pour bébé|Fürs Baby|Untuk bayi|शिशु के लिए
Other essentials|Otros básicos|Outros essenciais|Autres essentiels|Sonstiges|Kebutuhan lain|अन्य ज़रूरी वस्तुएँ
Add an item|Añadir un artículo|Adicionar item|Ajouter un élément|Eintrag hinzufügen|Tambah item|वस्तु जोड़ें
Add item|Añadir artículo|Adicionar item|Ajouter un élément|Eintrag hinzufügen|Tambah item|वस्तु जोड़ें
Packed|Preparado|Preparado|Préparé|Gepackt|Dikemas|तैयार
No items yet|Aún no hay artículos|Ainda sem itens|Aucun élément|Noch keine Einträge|Belum ada item|अभी कोई वस्तु नहीं
Category|Categoría|Categoria|Catégorie|Kategorie|Kategori|श्रेणी
Item name|Nombre del artículo|Nome do item|Nom de l’élément|Name|Nama item|वस्तु का नाम
Weight diary|Diario de peso|Diário do peso|Journal du poids|Gewichtstagebuch|Jurnal berat badan|वज़न डायरी
Latest entry|Último registro|Último registro|Dernière entrée|Letzter Eintrag|Catatan terakhir|नवीनतम रिकॉर्ड
Log weight|Registrar peso|Registrar peso|Noter le poids|Gewicht erfassen|Catat berat badan|वज़न दर्ज करें
Weight trend|Tendencia de peso|Tendência do peso|Évolution du poids|Gewichtstrend|Tren berat badan|वज़न रुझान
No measurements yet.|Aún no hay mediciones.|Ainda sem medições.|Aucune mesure.|Noch keine Messwerte.|Belum ada pengukuran.|अभी कोई माप नहीं।
Save weight|Guardar peso|Salvar peso|Enregistrer le poids|Gewicht speichern|Simpan berat badan|वज़न सहेजें
Weight (kg)|Peso (kg)|Peso (kg)|Poids (kg)|Gewicht (kg)|Berat (kg)|वज़न (किग्रा)
Enter a valid number|Introduce un número válido|Informe um número válido|Saisissez un nombre valide|Gib eine gültige Zahl ein|Masukkan angka yang valid|मान्य संख्या भरें
Measurement date|Fecha de medición|Data da medição|Date de mesure|Messdatum|Tanggal pengukuran|माप की तिथि
Optional note|Nota opcional|Nota opcional|Note facultative|Optionale Notiz|Catatan opsional|वैकल्पिक टिप्पणी
Appointment|Cita|Consulta|Rendez-vous|Termin|Janji temu|अपॉइंटमेंट
Ultrasound|Ecografía|Ultrassom|Échographie|Ultraschall|USG|अल्ट्रासाउंड
Test result|Resultado de prueba|Resultado de exame|Résultat d’examen|Testergebnis|Hasil tes|जाँच परिणाम
Medication|Medicación|Medicação|Médicament|Medikament|Obat|दवा
Weight|Peso|Peso|Poids|Gewicht|Berat badan|वज़न
Baby growth|Crecimiento del bebé|Crescimento do bebê|Croissance de bébé|Babys Wachstum|Pertumbuhan bayi|शिशु की वृद्धि
Head|Cabeza|Cabeça|Tête|Kopf|Lingkar kepala|सिर
Appearance|Apariencia|Aparência|Apparence|Erscheinungsbild|Tampilan|रूप-रंग
In use|En uso|Em uso|Utilisé|Aktiv|Digunakan|उपयोग में
Pick the colours that feel calmest to you. You can change them any time.|Elige los colores que te den más calma. Puedes cambiarlos cuando quieras.|Escolha as cores que mais te acalmam. Você pode mudar quando quiser.|Choisissez les couleurs qui vous apaisent le plus. Vous pouvez les changer à tout moment.|Wähle die Farben, die dich am meisten beruhigen. Du kannst sie jederzeit ändern.|Pilih warna yang paling menenangkan. Bisa diganti kapan saja.|वे रंग चुनें जो आपको सबसे सुकून दें। आप इन्हें कभी भी बदल सकती हैं।
Soft greens, linen and young leaves|Verdes suaves, lino y hojas tiernas|Verdes suaves, linho e folhas novas|Verts doux, lin et jeunes feuilles|Sanftes Grün, Leinen und junge Blätter|Hijau lembut, linen, dan daun muda|हल्के हरे रंग, लिनन और नई पत्तियाँ
Warm terracotta, late sun and arches|Terracota cálida, sol de tarde y arcos|Terracota quente, sol da tarde e arcos|Terre cuite chaude, soleil du soir et arches|Warme Terrakotta, Abendsonne und Bögen|Terakota hangat, matahari sore, dan lengkungan|गर्म टेराकोटा, ढलती धूप और मेहराबें
Calm sea blues, sea glass and gentle waves|Azules marinos serenos, vidrio de mar y olas suaves|Azuis calmos do mar, vidro marinho e ondas suaves|Bleus marins apaisants, verre de mer et vagues douces|Ruhiges Meeresblau, Meerglas und sanfte Wellen|Biru laut yang tenang, kaca laut, dan ombak lembut|शांत समुद्री नीला, सी ग्लास और हल्की लहरें
Cream paper, natural wood and tiny dots|Papel crema, madera natural y puntitos|Papel creme, madeira natural e pontinhos|Papier crème, bois naturel et petits points|Cremepapier, Naturholz und kleine Punkte|Kertas krem, kayu alami, dan titik kecil|क्रीम कागज़, प्राकृतिक लकड़ी और छोटे बिंदु
Lavender and powder pink|Lavanda y rosa empolvado|Lavanda e rosa pó|Lavande et rose poudré|Lavendel und Puderrosa|Lavender dan merah muda lembut|लैवेंडर और हल्का गुलाबी
Open link|Abrir enlace|Abrir link|Ouvrir le lien|Link öffnen|Buka tautan|लिंक खोलें
Open NHS reference|Abrir fuente del NHS|Abrir fonte do NHS|Ouvrir la source NHS|NHS-Quelle öffnen|Buka sumber NHS|NHS स्रोत खोलें
Growth chart|Gráfica de crecimiento|Gráfico de crescimento|Courbe de croissance|Wachstumskurve|Grafik pertumbuhan|वृद्धि चार्ट
Weight, length and head|Peso, longitud y cabeza|Peso, comprimento e cabeça|Poids, longueur et tête|Gewicht, Länge und Kopf|Berat, panjang, dan kepala|वज़न, लंबाई और सिर
Add measurement|Añadir medida|Adicionar medida|Ajouter une mesure|Messung hinzufügen|Tambah ukuran|माप जोड़ें
Measurements|Medidas|Medidas|Mesures|Messungen|Pengukuran|माप
No measurements yet. Add one after baby’s check-up.|Aún no hay medidas. Añade una tras la revisión del bebé.|Ainda não há medidas. Adicione uma após a consulta do bebê.|Aucune mesure pour l’instant. Ajoutez-en une après le contrôle de bébé.|Noch keine Messungen. Füge eine nach Babys Untersuchung hinzu.|Belum ada pengukuran. Tambahkan setelah pemeriksaan bayi.|अभी कोई माप नहीं। शिशु की जाँच के बाद जोड़ें।
Shows only what you record. Ask your pediatrician about baby’s growth curve.|Solo muestra lo que registras. Consulta al pediatra sobre la curva de crecimiento.|Mostra apenas o que você registra. Pergunte ao pediatra sobre a curva de crescimento.|Affiche uniquement vos saisies. Demandez au pédiatre la courbe de croissance.|Zeigt nur deine Einträge. Frag die Kinderärztin nach der Wachstumskurve.|Hanya menampilkan yang Anda catat. Tanyakan kurva pertumbuhan ke dokter anak.|केवल आपके दर्ज माप दिखाता है। वृद्धि वक्र के बारे में शिशु रोग विशेषज्ञ से पूछें।
Note|Nota|Nota|Note|Notiz|Catatan|नोट
Diary|Diario|Diário|Journal|Tagebuch|Jurnal|डायरी
Pregnancy calendar|Calendario del embarazo|Calendário da gravidez|Calendrier de grossesse|Schwangerschaftskalender|Kalender kehamilan|गर्भावस्था कैलेंडर
Search journal|Buscar en el diario|Buscar no diário|Rechercher dans le journal|Tagebuch durchsuchen|Cari jurnal|डायरी खोजें
Selected|Seleccionado|Selecionado|Sélectionné|Ausgewählt|Dipilih|चुना गया
Recorded|Registrado|Registrado|Enregistré|Erfasst|Tercatat|दर्ज
Add entry|Añadir registro|Adicionar registro|Ajouter une entrée|Eintrag hinzufügen|Tambah catatan|रिकॉर्ड जोड़ें
Add appointment|Añadir cita|Adicionar consulta|Ajouter un rendez-vous|Termin hinzufügen|Tambah janji|अपॉइंटमेंट जोड़ें
Health|Salud|Saúde|Santé|Gesundheit|Kesehatan|स्वास्थ्य
Health check-in recorded|Registro de salud guardado|Registro de saúde salvo|Suivi santé enregistré|Gesundheitsdaten erfasst|Catatan kesehatan tersimpan|स्वास्थ्य रिकॉर्ड सहेजा गया
No entries yet|Aún no hay registros|Ainda sem registros|Aucune entrée|Noch keine Einträge|Belum ada catatan|अभी कोई रिकॉर्ड नहीं
Entry options|Opciones de registro|Opções do registro|Options de l’entrée|Eintragsoptionen|Opsi catatan|रिकॉर्ड विकल्प
Delete this item?|¿Eliminar este elemento?|Excluir este item?|Supprimer cet élément ?|Diesen Eintrag löschen?|Hapus item ini?|यह वस्तु हटाएँ?
This action cannot be undone.|Esta acción no se puede deshacer.|Esta ação não pode ser desfeita.|Cette action est irréversible.|Das kann nicht rückgängig gemacht werden.|Tindakan ini tidak dapat dibatalkan.|यह कार्रवाई वापस नहीं की जा सकती।
New entry|Nuevo registro|Novo registro|Nouvelle entrée|Neuer Eintrag|Catatan baru|नया रिकॉर्ड
Edit entry|Editar registro|Editar registro|Modifier l’entrée|Eintrag bearbeiten|Edit catatan|रिकॉर्ड बदलें
Save entry|Guardar registro|Salvar registro|Enregistrer l’entrée|Eintrag speichern|Simpan catatan|रिकॉर्ड सहेजें
Entry type|Tipo de registro|Tipo de registro|Type d’entrée|Eintragstyp|Jenis catatan|रिकॉर्ड प्रकार
Date|Fecha|Data|Date|Datum|Tanggal|तिथि
Entry date|Fecha del registro|Data do registro|Date de l’entrée|Eintragsdatum|Tanggal catatan|रिकॉर्ड की तिथि
Title|Título|Título|Titre|Titel|Judul|शीर्षक
Notes|Notas|Notas|Notes|Notizen|Catatan|नोट्स
Enter a title|Introduce un título|Informe um título|Saisissez un titre|Titel eingeben|Masukkan judul|शीर्षक भरें
Search title, note, location|Buscar título, nota, lugar|Buscar título, nota, local|Chercher titre, note, lieu|Titel, Notiz, Ort suchen|Cari judul, catatan, lokasi|शीर्षक, नोट, स्थान खोजें
All|Todo|Tudo|Tout|Alle|Semua|सभी
Baby|Bebé|Bebê|Bébé|Baby|Bayi|शिशु
Nutrition|Nutrición|Nutrição|Nutrition|Ernährung|Nutrisi|पोषण
Symptoms|Síntomas|Sintomas|Symptômes|Symptome|Gejala|लक्षण
Wellbeing|Bienestar|Bem-estar|Bien-être|Wohlbefinden|Kesejahteraan|कल्याण
Mental health|Salud mental|Saúde mental|Santé mentale|Mentale Gesundheit|Kesehatan mental|मानसिक स्वास्थ्य
Birth|Parto|Parto|Naissance|Geburt|Persalinan|जन्म
Maternity care|Atención materna|Cuidados maternos|Soins maternels|Mutterschaftsvorsorge|Perawatan ibu|मातृत्व देखभाल
Postpartum|Posparto|Pós-parto|Post-partum|Wochenbett|Pascapersalinan|प्रसवोत्तर
Saved|Guardados|Salvos|Enregistrés|Gespeichert|Tersimpan|सहेजे गए
Read|Leído|Lido|Lu|Gelesen|Dibaca|पढ़ा गया
First trimester|Primer trimestre|Primeiro trimestre|Premier trimestre|Erstes Trimester|Trimester pertama|पहली तिमाही
Second trimester|Segundo trimestre|Segundo trimestre|Deuxième trimestre|Zweites Trimester|Trimester kedua|दूसरी तिमाही
Third trimester|Tercer trimestre|Terceiro trimestre|Troisième trimestre|Drittes Trimester|Trimester ketiga|तीसरी तिमाही
All stages|Todas las etapas|Todas as fases|Toutes les étapes|Alle Phasen|Semua tahap|सभी चरण
Baby’s journey|Viaje del bebé|Jornada do bebê|Parcours de bébé|Babys Reise|Perjalanan bayi|शिशु की यात्रा
This week|Esta semana|Esta semana|Cette semaine|Diese Woche|Minggu ini|इस सप्ताह
Your current week|Tu semana actual|Sua semana atual|Votre semaine actuelle|Deine aktuelle Woche|Minggu Anda saat ini|आपका वर्तमान सप्ताह
Explore this week|Explorar esta semana|Explorar esta semana|Explorer cette semaine|Diese Woche entdecken|Jelajahi minggu ini|इस सप्ताह देखें
View all baby sizes|Ver todos los tamaños|Ver todos os tamanhos|Voir toutes les tailles|Alle Babygrößen ansehen|Lihat semua ukuran bayi|शिशु के सभी आकार देखें
Baby development|Desarrollo del bebé|Desenvolvimento do bebê|Développement de bébé|Babyentwicklung|Perkembangan bayi|शिशु विकास
Preparation|Preparación|Preparação|Préparation|Vorbereitung|Persiapan|तैयारी
Memories this week|Recuerdos de esta semana|Memórias desta semana|Souvenirs de la semaine|Erinnerungen dieser Woche|Kenangan minggu ini|इस सप्ताह की यादें
References|Referencias|Referências|Références|Quellen|Referensi|संदर्भ
Reference|Referencia|Referência|Référence|Quelle|Referensi|संदर्भ
Growing week by week|Crece semana a semana|Cresce semana a semana|Grandit semaine après semaine|Wächst Woche für Woche|Tumbuh setiap minggu|हफ़्ते दर हफ़्ते वृद्धि
Insights|Guía|Guia|Conseils|Wissen|Wawasan|जानकारी
Search articles…|Buscar artículos…|Buscar artigos…|Rechercher des articles…|Artikel suchen…|Cari artikel…|लेख खोजें…
Clear search|Borrar búsqueda|Limpar busca|Effacer la recherche|Suche löschen|Hapus pencarian|खोज साफ़ करें
All topics|Todos los temas|Todos os tópicos|Tous les sujets|Alle Themen|Semua topik|सभी विषय
Article topics|Temas de artículos|Tópicos de artigos|Sujets d’articles|Artikelthemen|Topik artikel|लेख के विषय
Choose a topic to explore|Elige un tema|Escolha um tópico|Choisissez un sujet|Thema auswählen|Pilih topik|विषय चुनें
Pregnancy stage|Etapa del embarazo|Fase da gravidez|Étape de grossesse|Schwangerschaftsphase|Tahap kehamilan|गर्भावस्था का चरण
Clear filters|Borrar filtros|Limpar filtros|Effacer les filtres|Filter löschen|Hapus filter|फ़िल्टर हटाएँ
Explore weekly development|Explorar el desarrollo semanal|Explore o desenvolvimento semanal|Explorer le développement hebdomadaire|Wöchentliche Entwicklung entdecken|Lihat perkembangan mingguan|साप्ताहिक विकास देखें
Articles|Artículos|Artigos|Articles|Artikel|Artikel|लेख
No matching articles.|No se encontraron artículos.|Nenhum artigo encontrado.|Aucun article correspondant.|Keine passenden Artikel.|Tidak ada artikel yang cocok.|कोई लेख नहीं मिला।
Save article|Guardar artículo|Salvar artigo|Enregistrer l’article|Artikel speichern|Simpan artikel|लेख सहेजें
Remove bookmark|Quitar marcador|Remover favorito|Supprimer le favori|Lesezeichen entfernen|Hapus penanda|बुकमार्क हटाएँ
Copy link|Copiar enlace|Copiar link|Copier le lien|Link kopieren|Salin tautan|लिंक कॉपी करें
Mark as read|Marcar como leído|Marcar como lido|Marquer comme lu|Als gelesen markieren|Tandai dibaca|पढ़ा हुआ चिह्नित करें
More on this topic|Más sobre este tema|Mais sobre este tema|Plus sur ce sujet|Mehr zu diesem Thema|Lebih lanjut tentang topik ini|इस विषय पर और
Educational articles are available in English and Vietnamese.|Los artículos educativos están disponibles en inglés y vietnamita.|Os artigos educativos estão disponíveis em inglês e vietnamita.|Les articles éducatifs sont disponibles en anglais et vietnamien.|Ratgeber sind auf Englisch und Vietnamesisch verfügbar.|Artikel edukasi tersedia dalam bahasa Inggris dan Vietnam.|शैक्षिक लेख अंग्रेज़ी और वियतनामी में उपलब्ध हैं।
Mood|Ánimo|Humor|Humeur|Stimmung|Suasana hati|मूड
Mild|Leve|Leve|Léger|Leicht|Ringan|हल्का
Medium|Moderado|Moderado|Modéré|Mittel|Sedang|मध्यम
Severe|Intenso|Intenso|Sévère|Stark|Berat|गंभीर
Sleep|Sueño|Sono|Sommeil|Schlaf|Tidur|नींद
Activity|Actividad|Atividade|Activité|Aktivität|Aktivitas|गतिविधि
Daily habits|Hábitos diarios|Hábitos diários|Habitudes quotidiennes|Tägliche Gewohnheiten|Kebiasaan harian|दैनिक आदतें
Water recorded (ml)|Agua registrada (ml)|Água registrada (ml)|Eau notée (ml)|Wasser (ml)|Air tercatat (ml)|पानी (मिली)
Sleep (h)|Sueño (h)|Sono (h)|Sommeil (h)|Schlaf (Std.)|Tidur (jam)|नींद (घंटे)
Activity (min)|Actividad (min)|Atividade (min)|Activité (min)|Aktivität (Min.)|Aktivitas (menit)|गतिविधि (मिनट)
Personal note|Nota personal|Nota pessoal|Note personnelle|Persönliche Notiz|Catatan pribadi|व्यक्तिगत नोट
Save check-in|Guardar registro|Salvar registro|Enregistrer le suivi|Check-in speichern|Simpan catatan|रिकॉर्ड सहेजें
How are you today?|¿Cómo te sientes hoy?|Como você se sente hoje?|Comment allez-vous aujourd’hui ?|Wie geht es dir heute?|Bagaimana perasaan Anda hari ini?|आज आप कैसी हैं?
Check entered values.|Comprueba los valores.|Verifique os valores.|Vérifiez les valeurs.|Prüfe die Eingaben.|Periksa nilai yang dimasukkan.|भरे गए मान जाँचें।
Health journal saved|Diario de salud guardado|Diário de saúde salvo|Journal de santé enregistré|Gesundheitstagebuch gespeichert|Jurnal kesehatan tersimpan|स्वास्थ्य डायरी सहेजी गई
Change journal date?|¿Cambiar fecha del diario?|Alterar data do diário?|Changer la date du journal ?|Tagebuchdatum ändern?|Ubah tanggal jurnal?|डायरी की तिथि बदलें?
Stay|Quedarse|Ficar|Rester|Bleiben|Tetap|यहीं रहें
Change date|Cambiar fecha|Alterar data|Changer la date|Datum ändern|Ubah tanggal|तिथि बदलें
Choose end date|Elegir fecha final|Escolher data final|Choisir la date de fin|Enddatum wählen|Pilih tanggal akhir|अंतिम तिथि चुनें
Report end date|Fecha final del informe|Data final do relatório|Date de fin du rapport|Berichts-Enddatum|Tanggal akhir laporan|रिपोर्ट की अंतिम तिथि
Your health journal|Tu diario de salud|Seu diário de saúde|Votre journal de santé|Dein Gesundheitstagebuch|Jurnal kesehatan Anda|आपकी स्वास्थ्य डायरी
Logged|Registrado|Registrado|Noté|Erfasst|Tercatat|दर्ज
Previous period|Periodo anterior|Período anterior|Période précédente|Vorheriger Zeitraum|Periode sebelumnya|पिछली अवधि
Current period|Periodo actual|Período atual|Période actuelle|Aktueller Zeitraum|Periode saat ini|वर्तमान अवधि
Earlier period|Periodo previo|Período anterior|Période antérieure|Früherer Zeitraum|Periode sebelumnya|पहले की अवधि
Next period|Siguiente periodo|Próximo período|Période suivante|Nächster Zeitraum|Periode berikutnya|अगली अवधि
Back to today|Volver a hoy|Voltar para hoje|Retour à aujourd’hui|Zurück zu heute|Kembali ke hari ini|आज पर लौटें
Logged days|Días registrados|Dias registrados|Jours notés|Erfasste Tage|Hari tercatat|दर्ज दिन
Weight entries|Registros de peso|Registros de peso|Mesures de poids|Gewichtseinträge|Catatan berat|वज़न रिकॉर्ड
Vital entries|Signos vitales|Sinais vitais|Constantes notées|Vitalwerte|Tanda vital|महत्वपूर्ण संकेत
No health entries in this period.|Sin registros de salud en este periodo.|Sem registros de saúde neste período.|Aucune donnée de santé sur cette période.|Keine Gesundheitsdaten in diesem Zeitraum.|Tidak ada catatan kesehatan pada periode ini.|इस अवधि में स्वास्थ्य रिकॉर्ड नहीं हैं।
Symptoms recorded|Síntomas registrados|Sintomas registrados|Symptômes notés|Erfasste Symptome|Gejala tercatat|दर्ज लक्षण
No symptoms recorded.|Sin síntomas registrados.|Sem sintomas registrados.|Aucun symptôme noté.|Keine Symptome erfasst.|Tidak ada gejala tercatat.|कोई लक्षण दर्ज नहीं।
No check-ins yet.|Aún no hay registros.|Ainda sem registros.|Aucun suivi pour l’instant.|Noch keine Check-ins.|Belum ada catatan.|अभी कोई रिकॉर्ड नहीं।
Delete entry|Eliminar registro|Excluir registro|Supprimer l’entrée|Eintrag löschen|Hapus catatan|रिकॉर्ड हटाएँ
Blood pressure & pulse|Presión arterial y pulso|Pressão e pulso|Tension et pouls|Blutdruck & Puls|Tekanan darah & nadi|रक्तचाप और नाड़ी
Add reading|Añadir medición|Adicionar medição|Ajouter une mesure|Messwert hinzufügen|Tambah pengukuran|माप जोड़ें
Systolic|Sistólica|Sistólica|Systolique|Systolisch|Sistolik|सिस्टोलिक
Diastolic|Diastólica|Diastólica|Diastolique|Diastolisch|Diastolik|डायस्टोलिक
Pulse|Pulso|Pulso|Pouls|Puls|Nadi|नाड़ी
Reading history|Historial de mediciones|Histórico de medições|Historique des mesures|Messwertverlauf|Riwayat pengukuran|माप इतिहास
No readings yet.|Aún no hay mediciones.|Ainda sem medições.|Aucune mesure.|Noch keine Messwerte.|Belum ada pengukuran.|अभी कोई माप नहीं।
Record reading|Registrar medición|Registrar medição|Noter la mesure|Messwert erfassen|Catat pengukuran|माप दर्ज करें
Save reading|Guardar medición|Salvar medição|Enregistrer la mesure|Messwert speichern|Simpan pengukuran|माप सहेजें
Time|Hora|Hora|Heure|Uhrzeit|Waktu|समय
Enter a valid value|Introduce un valor válido|Informe um valor válido|Saisissez une valeur valide|Gültigen Wert eingeben|Masukkan nilai yang valid|मान्य मान भरें
Reminder set|Recordatorio activado|Lembrete definido|Rappel défini|Erinnerung gesetzt|Pengingat diatur|रिमाइंडर सेट
Mark complete|Marcar completado|Marcar concluído|Marquer terminé|Als erledigt markieren|Tandai selesai|पूर्ण चिह्नित करें
Appointment options|Opciones de cita|Opções da consulta|Options du rendez-vous|Terminoptionen|Opsi janji|अपॉइंटमेंट विकल्प
Pending|Pendientes|Pendentes|En attente|Offen|Tertunda|लंबित
Completed|Completadas|Concluídas|Terminés|Erledigt|Selesai|पूर्ण
None|Ninguno|Nenhum|Aucun|Keine|Tidak ada|कोई नहीं
At time|A la hora|No horário|À l’heure|Zum Zeitpunkt|Tepat waktu|उसी समय
30 min|30 min|30 min|30 min|30 Min.|30 menit|30 मिनट
1 hour|1 hora|1 hora|1 heure|1 Stunde|1 jam|1 घंटा
1 day|1 día|1 dia|1 jour|1 Tag|1 hari|1 दिन
New appointment|Nueva cita|Nova consulta|Nouveau rendez-vous|Neuer Termin|Janji baru|नया अपॉइंटमेंट
Edit appointment|Editar cita|Editar consulta|Modifier le rendez-vous|Termin bearbeiten|Edit janji|अपॉइंटमेंट बदलें
Save appointment|Guardar cita|Salvar consulta|Enregistrer le rendez-vous|Termin speichern|Simpan janji|अपॉइंटमेंट सहेजें
Quick select|Selección rápida|Seleção rápida|Sélection rapide|Schnellauswahl|Pilihan cepat|त्वरित चयन
Prenatal visit|Visita prenatal|Consulta pré-natal|Visite prénatale|Vorsorgetermin|Pemeriksaan prenatal|प्रसवपूर्व जाँच
Lab test|Prueba de laboratorio|Exame laboratorial|Analyse de laboratoire|Labortest|Tes laboratorium|लैब जाँच
Appointment name|Nombre de cita|Nome da consulta|Nom du rendez-vous|Terminname|Nama janji|अपॉइंटमेंट नाम
Enter a name|Introduce un nombre|Informe um nome|Saisissez un nom|Namen eingeben|Masukkan nama|नाम भरें
Appointment date|Fecha de cita|Data da consulta|Date du rendez-vous|Termindatum|Tanggal janji|अपॉइंटमेंट तिथि
Location or clinician|Lugar o médico|Local ou médico|Lieu ou professionnel|Ort oder Arztpraxis|Lokasi atau dokter|स्थान या डॉक्टर
Questions / notes|Preguntas / notas|Perguntas / notas|Questions / notes|Fragen / Notizen|Pertanyaan / catatan|प्रश्न / नोट
Remind before|Recordar antes|Lembrar antes|Rappeler avant|Vorher erinnern|Ingatkan sebelum|पहले याद दिलाएँ
Add shopping item|Añadir compra|Adicionar compra|Ajouter un achat|Einkauf hinzufügen|Tambah belanjaan|खरीदारी जोड़ें
Add task|Añadir tarea|Adicionar tarefa|Ajouter une tâche|Aufgabe hinzufügen|Tambah tugas|कार्य जोड़ें
Your personal checklist|Tu lista personal|Sua lista pessoal|Votre liste personnelle|Deine persönliche Liste|Daftar pribadi Anda|आपकी निजी सूची
Planned week|Semana prevista|Semana planejada|Semaine prévue|Geplante Woche|Minggu direncanakan|नियोजित सप्ताह
Planned birth location|Lugar previsto de parto|Local previsto do parto|Lieu prévu de naissance|Geplanter Geburtsort|Lokasi persalinan|नियोजित जन्म स्थान
Maternity contact|Contacto de maternidad|Contato da maternidade|Contact maternité|Kontakt Geburtsklinik|Kontak maternitas|मातृत्व संपर्क
Support person|Persona de apoyo|Pessoa de apoio|Personne de soutien|Begleitperson|Pendamping|सहयोगी व्यक्ति
Copy plan|Copiar plan|Copiar plano|Copier le plan|Plan kopieren|Salin rencana|योजना कॉपी करें
Plan saved|Plan guardado|Plano salvo|Plan enregistré|Plan gespeichert|Rencana tersimpan|योजना सहेजी गई
Save plan|Guardar plan|Salvar plano|Enregistrer le plan|Plan speichern|Simpan rencana|योजना सहेजें
Add record|Añadir registro|Adicionar registro|Ajouter dossier|Unterlage hinzufügen|Tambah catatan|रिकॉर्ड जोड़ें
Search records|Buscar registros|Buscar registros|Rechercher dossiers|Unterlagen suchen|Cari catatan|रिकॉर्ड खोजें
Lab tests|Pruebas de laboratorio|Exames laboratoriais|Analyses médicales|Labortests|Tes laboratorium|लैब जाँचें
No matching records.|No hay registros coincidentes.|Nenhum registro encontrado.|Aucun dossier correspondant.|Keine passenden Unterlagen.|Tidak ada catatan yang cocok.|कोई रिकॉर्ड नहीं मिला।
Record options|Opciones del registro|Opções do registro|Options du dossier|Unterlagenoptionen|Opsi catatan|रिकॉर्ड विकल्प
Copy|Copiar|Copiar|Copier|Kopieren|Salin|कॉपी करें
Copied|Copiado|Copiado|Copié|Kopiert|Disalin|कॉपी हुआ
Edit record|Editar registro|Editar registro|Modifier le dossier|Unterlage bearbeiten|Edit catatan|रिकॉर्ड बदलें
Save record|Guardar registro|Salvar registro|Enregistrer le dossier|Unterlage speichern|Simpan catatan|रिकॉर्ड सहेजें
Record type|Tipo de registro|Tipo de registro|Type de dossier|Unterlagentyp|Jenis catatan|रिकॉर्ड का प्रकार
Visit date|Fecha de visita|Data da consulta|Date de visite|Besuchsdatum|Tanggal kunjungan|जाँच की तिथि
Record title|Título del registro|Título do registro|Titre du dossier|Titel|Judul catatan|रिकॉर्ड शीर्षक
Clinic|Clínica|Clínica|Clinique|Klinik|Klinik|क्लिनिक
Results / clinician notes|Resultados / notas médicas|Resultados / notas médicas|Résultats / notes médicales|Ergebnisse / Arztnotizen|Hasil / catatan dokter|परिणाम / डॉक्टर के नोट
Currency|Moneda|Moeda|Devise|Währung|Mata uang|मुद्रा
Prenatal care|Atención prenatal|Cuidados pré-natais|Soins prénataux|Vorsorge|Perawatan prenatal|प्रसवपूर्व देखभाल
Baby items|Artículos para bebé|Itens do bebê|Articles bébé|Babyartikel|Perlengkapan bayi|शिशु की वस्तुएँ
Mama items|Artículos para mamá|Itens da mamãe|Articles maman|Mama-Artikel|Perlengkapan ibu|माँ की वस्तुएँ
Travel|Viajes|Viagem|Voyage|Reisen|Perjalanan|यात्रा
Other|Otros|Outros|Autre|Andere|Lainnya|अन्य
Total spending|Gasto total|Gasto total|Dépenses totales|Gesamtausgaben|Total pengeluaran|कुल खर्च
All time|Todo el tiempo|Todo o período|Toute la période|Gesamte Zeit|Sepanjang waktu|सभी समय
Add expense|Añadir gasto|Adicionar despesa|Ajouter une dépense|Ausgabe hinzufügen|Tambah pengeluaran|खर्च जोड़ें
By category|Por categoría|Por categoria|Par catégorie|Nach Kategorie|Per kategori|श्रेणी अनुसार
Expense history|Historial de gastos|Histórico de despesas|Historique des dépenses|Ausgabenverlauf|Riwayat pengeluaran|खर्च इतिहास
Edit expense|Editar gasto|Editar despesa|Modifier la dépense|Ausgabe bearbeiten|Edit pengeluaran|खर्च बदलें
Save expense|Guardar gasto|Salvar despesa|Enregistrer la dépense|Ausgabe speichern|Simpan pengeluaran|खर्च सहेजें
Amount|Importe|Valor|Montant|Betrag|Jumlah|राशि
Invalid amount|Importe no válido|Valor inválido|Montant invalide|Ungültiger Betrag|Jumlah tidak valid|अमान्य राशि
Expense name|Nombre del gasto|Nome da despesa|Nom de dépense|Ausgabenname|Nama pengeluaran|खर्च का नाम
Medical record|Registro médico|Registro médico|Dossier médical|Arztunterlage|Rekam medis|मेडिकल रिकॉर्ड
Expense|Gasto|Despesa|Dépense|Ausgabe|Pengeluaran|खर्च
Photo memory|Recuerdo fotográfico|Memória em foto|Souvenir photo|Fotoerinnerung|Kenangan foto|फ़ोटो स्मृति
Quick capture|Registro rápido|Registro rápido|Note rapide|Schnellerfassung|Catat cepat|त्वरित रिकॉर्ड
What would you like to record?|¿Qué quieres registrar?|O que deseja registrar?|Que souhaitez-vous noter ?|Was möchtest du erfassen?|Apa yang ingin dicatat?|आप क्या दर्ज करना चाहती हैं?
Rest|Descanso|Descanso|Repos|Ruhe|Istirahat|आराम
Personal|Personal|Pessoal|Personnel|Persönlich|Pribadi|व्यक्तिगत
Routine calendar|Calendario de rutinas|Calendário de rotinas|Calendrier de routines|Routinenkalender|Kalender rutinitas|दिनचर्या कैलेंडर
Your care plan|Tu plan de cuidados|Seu plano de cuidados|Votre plan de soins|Dein Pflegeplan|Rencana perawatan Anda|आपकी देखभाल योजना
Previous day|Día anterior|Dia anterior|Jour précédent|Vorheriger Tag|Hari sebelumnya|पिछला दिन
Next day|Día siguiente|Dia seguinte|Jour suivant|Nächster Tag|Hari berikutnya|अगला दिन
Daily schedule|Horario diario|Agenda diária|Programme quotidien|Tagesplan|Jadwal harian|दैनिक कार्यक्रम
Edit routine|Editar rutina|Editar rotina|Modifier la routine|Routine bearbeiten|Edit rutinitas|दिनचर्या बदलें
Manage plans|Gestionar planes|Gerenciar planos|Gérer les plans|Pläne verwalten|Kelola rencana|योजनाएँ प्रबंधित करें
Every day|Cada día|Todos os dias|Chaque jour|Jeden Tag|Setiap hari|हर दिन
Delete routine|Eliminar rutina|Excluir rotina|Supprimer la routine|Routine löschen|Hapus rutinitas|दिनचर्या हटाएँ
Add plan|Añadir plan|Adicionar plano|Ajouter un plan|Plan hinzufügen|Tambah rencana|योजना जोड़ें
Create a plan|Crear un plan|Criar plano|Créer un plan|Plan erstellen|Buat rencana|योजना बनाएँ
Edit plan|Editar plan|Editar plano|Modifier le plan|Plan bearbeiten|Edit rencana|योजना बदलें
Task name|Nombre de tarea|Nome da tarefa|Nom de tâche|Aufgabenname|Nama tugas|कार्य का नाम
Planned time|Hora prevista|Horário planejado|Heure prévue|Geplante Uhrzeit|Waktu direncanakan|नियोजित समय
Repeat on|Repetir los días|Repetir nos dias|Répéter le|Wiederholen am|Ulangi pada|इन दिनों दोहराएँ
Your note|Tu nota|Sua nota|Votre note|Deine Notiz|Catatan Anda|आपका नोट
Urgent warning signs|Señales de alarma|Sinais de alerta|Signes d’alerte|Dringende Warnzeichen|Tanda bahaya|आपात चेतावनी संकेत
A personal journal, not a diagnostic tool or substitute for medical advice.|Un diario personal, no un diagnóstico ni sustituto del consejo médico.|Um diário pessoal, não uma ferramenta diagnóstica nem substituto de orientação médica.|Un journal personnel, pas un outil de diagnostic ni un avis médical.|Ein persönliches Tagebuch, kein Diagnosewerkzeug oder Ersatz für ärztlichen Rat.|Jurnal pribadi, bukan alat diagnosis atau pengganti nasihat medis.|निजी डायरी, निदान का उपकरण या चिकित्सकीय सलाह का विकल्प नहीं।
No fixed kick number establishes wellbeing. Contact maternity care immediately if movements decrease, stop or change. Do not wait for the goal.|Ningún número fijo de movimientos garantiza el bienestar. Contacta de inmediato con maternidad si disminuyen, cesan o cambian. No esperes a alcanzar la meta.|Nenhum número fixo de movimentos confirma o bem-estar. Contate imediatamente a maternidade se diminuírem, pararem ou mudarem. Não espere a meta.|Aucun nombre fixe de mouvements ne garantit le bien-être. Contactez immédiatement la maternité s’ils diminuent, cessent ou changent. N’attendez pas l’objectif.|Keine feste Anzahl von Bewegungen bestätigt das Wohlbefinden. Kontaktiere sofort die Geburtsklinik, wenn Bewegungen abnehmen, aufhören oder sich verändern. Warte nicht auf das Ziel.|Tidak ada jumlah gerakan tetap yang memastikan kesejahteraan bayi. Segera hubungi layanan persalinan jika gerakan berkurang, berhenti, atau berubah. Jangan menunggu target.|हलचल की कोई निश्चित संख्या शिशु के स्वस्थ होने की पुष्टि नहीं करती। हलचल कम हो, रुक जाए या बदल जाए तो तुरंत प्रसूति सेवा से संपर्क करें। लक्ष्य का इंतज़ार न करें।
This is a personal recording goal, not a fetal health threshold.|Es una meta personal de registro, no un umbral de salud fetal.|É uma meta pessoal de registro, não um limite de saúde fetal.|C’est un objectif de suivi personnel, pas un seuil de santé fœtale.|Dies ist ein persönliches Aufzeichnungsziel, kein Schwellenwert für fetale Gesundheit.|Ini target pencatatan pribadi, bukan ambang kesehatan janin.|यह व्यक्तिगत रिकॉर्ड लक्ष्य है, भ्रूण स्वास्थ्य की सीमा नहीं।
Ready to record|Listo para registrar|Pronto para registrar|Prêt à enregistrer|Bereit zum Aufzeichnen|Siap mencatat|रिकॉर्ड के लिए तैयार
Timing in progress|Cronómetro en marcha|Cronômetro em andamento|Chronomètre en cours|Zeitmessung läuft|Pengukuran berlangsung|समय माप जारी
Last duration|Última duración|Última duração|Dernière durée|Letzte Dauer|Durasi terakhir|पिछली अवधि
Start-to-start interval|Intervalo entre inicios|Intervalo entre inícios|Intervalle de début à début|Intervall von Start zu Start|Jarak awal ke awal|शुरुआत से शुरुआत अंतराल
Contraction history|Historial de contracciones|Histórico de contrações|Historique des contractions|Wehenverlauf|Riwayat kontraksi|संकुचन इतिहास
Add to bag|Añadir a la bolsa|Adicionar à mala|Ajouter à la valise|Zur Tasche hinzufügen|Tambah ke tas|बैग में जोड़ें
Bump|Barriga|Barriga|Ventre|Babybauch|Perut hamil|बेबी बंप
Memory|Recuerdo|Memória|Souvenir|Erinnerung|Kenangan|याद
Photo unavailable|Foto no disponible|Foto indisponível|Photo indisponible|Foto nicht verfügbar|Foto tidak tersedia|फ़ोटो उपलब्ध नहीं
Add photo|Añadir foto|Adicionar foto|Ajouter une photo|Foto hinzufügen|Tambah foto|फ़ोटो जोड़ें
Every little moment|Cada pequeño momento|Cada pequeno momento|Chaque petit moment|Jeder kleine Moment|Setiap momen kecil|हर छोटा पल
Stored privately on this device|Guardado en este dispositivo|Salvo neste dispositivo|Stocké sur cet appareil|Privat auf diesem Gerät|Tersimpan di perangkat ini|इसी डिवाइस पर निजी संग्रह
Filter by week|Filtrar por semana|Filtrar por semana|Filtrer par semaine|Nach Woche filtern|Filter per minggu|सप्ताह के अनुसार फ़िल्टर
All weeks|Todas las semanas|Todas as semanas|Toutes les semaines|Alle Wochen|Semua minggu|सभी सप्ताह
By week|Por semana|Por semana|Par semaine|Nach Woche|Per minggu|सप्ताह अनुसार
Compare bump photos|Comparar fotos de barriga|Comparar fotos da barriga|Comparer les photos du ventre|Bauchfotos vergleichen|Bandingkan foto kehamilan|बेबी बंप फ़ोटो तुलना
Start your photo journal|Empieza tu álbum|Comece seu álbum|Commencez votre album|Beginne dein Fotoalbum|Mulai album foto|अपना फ़ोटो एल्बम शुरू करें
No matching photos|No hay fotos coincidentes|Nenhuma foto encontrada|Aucune photo correspondante|Keine passenden Fotos|Tidak ada foto yang cocok|कोई फ़ोटो नहीं मिली
Save a moment|Guardar un momento|Salvar um momento|Garder un moment|Moment speichern|Simpan momen|पल सहेजें
Edit memory|Editar recuerdo|Editar memória|Modifier le souvenir|Erinnerung bearbeiten|Edit kenangan|याद बदलें
Save photo|Guardar foto|Salvar foto|Enregistrer la photo|Foto speichern|Simpan foto|फ़ोटो सहेजें
Choose a photo|Elegir una foto|Escolher uma foto|Choisir une photo|Foto auswählen|Pilih foto|फ़ोटो चुनें
Choose from device|Elegir del dispositivo|Escolher do dispositivo|Choisir sur l’appareil|Vom Gerät auswählen|Pilih dari perangkat|डिवाइस से चुनें
Change photo|Cambiar foto|Alterar foto|Changer la photo|Foto ändern|Ubah foto|फ़ोटो बदलें
Memory type|Tipo de recuerdo|Tipo de memória|Type de souvenir|Erinnerungstyp|Jenis kenangan|याद का प्रकार
Photo date|Fecha de foto|Data da foto|Date de la photo|Fotodatum|Tanggal foto|फ़ोटो की तिथि
Memory note|Nota del recuerdo|Nota da memória|Note du souvenir|Erinnerungsnotiz|Catatan kenangan|याद का नोट
Photo saved|Foto guardada|Foto salva|Photo enregistrée|Foto gespeichert|Foto tersimpan|फ़ोटो सहेजी गई
Photo|Foto|Foto|Photo|Foto|Foto|फ़ोटो
Photo removed|Foto eliminada|Foto excluída|Photo supprimée|Foto gelöscht|Foto dihapus|फ़ोटो हटा दी गई
Photo options|Opciones de foto|Opções da foto|Options de la photo|Fotooptionen|Opsi foto|फ़ोटो विकल्प
Delete photo|Eliminar foto|Excluir foto|Supprimer la photo|Foto löschen|Hapus foto|फ़ोटो हटाएँ
Compare photos|Comparar fotos|Comparar fotos|Comparer les photos|Fotos vergleichen|Bandingkan foto|फ़ोटो तुलना
Choose photo|Elegir foto|Escolher foto|Choisir une photo|Foto auswählen|Pilih foto|फ़ोटो चुनें
Change|Cambiar|Alterar|Changer|Ändern|Ubah|बदलें
Pregnancy progress|Progreso del embarazo|Progresso da gravidez|Progression de grossesse|Schwangerschaftsfortschritt|Progres kehamilan|गर्भावस्था प्रगति
No account · No cloud sync|Sin cuenta · Sin nube|Sem conta · Sem nuvem|Sans compte · Sans cloud|Kein Konto · Keine Cloud|Tanpa akun · Tanpa cloud|खाता नहीं · क्लाउड सिंक नहीं
Mamá Journey · Version 2.3.0|Mamá Journey · Versión 2.3.0|Mamá Journey · Versão 2.3.0|Mamá Journey · Version 2.3.0|Mamá Journey · Version 2.3.0|Mamá Journey · Versi 2.3.0|Mamá Journey · संस्करण 2.3.0
No matching entries.|No hay registros coincidentes.|Nenhum registro encontrado.|Aucune entrée correspondante.|Keine passenden Einträge.|Tidak ada catatan yang cocok.|कोई रिकॉर्ड नहीं मिला।
For concerning symptoms, seek medical care promptly. Do not wait for this app.|Si tienes síntomas preocupantes, busca atención médica de inmediato. No esperes a la app.|Em caso de sintomas preocupantes, procure atendimento rapidamente. Não espere pelo app.|En cas de symptômes inquiétants, consultez rapidement. N’attendez pas l’application.|Suche bei besorgniserregenden Symptomen zeitnah ärztliche Hilfe. Warte nicht auf die App.|Jika mengalami gejala mengkhawatirkan, segera cari bantuan medis. Jangan menunggu aplikasi.|चिंताजनक लक्षणों पर तुरंत चिकित्सा सहायता लें। ऐप का इंतज़ार न करें।
1. Intended use|1. Uso previsto|1. Uso pretendido|1. Usage prévu|1. Bestimmungsgemäße Nutzung|1. Tujuan penggunaan|1. उपयोग का उद्देश्य
2. Limits of tracking data|2. Límites del seguimiento|2. Limites do acompanhamento|2. Limites du suivi|2. Grenzen der Aufzeichnung|2. Batas data pelacakan|2. ट्रैकिंग डेटा की सीमाएँ
3. When urgent care is needed|3. Cuándo buscar atención urgente|3. Quando buscar atendimento urgente|3. Quand consulter en urgence|3. Wann dringende Hilfe nötig ist|3. Kapan memerlukan bantuan darurat|3. आपात देखभाल कब चाहिए
4. Content and references|4. Contenido y referencias|4. Conteúdo e referências|4. Contenu et références|4. Inhalte und Quellen|4. Konten dan referensi|4. सामग्री और संदर्भ
5. Responsible use|5. Uso responsable|5. Uso responsável|5. Usage responsable|5. Verantwortliche Nutzung|5. Penggunaan yang bertanggung jawab|5. ज़िम्मेदार उपयोग
Mamá Journey is an educational resource and personal pregnancy diary. It is not a medical device and does not diagnose, treat, cure, or prevent any medical condition. Its content is not a substitute for advice, examination, diagnosis or treatment by qualified healthcare professionals.|Mamá Journey es un recurso educativo y diario personal de embarazo. No es un producto sanitario y no diagnostica, trata, cura ni previene enfermedades. Su contenido no sustituye el consejo, examen, diagnóstico o tratamiento de profesionales sanitarios cualificados.|Mamá Journey é um recurso educacional e diário pessoal de gravidez. Não é um dispositivo médico e não diagnostica, trata, cura nem previne doenças. O conteúdo não substitui orientação, exame, diagnóstico ou tratamento de profissionais de saúde qualificados.|Mamá Journey est une ressource éducative et un journal personnel de grossesse. Ce n’est pas un dispositif médical et il ne diagnostique, ne traite, ne guérit ni ne prévient aucune maladie. Son contenu ne remplace pas les conseils, examens, diagnostics ou traitements de professionnels de santé qualifiés.|Mamá Journey ist eine Bildungsressource und ein persönliches Schwangerschaftstagebuch. Die App ist kein Medizinprodukt und dient nicht der Diagnose, Behandlung, Heilung oder Vorbeugung von Erkrankungen. Ihre Inhalte ersetzen keine Beratung, Untersuchung, Diagnose oder Behandlung durch qualifizierte Gesundheitsfachkräfte.|Mamá Journey adalah sumber edukasi dan jurnal kehamilan pribadi. Aplikasi ini bukan perangkat medis dan tidak mendiagnosis, mengobati, menyembuhkan, atau mencegah kondisi medis. Kontennya bukan pengganti saran, pemeriksaan, diagnosis, atau perawatan tenaga kesehatan yang berkualifikasi.|Mamá Journey एक शैक्षिक संसाधन और निजी गर्भावस्था डायरी है। यह चिकित्सा उपकरण नहीं है और किसी रोग का निदान, उपचार, इलाज या रोकथाम नहीं करता। इसकी सामग्री योग्य स्वास्थ्य पेशेवरों की सलाह, जाँच, निदान या उपचार का विकल्प नहीं है।
Gestational age, estimated due date, size illustrations, charts, symptom records, movement and contraction counters are for record-keeping and general reference. Results can vary due to inputs, estimation methods and individual pregnancies. Do not use them to establish maternal or fetal wellbeing, identify abnormalities, change medicines, skip appointments or decide when to give birth.|La edad gestacional, fecha probable de parto, tamaños, gráficos, síntomas y contadores de movimientos y contracciones son para registro y referencia. Los resultados varían según los datos, estimaciones y cada embarazo. No los uses para confirmar el bienestar materno o fetal, detectar anomalías, cambiar medicamentos, omitir citas ni decidir cuándo dar a luz.|Idade gestacional, data prevista do parto, tamanhos, gráficos, sintomas e contadores de movimentos e contrações servem para registro e referência. Os resultados podem variar com dados, estimativas e cada gestação. Não os use para confirmar o bem-estar materno ou fetal, identificar anormalidades, alterar medicamentos, faltar a consultas ou decidir quando dar à luz.|L’âge gestationnel, la date prévue, les tailles, graphiques, symptômes et compteurs de mouvements et contractions servent au suivi et à titre de référence. Les résultats varient selon les saisies, estimations et grossesses. Ne les utilisez pas pour confirmer le bien-être maternel ou fœtal, identifier une anomalie, modifier un traitement, manquer un rendez-vous ou décider de la date d’accouchement.|Schwangerschaftsalter, geschätzter Geburtstermin, Größen, Diagramme, Symptome und Bewegungs- bzw. Wehenzähler dienen der Aufzeichnung und Orientierung. Ergebnisse können je nach Eingaben, Schätzung und Schwangerschaft variieren. Nutze sie nicht, um das Wohlbefinden von Mutter oder Baby zu bestätigen, Auffälligkeiten zu erkennen, Medikamente zu ändern, Termine auszulassen oder den Geburtszeitpunkt zu bestimmen.|Usia kehamilan, perkiraan lahir, ilustrasi ukuran, grafik, catatan gejala, penghitung gerakan dan kontraksi hanya untuk pencatatan dan referensi. Hasil dapat berbeda karena input, metode estimasi, dan tiap kehamilan. Jangan gunakan untuk memastikan kesehatan ibu atau janin, mengenali kelainan, mengubah obat, melewatkan pemeriksaan, atau memutuskan waktu persalinan.|गर्भकाल, अनुमानित प्रसव तिथि, आकार, चार्ट, लक्षण और हलचल व संकुचन की गिनती केवल रिकॉर्ड और सामान्य संदर्भ के लिए हैं। जानकारी, अनुमान विधि और हर गर्भावस्था के अनुसार परिणाम बदल सकते हैं। इनसे माँ या भ्रूण का स्वास्थ्य, असामान्यताएँ, दवा में बदलाव, जाँच छोड़ने या प्रसव का समय तय न करें।
The app is not an emergency service and does not monitor health in real time. Contact maternity care immediately for reduced, absent or changed fetal movements, bleeding, suspected ruptured membranes or possible preterm labour. For severe pain, breathing difficulties, chest pain, fainting, severe headache with visual changes or other dangerous symptoms, call local emergency services or seek emergency care immediately. This list is not exhaustive; do not wait for an app alert.|La app no es un servicio de urgencias ni monitoriza la salud en tiempo real. Contacta de inmediato con maternidad si disminuyen, desaparecen o cambian los movimientos fetales, si hay sangrado, posible rotura de bolsa o parto prematuro. Ante dolor intenso, dificultad respiratoria, dolor torácico, desmayo, cefalea intensa con cambios visuales u otros síntomas graves, llama a emergencias o acude a urgencias de inmediato. La lista no es exhaustiva; no esperes una alerta.|O app não é serviço de emergência nem monitora a saúde em tempo real. Contate imediatamente a maternidade se os movimentos fetais diminuírem, cessarem ou mudarem, houver sangramento, suspeita de bolsa rota ou parto prematuro. Em caso de dor intensa, dificuldade respiratória, dor no peito, desmaio, cefaleia intensa com alterações visuais ou outros sintomas graves, chame a emergência local ou procure pronto atendimento imediatamente. A lista não é completa; não espere um alerta.|L’application n’est pas un service d’urgence et ne surveille pas la santé en temps réel. Contactez immédiatement la maternité en cas de diminution, absence ou changement des mouvements fœtaux, de saignement, de suspicion de rupture des membranes ou de travail prématuré. En cas de douleur intense, difficulté à respirer, douleur thoracique, évanouissement, forte céphalée avec troubles visuels ou autre symptôme dangereux, appelez les urgences locales ou consultez immédiatement. Liste non exhaustive ; n’attendez pas d’alerte.|Die App ist kein Notdienst und überwacht die Gesundheit nicht in Echtzeit. Kontaktiere sofort die Geburtsklinik bei weniger, fehlenden oder veränderten Kindsbewegungen, Blutungen, vermutetem Blasensprung oder möglichen vorzeitigen Wehen. Bei starken Schmerzen, Atemnot, Brustschmerzen, Ohnmacht, starken Kopfschmerzen mit Sehstörungen oder anderen gefährlichen Symptomen rufe den örtlichen Notruf oder suche sofort eine Notaufnahme auf. Die Liste ist nicht vollständig; warte nicht auf eine App-Warnung.|Aplikasi bukan layanan darurat dan tidak memantau kesehatan secara real time. Segera hubungi layanan persalinan jika gerakan janin berkurang, tidak ada atau berubah, terjadi perdarahan, diduga ketuban pecah, atau kemungkinan persalinan prematur. Jika nyeri hebat, sulit bernapas, nyeri dada, pingsan, sakit kepala berat dengan gangguan penglihatan, atau gejala berbahaya lainnya, hubungi layanan darurat setempat atau segera ke IGD. Daftar ini tidak lengkap; jangan menunggu peringatan aplikasi.|ऐप आपात सेवा नहीं है और वास्तविक समय में स्वास्थ्य निगरानी नहीं करता। भ्रूण की हलचल कम हो, बंद हो या बदल जाए, रक्तस्राव हो, पानी की थैली फटने का संदेह या समयपूर्व प्रसव के संकेत हों तो तुरंत प्रसूति सेवा से संपर्क करें। तेज दर्द, साँस की तकलीफ़, सीने में दर्द, बेहोशी, दृष्टि बदलाव के साथ तेज सिरदर्द या अन्य खतरनाक लक्षण पर स्थानीय आपात सेवा को कॉल करें या तुरंत आपात चिकित्सा लें। सूची पूरी नहीं है; ऐप की चेतावनी की प्रतीक्षा न करें।
Articles are original educational summaries informed by public health sources such as the NHS, CDC and MedlinePlus; they are not publications issued by those organizations. Obstetric clinician review has not been confirmed. Guidance may change or differ by country and individual circumstances. Check the sources and consult a professional before making decisions.|Los artículos son resúmenes educativos basados en fuentes públicas como NHS, CDC y MedlinePlus; no son publicaciones de esas organizaciones. No se ha confirmado una revisión obstétrica. Las recomendaciones pueden cambiar o variar por país y situación. Consulta las fuentes y a un profesional antes de decidir.|Os artigos são resumos educacionais baseados em fontes públicas como NHS, CDC e MedlinePlus, não publicações dessas organizações. A revisão por obstetra não foi confirmada. As orientações podem mudar ou variar por país e situação. Verifique as fontes e consulte um profissional antes de decidir.|Les articles sont des synthèses éducatives fondées sur des sources publiques comme NHS, CDC et MedlinePlus, et non des publications de ces organismes. Une validation obstétricale n’a pas été confirmée. Les recommandations peuvent évoluer ou varier selon le pays et la situation. Vérifiez les sources et consultez un professionnel avant de décider.|Die Artikel sind eigene Bildungszusammenfassungen auf Basis öffentlicher Gesundheitsquellen wie NHS, CDC und MedlinePlus, keine Publikationen dieser Organisationen. Eine geburtshilfliche Fachprüfung ist nicht bestätigt. Empfehlungen können sich ändern oder nach Land und Situation unterscheiden. Prüfe die Quellen und hole fachlichen Rat ein.|Artikel adalah ringkasan edukasi berdasarkan sumber kesehatan publik seperti NHS, CDC, dan MedlinePlus, bukan publikasi organisasi tersebut. Tinjauan dokter obstetri belum dipastikan. Panduan dapat berubah atau berbeda menurut negara dan kondisi individu. Periksa sumber dan konsultasikan kepada tenaga profesional sebelum mengambil keputusan.|लेख NHS, CDC और MedlinePlus जैसे सार्वजनिक स्वास्थ्य स्रोतों पर आधारित मौलिक शैक्षिक सार हैं, उन संस्थाओं के प्रकाशन नहीं। प्रसूति विशेषज्ञ द्वारा समीक्षा की पुष्टि नहीं हुई है। मार्गदर्शन बदल सकता है या देश और परिस्थिति के अनुसार भिन्न हो सकता है। निर्णय से पहले स्रोत जाँचें और विशेषज्ञ से सलाह लें।
Check the accuracy of inputs, keep official medical records as directed by your care team, and do not rely solely on app reminders. Data and reminders are not guaranteed to be complete or uninterrupted. Nothing here limits rights that cannot be excluded under applicable law.|Comprueba los datos, conserva los registros médicos oficiales según tu equipo de salud y no dependas solo de los recordatorios de la app. No se garantiza que los datos o recordatorios sean completos o ininterrumpidos. Nada limita derechos irrenunciables según la ley aplicable.|Verifique os dados, mantenha os registros médicos oficiais conforme sua equipe e não dependa apenas dos lembretes do app. Não há garantia de dados e lembretes completos ou ininterruptos. Nada limita direitos que não possam ser excluídos pela lei aplicável.|Vérifiez vos saisies, conservez les dossiers médicaux officiels selon votre équipe de soins et ne comptez pas uniquement sur les rappels. Les données et rappels ne sont pas garantis complets ou ininterrompus. Rien ne limite les droits impératifs prévus par la loi applicable.|Prüfe die Eingaben, bewahre offizielle Arztunterlagen nach Anweisung deines Betreuungsteams auf und verlasse dich nicht allein auf App-Erinnerungen. Vollständige oder unterbrechungsfreie Daten und Erinnerungen sind nicht garantiert. Gesetzlich unabdingbare Rechte bleiben unberührt.|Periksa akurasi input, simpan rekam medis resmi sesuai arahan tenaga kesehatan, dan jangan hanya mengandalkan pengingat aplikasi. Data dan pengingat tidak dijamin lengkap atau tanpa gangguan. Tidak ada ketentuan yang membatasi hak yang tidak dapat dikecualikan menurut hukum berlaku.|भरी जानकारी की सटीकता जाँचें, स्वास्थ्य दल के निर्देश के अनुसार आधिकारिक मेडिकल रिकॉर्ड रखें और केवल ऐप रिमाइंडर पर निर्भर न रहें। डेटा और रिमाइंडर के पूर्ण या निर्बाध होने की गारंटी नहीं है। लागू कानून के तहत जिन अधिकारों को हटाया नहीं जा सकता, उन्हें यह सीमित नहीं करता।
Poppy seed|Semilla de amapola|Semente de papoula|Graine de pavot|Mohnsamen|Biji poppy|खसखस
Sesame seed|Sésamo|Gergelim|Graine de sésame|Sesamsamen|Biji wijen|तिल
Pea|Guisante|Ervilha|Petit pois|Erbse|Kacang polong|मटर
Grape|Uva|Uva|Raisin|Traube|Anggur|अंगूर
Raspberry|Frambuesa|Framboesa|Framboise|Himbeere|Rasberi|रसभरी
Strawberry|Fresa|Morango|Fraise|Erdbeere|Stroberi|स्ट्रॉबेरी
Small grape|Uva pequeña|Uva pequena|Petit raisin|Kleine Traube|Anggur kecil|छोटा अंगूर
Small strawberry|Fresa pequeña|Morango pequeno|Petite fraise|Kleine Erdbeere|Stroberi kecil|छोटी स्ट्रॉबेरी
Mango|Mango|Manga|Mangue|Mango|Mangga|आम
Large cantaloupe|Melón cantalupo grande|Melão cantalupo grande|Gros cantaloup|Große Cantaloupe-Melone|Melon cantaloupe besar|बड़ा खरबूजा
Large honeydew|Melón dulce grande|Melão doce grande|Gros melon miel|Große Honigmelone|Melon madu besar|बड़ा हनीड्यू खरबूजा
Estimated weight|Peso estimado|Peso estimado|Poids estimé|Geschätztes Gewicht|Perkiraan berat|अनुमानित वज़न
Length|Longitud|Comprimento|Longueur|Länge|Panjang|लंबाई
head to heel|cabeza a talón|cabeça ao calcanhar|tête aux talons|Kopf bis Ferse|kepala hingga tumit|सिर से एड़ी तक
Illustrative comparison, not your baby’s measurement. *Until week 19 it compares crown-to-rump length; from week 20 it compares estimated weight, as no fruit is as long as your baby.|Comparación ilustrativa, no es la medida de tu bebé. *Hasta la semana 19 compara la longitud cabeza-nalgas; desde la semana 20 compara el peso estimado, porque ninguna fruta es tan larga como tu bebé.|Comparação ilustrativa, não é a medida do seu bebê. *Até a semana 19 compara o comprimento cabeça-nádegas; a partir da semana 20 compara o peso estimado, pois nenhuma fruta é tão longa quanto o bebê.|Comparaison indicative, pas la mesure de votre bébé. *Jusqu’à la semaine 19, on compare la longueur tête-fesses ; dès la semaine 20, le poids estimé, car aucun fruit n’est aussi long que bébé.|Veranschaulichender Vergleich, nicht die Größe Ihres Babys. *Bis Woche 19 wird die Scheitel-Steiß-Länge verglichen, ab Woche 20 das geschätzte Gewicht, da keine Frucht so lang ist wie Ihr Baby.|Perbandingan ilustrasi, bukan ukuran bayi Anda. *Hingga minggu 19 dibandingkan panjang kepala-bokong; mulai minggu 20 dibandingkan perkiraan berat, karena tidak ada buah sepanjang bayi Anda.|उदाहरण के लिए तुलना, आपके शिशु का माप नहीं। *सप्ताह 19 तक सिर से नितंब की लंबाई की तुलना होती है; सप्ताह 20 से अनुमानित वज़न की, क्योंकि कोई फल शिशु जितना लंबा नहीं होता।
Lengths follow the NHS. From week 20, weight is estimated from the Hadlock chart (median) and each fruit has a similar natural weight. These are reference values, not ultrasound results. Illustrations are not to scale.|Las longitudes siguen al NHS. Desde la semana 20, el peso se estima con la tabla de Hadlock (mediana) y cada fruta tiene un peso natural similar. Son valores de referencia, no resultados de ecografía. Las ilustraciones no están a escala.|Os comprimentos seguem o NHS. A partir da semana 20, o peso é estimado pela tabela de Hadlock (mediana) e cada fruta tem peso natural semelhante. São valores de referência, não resultados de ultrassom. As ilustrações não estão em escala.|Les longueurs suivent le NHS. Dès la semaine 20, le poids est estimé selon la table de Hadlock (médiane) et chaque fruit a un poids naturel similaire. Ce sont des valeurs de référence, pas des résultats d’échographie. Illustrations non à l’échelle.|Die Längen folgen dem NHS. Ab Woche 20 wird das Gewicht nach der Hadlock-Tabelle (Median) geschätzt, und jede Frucht hat ein ähnliches natürliches Gewicht. Referenzwerte, keine Ultraschallergebnisse. Abbildungen nicht maßstabsgetreu.|Panjang mengikuti NHS. Mulai minggu 20, berat diperkirakan dari tabel Hadlock (median) dan setiap buah memiliki berat alami serupa. Ini nilai acuan, bukan hasil USG. Ilustrasi tidak sesuai skala.|लंबाई NHS के अनुसार है। सप्ताह 20 से वज़न Hadlock तालिका (माध्यिका) से अनुमानित है और हर फल का प्राकृतिक वज़न लगभग उतना ही है। ये संदर्भ मान हैं, अल्ट्रासाउंड परिणाम नहीं। चित्र वास्तविक अनुपात में नहीं हैं।
Small apricot|Albaricoque pequeño|Damasco pequeno|Petit abricot|Kleine Aprikose|Aprikot kecil|छोटी खुबानी
Fig|Higo|Figo|Figue|Feige|Buah ara|अंजीर
Plum|Ciruela|Ameixa|Prune|Pflaume|Prem|आलूबुखारा
Peach|Melocotón|Pêssego|Pêche|Pfirsich|Persik|आड़ू
Kiwi fruit|Kiwi|Kiwi|Kiwi|Kiwi|Kiwi|कीवी
Apple|Manzana|Maçã|Pomme|Apfel|Apel|सेब
Avocado|Aguacate|Abacate|Avocat|Avocado|Alpukat|एवोकाडो
Pomegranate|Granada|Romã|Grenade|Granatapfel|Delima|अनार
Bell pepper|Pimiento|Pimentão|Poivron|Paprika|Paprika|शिमला मिर्च
Large tomato|Tomate grande|Tomate grande|Grosse tomate|Große Tomate|Tomat besar|बड़ा टमाटर
Banana|Plátano|Banana|Banane|Banane|Pisang|केला
Carrot|Zanahoria|Cenoura|Carotte|Karotte|Wortel|गाजर
Sweet potato|Batata|Batata-doce|Patate douce|Süßkartoffel|Ubi jalar|शकरकंद
Large mango|Mango grande|Manga grande|Grosse mangue|Große Mango|Mangga besar|बड़ा आम
Corn on the cob|Mazorca de maíz|Espiga de milho|Épi de maïs|Maiskolben|Jagung|भुट्टा
Courgette|Calabacín|Abobrinha|Courgette|Zucchini|Zukini|ज़ुकीनी
Cucumber|Pepino|Pepino|Concombre|Gurke|Mentimun|खीरा
Cauliflower|Coliflor|Couve-flor|Chou-fleur|Blumenkohl|Kembang kol|फूलगोभी
Eggplant|Berenjena|Berinjela|Aubergine|Aubergine|Terung|बैंगन
Butternut squash|Calabaza moscada|Abóbora-manteiga|Courge butternut|Butternusskürbis|Labu butternut|बटरनट स्क्वैश
Cabbage|Repollo|Repolho|Chou|Kohl|Kubis|पत्तागोभी
Coconut|Coco|Coco|Noix de coco|Kokosnuss|Kelapa|नारियल
Celery bunch|Manojo de apio|Maço de aipo|Botte de céleri|Bund Sellerie|Seikat seledri|अजवाइन का गुच्छा
Pineapple|Piña|Abacaxi|Ananas|Ananas|Nanas|अनानास
Cantaloupe|Melón cantalupo|Melão cantalupo|Melon cantaloup|Cantaloupe-Melone|Melon cantaloupe|खरबूजा
Honeydew melon|Melón dulce|Melão doce|Melon miel|Honigmelone|Melon madu|मीठा खरबूजा
Romaine lettuce|Lechuga romana|Alface romana|Laitue romaine|Römersalat|Selada romaine|रोमेन सलाद पत्ता
Leek|Puerro|Alho-poró|Poireau|Lauch|Daun bawang|लीक
Rhubarb stalk|Tallo de ruibarbo|Talo de ruibarbo|Tige de rhubarbe|Rhabarberstange|Batang rhubarb|रूबर्ब का डंठल
Small watermelon|Sandía pequeña|Melancia pequena|Petite pastèque|Kleine Wassermelone|Semangka kecil|छोटा तरबूज़
Pumpkin|Calabaza|Abóbora|Citrouille|Kürbis|Labu|कद्दू
Pumpkin or watermelon|Calabaza o sandía|Abóbora ou melancia|Citrouille ou pastèque|Kürbis oder Wassermelone|Labu atau semangka|कद्दू या तरबूज़
Very low|Muy bajo|Muito baixo|Très bas|Sehr niedrig|Sangat rendah|बहुत कम
Low|Bajo|Baixo|Bas|Niedrig|Rendah|कम
Okay|Normal|Normal|Correct|Okay|Biasa|ठीक
Good|Bien|Bem|Bien|Gut|Baik|अच्छा
Great|Genial|Ótimo|Très bien|Sehr gut|Sangat baik|बहुत अच्छा
Nausea|Náuseas|Náusea|Nausée|Übelkeit|Mual|मतली
Fatigue|Fatiga|Fadiga|Fatigue|Müdigkeit|Kelelahan|थकान
Backache|Dolor de espalda|Dor nas costas|Mal de dos|Rückenschmerzen|Nyeri punggung|पीठ दर्द
Heartburn|Acidez|Azia|Brûlures d’estomac|Sodbrennen|Nyeri ulu hati|सीने में जलन
Headache|Dolor de cabeza|Dor de cabeça|Mal de tête|Kopfschmerzen|Sakit kepala|सिरदर्द
Swelling|Hinchazón|Inchaço|Gonflement|Schwellung|Bengkak|सूजन
Cramps|Cólicos|Cólicas|Crampes|Krämpfe|Kram|ऐंठन
Constipation|Estreñimiento|Prisão de ventre|Constipation|Verstopfung|Sembelit|कब्ज़
Poor sleep|Mal sueño|Sono ruim|Mauvais sommeil|Schlechter Schlaf|Sulit tidur|खराब नींद
Dizziness|Mareos|Tontura|Vertiges|Schwindel|Pusing|चक्कर
Breast tenderness|Sensibilidad mamaria|Sensibilidade mamária|Seins sensibles|Empfindliche Brust|Payudara sensitif|स्तनों में कोमलता
Personal documents|Documentos personales|Documentos pessoais|Documents personnels|Persönliche Dokumente|Dokumen pribadi|व्यक्तिगत दस्तावेज़
Comfortable clothing|Ropa cómoda|Roupas confortáveis|Vêtements confortables|Bequeme Kleidung|Pakaian nyaman|आरामदायक कपड़े
Personal toiletries|Artículos de aseo|Itens de higiene|Produits de toilette|Körperpflegeartikel|Perlengkapan mandi|प्रसाधन सामग्री
Slippers|Zapatillas|Chinelos|Chaussons|Hausschuhe|Sandal|चप्पल
Newborn clothes|Ropa de recién nacido|Roupas de recém-nascido|Vêtements nouveau-né|Neugeborenenkleidung|Pakaian bayi baru lahir|नवजात के कपड़े
Newborn diapers|Pañales de recién nacido|Fraldas de recém-nascido|Couches nouveau-né|Neugeborenenwindeln|Popok bayi baru lahir|नवजात डायपर
Soft towels|Toallas suaves|Toalhas macias|Serviettes douces|Weiche Handtücher|Handuk lembut|मुलायम तौलिए
Phone charger|Cargador de teléfono|Carregador de celular|Chargeur de téléphone|Handyladegerät|Pengisi daya ponsel|फ़ोन चार्जर
Laundry bag|Bolsa para ropa sucia|Saco de roupa suja|Sac à linge|Wäschebeutel|Kantong cucian|कपड़े रखने का बैग
Head to heel|Cabeza a talón|Cabeça ao calcanhar|Tête aux talons|Kopf bis Ferse|Kepala hingga tumit|सिर से एड़ी तक
Crown to rump*|Cabeza a nalgas*|Cabeça às nádegas*|Tête aux fesses*|Scheitel-Steiß*|Kepala ke bokong*|सिर से नितंब तक*
Actual sizes vary.|Los tamaños reales varían.|Os tamanhos reais variam.|Les tailles réelles varient.|Tatsächliche Größen variieren.|Ukuran sebenarnya berbeda.|वास्तविक आकार अलग हो सकते हैं।
The earliest weeks|Las primeras semanas|As primeiras semanas|Les premières semaines|Die ersten Wochen|Minggu paling awal|शुरुआती सप्ताह
Ready to meet baby|Listo para conocer al bebé|Pronta para conhecer o bebê|Prête à rencontrer bébé|Bereit für das Baby|Siap bertemu bayi|शिशु से मिलने के लिए तैयार
Hello|Hola|Olá|Bonjour|Hallo|Halo|नमस्ते
Add a baby name|Añadir un nombre|Adicionar um nome|Ajouter un prénom|Namen hinzufügen|Tambahkan nama bayi|शिशु का नाम जोड़ें
Add a name or tap a heart to save a favorite.|Añade un nombre o toca el corazón para guardarlo.|Adicione um nome ou toque no coração para salvar.|Ajoutez un prénom ou touchez le cœur pour le garder.|Füge einen Namen hinzu oder tippe aufs Herz.|Tambahkan nama atau ketuk hati untuk menyimpan.|नाम जोड़ें या पसंदीदा में रखने के लिए दिल दबाएँ।
Add a question|Añadir pregunta|Adicionar pergunta|Ajouter une question|Frage hinzufügen|Tambah pertanyaan|प्रश्न जोड़ें
Add contact|Añadir contacto|Adicionar contato|Ajouter un contact|Kontakt hinzufügen|Tambah kontak|संपर्क जोड़ें
Add people you want to find quickly.|Añade personas que quieras encontrar rápido.|Adicione pessoas que deseja encontrar rapidamente.|Ajoutez les contacts à retrouver rapidement.|Füge wichtige Kontakte hinzu.|Tambahkan orang yang ingin segera dihubungi.|ज़रूरत के समय काम आने वाले संपर्क जोड़ें।
Add your own name|Añadir un nombre propio|Adicionar nome próprio|Ajouter votre prénom|Eigenen Namen hinzufügen|Tambah nama sendiri|अपना नाम जोड़ें
After meal|Después de comer|Após a refeição|Après le repas|Nach dem Essen|Setelah makan|खाने के बाद
Answer notes|Notas de respuesta|Notas da resposta|Notes de réponse|Antwortnotizen|Catatan jawaban|उत्तर के नोट्स
Answered|Respondidas|Respondidas|Répondu|Beantwortet|Terjawab|उत्तर मिले
Ask your doctor|Preguntas al médico|Perguntas ao médico|Questions au médecin|Fragen an den Arzt|Tanya dokter|डॉक्टर से पूछें
Baby name|Nombre del bebé|Nome do bebê|Prénom du bébé|Babyname|Nama bayi|शिशु का नाम
Baby names|Nombres del bebé|Nomes de bebê|Prénoms de bébé|Babynamen|Nama bayi|शिशु के नाम
Before meal|Antes de comer|Antes da refeição|Avant le repas|Vor dem Essen|Sebelum makan|खाने से पहले
Blood glucose|Glucosa en sangre|Glicemia|Glycémie|Blutzucker|Gula darah|रक्त शर्करा
Care contacts|Contactos de cuidado|Contatos de cuidado|Contacts de suivi|Betreuungskontakte|Kontak perawatan|देखभाल के संपर्क
Contact name|Nombre del contacto|Nome do contato|Nom du contact|Kontaktname|Nama kontak|संपर्क का नाम
Could not save data. Try again.|No se pudo guardar. Inténtalo de nuevo.|Não foi possível salvar. Tente novamente.|Enregistrement impossible. Réessayez.|Speichern nicht möglich. Erneut versuchen.|Gagal menyimpan. Coba lagi.|डेटा सहेजा नहीं जा सका। फिर कोशिश करें।
Enter a valid positive number|Introduce un número positivo válido|Insira um número positivo válido|Saisissez un nombre positif valide|Gültige positive Zahl eingeben|Masukkan angka positif yang valid|मान्य धनात्मक संख्या दर्ज करें
Enter the reading from your device|Introduce la lectura de tu dispositivo|Insira a leitura do seu aparelho|Saisissez la mesure de votre appareil|Messwert vom Gerät eingeben|Masukkan hasil dari alat ukur Anda|अपने उपकरण का माप दर्ज करें
Fasting|En ayunas|Em jejum|À jeun|Nüchtern|Puasa|खाली पेट
Favorites|Favoritos|Favoritos|Favoris|Favoriten|Favorit|पसंदीदा
Find a name to fall in love with.|Encuentra un nombre que te encante.|Encontre um nome para amar.|Trouvez un prénom coup de cœur.|Finde einen Namen zum Verlieben.|Temukan nama yang Anda sukai.|अपने शिशु के लिए प्यारा नाम खोजें।
For recording only, not diagnosis or medication adjustments.|Solo para registro, no para diagnosticar ni ajustar medicamentos.|Apenas para registro, não para diagnóstico ou ajuste de medicamentos.|Pour le suivi uniquement, pas pour diagnostiquer ni ajuster les médicaments.|Nur zur Dokumentation, nicht zur Diagnose oder Medikamentenanpassung.|Hanya untuk pencatatan, bukan diagnosis atau perubahan obat.|केवल रिकॉर्ड के लिए, निदान या दवा में बदलाव के लिए नहीं।
Ideas|Ideas|Ideias|Idées|Ideen|Ide|सुझाव
Keep your doctor, hospital and support contacts together.|Guarda juntos los contactos médicos y de apoyo.|Reúna os contatos do médico, hospital e apoio.|Regroupez les contacts du médecin, de l’hôpital et de vos proches.|Arzt, Klinik und Unterstützung an einem Ort.|Simpan kontak dokter, rumah sakit dan pendamping.|डॉक्टर, अस्पताल और सहायक संपर्क एक जगह रखें।
Keep your readings and their context for your visits.|Guarda las mediciones y su contexto para las consultas.|Registre medições e contexto para consultas.|Conservez les mesures et leur contexte pour vos visites.|Messwerte und Kontext für Arztbesuche aufbewahren.|Simpan hasil dan konteks pengukuran untuk kunjungan dokter.|मुलाकात के लिए माप और समय का संदर्भ सहेजें।
Latest reading|Última medición|Última medição|Dernière mesure|Letzter Messwert|Pengukuran terbaru|नवीनतम माप
Log glucose|Registrar glucosa|Registrar glicemia|Noter la glycémie|Blutzucker erfassen|Catat gula darah|शर्करा दर्ज करें
Log reading|Registrar medición|Registrar medição|Noter une mesure|Messwert erfassen|Catat hasil ukur|माप दर्ज करें
Measurement context|Contexto de medición|Contexto da medição|Contexte de mesure|Messkontext|Konteks pengukuran|माप का संदर्भ
Measurement unit|Unidad de medida|Unidade de medida|Unité de mesure|Maßeinheit|Satuan pengukuran|माप की इकाई
My names|Mis nombres|Meus nomes|Mes prénoms|Meine Namen|Nama saya|मेरे नाम
No contacts yet|Aún no hay contactos|Ainda sem contatos|Aucun contact|Noch keine Kontakte|Belum ada kontak|अभी कोई संपर्क नहीं
No names here yet|Aún no hay nombres|Ainda sem nomes|Aucun prénom|Noch keine Namen|Belum ada nama|अभी कोई नाम नहीं
No questions yet|Aún no hay preguntas|Ainda sem perguntas|Aucune question|Noch keine Fragen|Belum ada pertanyaan|अभी कोई प्रश्न नहीं
No readings yet|Aún no hay mediciones|Ainda sem medições|Aucune mesure|Noch keine Messwerte|Belum ada pengukuran|अभी कोई माप नहीं
Open|Pendientes|Pendentes|En attente|Offen|Belum dijawab|बाकी
Options|Opciones|Opções|Options|Optionen|Opsi|विकल्प
Phone number|Teléfono|Telefone|Téléphone|Telefonnummer|Nomor telepon|फ़ोन नंबर
Phone number copied|Teléfono copiado|Telefone copiado|Numéro copié|Telefonnummer kopiert|Nomor disalin|फ़ोन नंबर कॉपी हुआ
Prepare your questions before each visit.|Prepara preguntas antes de cada consulta.|Prepare perguntas antes de cada consulta.|Préparez vos questions avant chaque visite.|Bereite Fragen für jeden Besuch vor.|Siapkan pertanyaan sebelum setiap kunjungan.|हर मुलाकात से पहले प्रश्न तैयार करें।
Question for your doctor|Pregunta para tu médico|Pergunta ao médico|Question à votre médecin|Frage an deinen Arzt|Pertanyaan untuk dokter|डॉक्टर के लिए प्रश्न
Reading|Medición|Medição|Mesure|Messwert|Hasil ukur|माप
Remove favorite|Quitar favorito|Remover favorito|Retirer des favoris|Favorit entfernen|Hapus favorit|पसंदीदा से हटाएँ
Required|Obligatorio|Obrigatório|Obligatoire|Erforderlich|Wajib diisi|आवश्यक
Role|Función|Função|Rôle|Rolle|Peran|भूमिका
Save favorite|Guardar favorito|Salvar favorito|Ajouter aux favoris|Favorit speichern|Simpan favorit|पसंदीदा में सहेजें
Search names|Buscar nombres|Buscar nomes|Rechercher un prénom|Namen suchen|Cari nama|नाम खोजें
Tap below to add your first reading.|Toca abajo para añadir tu primera medición.|Toque abaixo para adicionar sua primeira medição.|Touchez ci-dessous pour ajouter votre première mesure.|Tippe unten für den ersten Messwert.|Ketuk di bawah untuk menambah pengukuran pertama.|पहला माप जोड़ने के लिए नीचे दबाएँ।
This cannot be undone.|Esta acción no se puede deshacer.|Esta ação não pode ser desfeita.|Cette action est irréversible.|Dies kann nicht rückgängig gemacht werden.|Tindakan ini tidak dapat dibatalkan.|इसे वापस नहीं किया जा सकता।
Write down anything you want to discuss at your next visit.|Anota lo que quieras comentar en tu próxima consulta.|Anote o que quer conversar na próxima consulta.|Notez les sujets à aborder lors de votre prochaine visite.|Notiere, was du beim nächsten Besuch besprechen möchtest.|Catat hal yang ingin dibicarakan pada kunjungan berikutnya.|अगली मुलाकात में जिन बातों पर चर्चा करनी है उन्हें लिखें।
Your private notes|Tus notas privadas|Suas notas privadas|Vos notes privées|Deine privaten Notizen|Catatan pribadi Anda|आपके निजी नोट्स
1 month|1 mes|1 mês|1 mois|1 Monat|1 bulan|1 महीना
12 months|12 meses|12 meses|12 mois|12 Monate|12 bulan|12 महीने
An ad-free experience|Sin anuncios|Sem anúncios|Sans publicité|Ohne Werbung|Bebas iklan|विज्ञापन-मुक्त अनुभव
Cancelled. No plan changes.|Cancelado. Sin cambios.|Cancelado. Sem alterações.|Annulé. Aucun changement.|Abgebrochen. Keine Änderungen.|Dibatalkan. Tidak ada perubahan.|रद्द हुआ। योजना में कोई बदलाव नहीं।
Cherish every little moment|Atesora cada momento|Valorize cada momento|Chérissez chaque instant|Genieße jeden Augenblick|Hargai setiap momen kecil|हर छोटे पल को संजोएँ
Choose your plan|Elige tu plan|Escolha seu plano|Choisissez votre offre|Wähle deinen Tarif|Pilih paket Anda|अपनी योजना चुनें
Continue for free|Continuar gratis|Continuar grátis|Continuer gratuitement|Kostenlos weiter|Lanjutkan gratis|मुफ़्त जारी रखें
Continue with Mamá Plus|Continuar con Mamá Plus|Continuar com Mamá Plus|Continuer avec Mamá Plus|Weiter mit Mamá Plus|Lanjutkan dengan Mamá Plus|Mamá Plus के साथ जारी रखें
Explore premium|Descubre Premium|Conheça o Premium|Découvrez Premium|Premium entdecken|Jelajahi premium|प्रीमियम देखें
Focus on you and your baby|Céntrate en ti y tu bebé|Foque em você e seu bebê|Concentrez-vous sur vous et bébé|Für dich und dein Baby|Fokus pada Anda dan bayi|अपने और शिशु पर ध्यान दें
Keep your pregnancy memories|Guarda recuerdos del embarazo|Guarde memórias da gravidez|Gardez vos souvenirs de grossesse|Schwangerschaftserinnerungen bewahren|Simpan kenangan kehamilan|गर्भावस्था की यादें सहेजें
Loading plans…|Cargando planes…|Carregando planos…|Chargement des offres…|Tarife werden geladen…|Memuat paket…|योजनाएँ लोड हो रही हैं…
Monthly plan|Plan mensual|Plano mensal|Offre mensuelle|Monatstarif|Paket bulanan|मासिक योजना
More detailed tracking|Seguimiento detallado|Acompanhamento detalhado|Suivi plus détaillé|Detaillierterer Verlauf|Pelacakan lebih terperinci|विस्तृत निगरानी
Payment through the store when a plan is available.|Pago mediante la tienda cuando haya un plan.|Pagamento pela loja quando houver um plano.|Paiement via la boutique dès qu’une offre est disponible.|Zahlung über den Store, sobald ein Tarif verfügbar ist.|Pembayaran melalui toko saat paket tersedia.|योजना उपलब्ध होने पर स्टोर के माध्यम से भुगतान।
Planned Mamá Plus benefits|Beneficios previstos de Mamá Plus|Benefícios previstos do Mamá Plus|Avantages prévus de Mamá Plus|Geplante Vorteile von Mamá Plus|Rencana manfaat Mamá Plus|Mamá Plus के प्रस्तावित लाभ
Please wait…|Espera…|Aguarde…|Veuillez patienter…|Bitte warten…|Mohon tunggu…|कृपया प्रतीक्षा करें…
Price unavailable|Precio no disponible|Preço indisponível|Prix indisponible|Preis nicht verfügbar|Harga belum tersedia|मूल्य उपलब्ध नहीं
Purchase is pending confirmation.|Compra pendiente de confirmación.|Compra aguardando confirmação.|Achat en attente de confirmation.|Kauf wartet auf Bestätigung.|Pembelian menunggu konfirmasi.|खरीद की पुष्टि लंबित है।
Purchase verified by the store.|Compra verificada por la tienda.|Compra verificada pela loja.|Achat vérifié par la boutique.|Kauf vom Store bestätigt.|Pembelian diverifikasi oleh toko.|खरीद स्टोर से सत्यापित हुई।
Reload subscriptions|Recargar suscripciones|Recarregar assinaturas|Recharger les abonnements|Abos neu laden|Muat ulang langganan|सदस्यताएँ फिर लोड करें
Reports and reading history|Informes e historial de mediciones|Relatórios e histórico de medições|Rapports et historique des mesures|Berichte und Messverlauf|Laporan dan riwayat pengukuran|रिपोर्ट और माप इतिहास
Restore purchases|Restaurar compras|Restaurar compras|Restaurer les achats|Käufe wiederherstellen|Pulihkan pembelian|खरीद पुनर्स्थापित करें
Store not connected · No payment will be taken|Tienda no conectada · Sin cobros|Loja não conectada · Sem cobrança|Boutique non connectée · Aucun paiement|Store nicht verbunden · Keine Zahlung|Toko belum terhubung · Tanpa pembayaran|स्टोर कनेक्ट नहीं · कोई भुगतान नहीं होगा
Store unavailable.|Tienda no disponible.|Loja indisponível.|Boutique indisponible.|Store nicht verfügbar.|Toko tidak tersedia.|स्टोर उपलब्ध नहीं है।
Subscriptions unavailable|Suscripciones no disponibles|Assinaturas indisponíveis|Abonnements indisponibles|Abos nicht verfügbar|Langganan belum tersedia|सदस्यता उपलब्ध नहीं
Together, every step of the way|Juntos en cada paso|Juntos a cada passo|Ensemble à chaque étape|Gemeinsam auf jedem Schritt|Bersama di setiap langkah|हर कदम पर साथ
Yearly plan|Plan anual|Plano anual|Offre annuelle|Jahrestarif|Paket tahunan|वार्षिक योजना
Your personal album and diary|Tu álbum y diario personal|Seu álbum e diário pessoal|Votre album et journal personnels|Dein persönliches Album und Tagebuch|Album dan jurnal pribadi|आपका निजी एल्बम और डायरी
Your pregnancy, your way|Tu embarazo a tu manera|Sua gravidez do seu jeito|Votre grossesse, à votre façon|Deine Schwangerschaft, dein Weg|Kehamilan dengan cara Anda|आपकी गर्भावस्था, आपका तरीका
Ideas & favorites|Ideas y favoritos|Ideias e favoritos|Idées et favoris|Ideen und Favoriten|Ide dan favorit|सुझाव और पसंदीदा
Log readings|Registrar mediciones|Registrar medições|Noter les mesures|Messwerte erfassen|Catat hasil ukur|माप दर्ज करें
Support contacts|Contactos de apoyo|Contatos de apoio|Contacts de soutien|Unterstützungskontakte|Kontak pendamping|सहायक संपर्क
Visit questions|Preguntas de consulta|Perguntas da consulta|Questions de consultation|Fragen zum Arztbesuch|Pertanyaan kunjungan|मुलाकात के प्रश्न
Notifications|Notificaciones|Notificações|Notifications|Benachrichtigungen|Notifikasi|सूचनाएँ
Reminders|Recordatorios|Lembretes|Rappels|Erinnerungen|Pengingat|रिमाइंडर
Manage your alerts|Gestiona tus alertas|Gerencie seus alertas|Gérez vos alertes|Hinweise verwalten|Kelola notifikasi|अपनी सूचनाएँ प्रबंधित करें
Save settings|Guardar ajustes|Salvar configurações|Enregistrer les réglages|Einstellungen speichern|Simpan pengaturan|सेटिंग्स सहेजें
Receive baby journey updates and daily care tips.|Recibe novedades del bebé y consejos diarios.|Receba novidades do bebê e dicas diárias.|Recevez des nouvelles du bébé et des conseils quotidiens.|Erhalte Baby-Updates und tägliche Pflegetipps.|Terima kabar perjalanan bayi dan tips perawatan harian.|शिशु के सफ़र और देखभाल के दैनिक सुझाव पाएं।
Notification time|Hora de notificación|Horário da notificação|Heure de notification|Benachrichtigungszeit|Waktu notifikasi|सूचना का समय
Remind me about appointments and planned care routines.|Recuérdame las citas y rutinas de cuidado.|Lembre-me das consultas e rotinas de cuidado.|Rappelez-moi les rendez-vous et routines de soins.|Erinnere mich an Termine und geplante Pflegeroutinen.|Ingatkan saya tentang janji dan rutinitas perawatan.|मुलाकातों और तय देखभाल के समय की याद दिलाएँ।
Notification delivery is unavailable on this device.|Las notificaciones no están disponibles en este dispositivo.|As notificações não estão disponíveis neste dispositivo.|Les notifications ne sont pas disponibles sur cet appareil.|Auf diesem Gerät sind keine Benachrichtigungen verfügbar.|Notifikasi tidak tersedia di perangkat ini.|इस डिवाइस पर सूचनाएँ उपलब्ध नहीं हैं।
Notifications are blocked on this device.|Las notificaciones están bloqueadas en este dispositivo.|As notificações estão bloqueadas neste dispositivo.|Les notifications sont bloquées sur cet appareil.|Benachrichtigungen sind auf diesem Gerät blockiert.|Notifikasi diblokir di perangkat ini.|इस डिवाइस पर सूचनाएँ बंद हैं।
Open device settings|Abrir ajustes del dispositivo|Abrir configurações do dispositivo|Ouvrir les réglages de l’appareil|Geräteeinstellungen öffnen|Buka pengaturan perangkat|डिवाइस सेटिंग्स खोलें
Could not open device settings.|No se pudieron abrir los ajustes del dispositivo.|Não foi possível abrir as configurações do dispositivo.|Impossible d’ouvrir les réglages de l’appareil.|Geräteeinstellungen konnten nicht geöffnet werden.|Gagal membuka pengaturan perangkat.|डिवाइस सेटिंग्स नहीं खुल सकीं।
Preferences saved. Check device notification access.|Preferencias guardadas. Revisa el permiso de notificaciones.|Preferências salvas. Verifique a permissão de notificações.|Préférences enregistrées. Vérifiez les autorisations.|Einstellungen gespeichert. Prüfe die Benachrichtigungsberechtigung.|Preferensi tersimpan. Periksa izin notifikasi perangkat.|पसंद सहेजी गई। डिवाइस की सूचना अनुमति जाँचें।
Alerts may be delayed by device settings.|Los avisos pueden retrasarse por los ajustes del dispositivo.|Os alertas podem atrasar devido às configurações do aparelho.|Les alertes peuvent être retardées selon les réglages.|Hinweise können durch Geräteeinstellungen verspätet sein.|Notifikasi dapat tertunda karena pengaturan perangkat.|डिवाइस सेटिंग्स से सूचनाओं में देरी हो सकती है।
One gentle daily prompt for your mom and baby journal.|Un recordatorio suave diario para el diario de mamá y bebé.|Um lembrete diário suave para o diário de mãe e bebé.|Un rappel doux chaque jour pour votre journal maman-bébé.|Eine sanfte tägliche Erinnerung für dein Mama-Baby-Tagebuch.|Satu pengingat lembut setiap hari untuk jurnal ibu dan bayi.|माँ और शिशु की डायरी के लिए रोज़ एक हल्का रिमाइंडर।
One gentle daily prompt for your journal, articles and baby journey.|Un recordatorio suave diario para tu diario, artículos y recorrido.|Um lembrete diário suave para o diário, artigos e jornada.|Un rappel doux chaque jour pour votre journal, vos articles et votre parcours.|Eine sanfte tägliche Erinnerung für Tagebuch, Artikel und Babyreise.|Satu pengingat lembut setiap hari untuk jurnal, artikel, dan perjalanan bayi.|डायरी, लेख और शिशु की यात्रा के लिए रोज़ एक हल्का रिमाइंडर।
Local device time. Skipped if you already opened the app today.|Hora local del dispositivo. Se omite si ya abriste la app hoy.|Hora local do dispositivo. Não envia se já abriu a app hoje.|Heure locale de l’appareil. Ignoré si vous avez déjà ouvert l’app aujourd’hui.|Ortszeit des Geräts. Entfällt, wenn du die App heute schon geöffnet hast.|Waktu lokal perangkat. Dilewati jika kamu sudah membuka aplikasi hari ini.|डिवाइस का स्थानीय समय। आज ऐप खोल चुकी हैं तो रिमाइंडर नहीं आएगा।
Open Mamá for your baby journey and care tips.|Abre Mamá para ver el progreso del bebé y consejos.|Abra Mamá para acompanhar o bebê e ver dicas.|Ouvrez Mamá pour suivre bébé et lire les conseils.|Öffne Mamá für deine Babyreise und Pflegetipps.|Buka Mamá untuk perjalanan bayi dan tips perawatan.|शिशु के सफ़र और देखभाल के सुझावों के लिए Mamá खोलें।
A care routine you planned is due.|Es hora de una rutina de cuidado que programaste.|É hora de uma rotina de cuidado planejada.|C’est l’heure d’une routine de soins prévue.|Eine geplante Pflegeroutine steht an.|Saatnya menjalankan rutinitas perawatan yang direncanakan.|आपकी तय देखभाल की दिनचर्या का समय है।
Reminder planned|Recordatorio previsto|Lembrete planejado|Rappel prévu|Erinnerung geplant|Pengingat direncanakan|रिमाइंडर तय है
Reminders are off|Recordatorios desactivados|Lembretes desativados|Rappels désactivés|Erinnerungen aus|Pengingat dimatikan|रिमाइंडर बंद हैं
Alerts follow your planned time when Reminders are enabled in Notification settings.|Recibirás avisos a la hora prevista si activas Recordatorios en los ajustes.|Os avisos seguem a hora planejada quando os lembretes estão ativados.|Les alertes suivent l’heure prévue si les rappels sont activés.|Hinweise folgen der geplanten Zeit, wenn Erinnerungen aktiviert sind.|Notifikasi mengikuti waktu terencana jika Pengingat diaktifkan.|सेटिंग्स में रिमाइंडर चालू होने पर तय समय पर सूचना मिलेगी।
A new chapter for mom and baby|Una nueva etapa para mamá y bebé|Uma nova etapa para mãe e bebê|Un nouveau chapitre pour maman et bébé|Ein neues Kapitel für Mama und Baby|Babak baru untuk ibu dan bayi|माँ और बच्चे का नया अध्याय
Add feeding|Añadir toma|Adicionar mamada|Ajouter une tétée|Mahlzeit hinzufügen|Tambah sesi menyusu|दूध पिलाने की प्रविष्टि जोड़ें
All dates|Todas las fechas|Todas as datas|Toutes les dates|Alle Daten|Semua tanggal|सभी तिथियाँ
Baby has arrived|El bebé ya nació|O bebê nasceu|Bébé est né|Das Baby ist da|Bayi sudah lahir|बच्चे का जन्म हो गया
Baby name (optional)|Nombre del bebé (opcional)|Nome do bebê (opcional)|Prénom du bébé (facultatif)|Babyname (optional)|Nama bayi (opsional)|बच्चे का नाम (वैकल्पिक)
Baby profile|Perfil del bebé|Perfil do bebê|Profil du bébé|Babyprofil|Profil bayi|बच्चे की प्रोफ़ाइल
Baby today|Bebé hoy|Bebê hoje|Bébé aujourd’hui|Baby heute|Bayi hari ini|आज शिशु
Baby trackers|Registros del bebé|Registros do bebê|Suivi du bébé|Baby-Tracker|Catatan bayi|शिशु की ट्रैकिंग
Baby weight|Peso del bebé|Peso do bebê|Poids du bébé|Babygewicht|Berat bayi|शिशु का वजन
Baby’s birth date|Fecha de nacimiento del bebé|Data de nascimento do bebê|Date de naissance du bébé|Geburtsdatum des Babys|Tanggal lahir bayi|शिशु की जन्म तिथि
Birth date|Fecha de nacimiento|Data de nascimento|Date de naissance|Geburtsdatum|Tanggal lahir|जन्म तिथि
Birthday|Día del nacimiento|Dia do nascimento|Jour de naissance|Geburtstag|Hari kelahiran|जन्म का दिन
Born|Nacimiento|Nascimento|Naissance|Geboren|Lahir|जन्म
Both|Ambos|Ambos|Les deux|Beides|Keduanya|दोनों
Bottle|Biberón|Mamadeira|Biberon|Flasche|Botol|बोतल
Breast|Pecho|Peito|Sein|Brust|ASI langsung|स्तनपान
Care for mom|Cuidado de mamá|Cuidados da mãe|Soins de maman|Für Mama|Perawatan ibu|माँ की देखभाल
Care routines|Rutinas de cuidado|Rotinas de cuidado|Routines de soins|Pflegeroutinen|Rutinitas perawatan|देखभाल की दिनचर्या
Check the amount and entry time.|Comprueba la cantidad y la hora.|Verifique o valor e o horário.|Vérifiez la quantité et l’heure.|Prüfe Menge und Uhrzeit.|Periksa jumlah dan waktu.|मात्रा और समय जाँचें।
Check the birth date and existing care logs.|Comprueba la fecha de nacimiento y los registros.|Confira a data de nascimento e os registros.|Vérifiez la naissance et les entrées existantes.|Prüfe Geburtsdatum und vorhandene Einträge.|Periksa tanggal lahir dan catatan.|जन्म तिथि और रिकॉर्ड जाँचें।
Choose type|Elige el tipo|Escolha o tipo|Choisir le type|Art auswählen|Pilih jenis|प्रकार चुनें
Companion app · Coming soon|App complementaria · Próximamente|App complementar · Em breve|Application complémentaire · Bientôt|Partner-App · Demnächst|Aplikasi pendamping · Segera hadir|सहायक ऐप · जल्द आ रहा है
Confirm birth|Confirmar nacimiento|Confirmar nascimento|Confirmer la naissance|Geburt bestätigen|Konfirmasi kelahiran|जन्म की पुष्टि
Confirm only after birth. Your pregnancy journal and photos stay with you.|Confirma solo después del nacimiento. Se conservan tu diario y fotos.|Confirme apenas após o nascimento. Seu diário e fotos serão mantidos.|Confirmez seulement après la naissance. Votre journal et vos photos sont conservés.|Bestätige erst nach der Geburt. Tagebuch und Fotos bleiben erhalten.|Konfirmasi hanya setelah lahir. Jurnal dan foto tetap tersimpan.|जन्म के बाद ही पुष्टि करें। आपकी गर्भावस्था डायरी और फ़ोटो सुरक्षित रहेंगी।
Could not open the app store.|No se pudo abrir la tienda.|Não foi possível abrir a loja.|Impossible d’ouvrir la boutique.|App-Store konnte nicht geöffnet werden.|Toko aplikasi tidak dapat dibuka.|ऐप स्टोर नहीं खुल सका।
Daily prompt to open your mom and baby journal.|Recordatorio diario para abrir tu diario.|Lembrete diário para abrir seu diário.|Rappel quotidien pour ouvrir le journal.|Tägliche Erinnerung an dein Tagebuch.|Pengingat harian untuk membuka jurnal.|माँ और बच्चे की डायरी खोलने का दैनिक संकेत।
Delete entry?|¿Eliminar registro?|Excluir registro?|Supprimer l’entrée ?|Eintrag löschen?|Hapus catatan?|प्रविष्टि हटाएँ?
Diaper change|Cambio de pañal|Troca de fralda|Change de couche|Windelwechsel|Ganti popok|डायपर बदलना
Diapers|Pañales|Fraldas|Couches|Windeln|Popok|डायपर
Dirty|Sucio|Suja|Sale|Schmutzig|Kotor|गंदा
Do not use cycle predictions as postpartum contraception. No data is shared automatically.|No uses predicciones del ciclo como anticoncepción posparto. No se comparten datos automáticamente.|Não use previsões do ciclo como contracepção pós-parto. Dados não são compartilhados automaticamente.|N’utilisez pas les prévisions du cycle comme contraception après l’accouchement. Aucun partage automatique.|Nutze Zyklusprognosen nicht zur Verhütung nach der Geburt. Keine automatische Datenweitergabe.|Jangan gunakan prediksi siklus sebagai kontrasepsi pascapersalinan. Data tidak dibagikan otomatis.|प्रसव के बाद गर्भनिरोध के लिए चक्र के अनुमान का उपयोग न करें। डेटा स्वतः साझा नहीं होता।
Duration (minutes)|Duración (minutos)|Duração (minutos)|Durée (minutes)|Dauer (Minuten)|Durasi (menit)|अवधि (मिनट)
Edit baby profile|Editar perfil del bebé|Editar perfil do bebê|Modifier le profil du bébé|Babyprofil bearbeiten|Edit profil bayi|शिशु की प्रोफ़ाइल बदलें
Enter a valid number.|Introduce un número válido.|Insira um número válido.|Entrez un nombre valide.|Gib eine gültige Zahl ein.|Masukkan angka yang valid.|मान्य संख्या दर्ज करें।
Explore app|Explorar app|Explorar app|Découvrir l’application|App entdecken|Jelajahi aplikasi|ऐप देखें
Feeding|Toma|Mamada|Tétée|Fütterung|Menyusu|दूध पिलाना
Feeds|Tomas|Mamadas|Tétées|Mahlzeiten|Sesi menyusu|दूध पिलाने की संख्या
Happy|Feliz|Feliz|Heureuse|Glücklich|Senang|खुश
Has baby arrived?|¿Ya nació el bebé?|O bebê já nasceu?|Bébé est-il né ?|Ist dein Baby da?|Bayi sudah lahir?|क्या बच्चे का जन्म हो गया?
Hide this milestone|Ocultar este hito|Ocultar este marco|Masquer cette étape|Meilenstein ausblenden|Sembunyikan momen ini|इस पड़ाव को छिपाएँ
I’m still waiting|Todavía estoy esperando|Ainda estou esperando|J’attends encore|Ich warte noch|Saya masih menunggu|मैं अभी इंतज़ार कर रही हूँ
Keep|Conservar|Manter|Conserver|Behalten|Simpan|रखें
Kicks & contractions|Patadas y contracciones|Chutes e contrações|Mouvements et contractions|Tritte & Wehen|Tendangan dan kontraksi|हलचल और संकुचन
Little one|Mi bebé|Meu bebê|Mon bébé|Mein Baby|Si kecil|नन्हा शिशु
Manage visits|Gestionar citas|Gerenciar consultas|Gérer les rendez-vous|Termine verwalten|Kelola kunjungan|मुलाकातें प्रबंधित करें
Measurement|Medición|Medição|Mesure|Messwert|Pengukuran|माप
Memory album|Álbum de recuerdos|Álbum de memórias|Album de souvenirs|Erinnerungsalbum|Album kenangan|यादों का एल्बम
Milk volume (mL, optional)|Volumen de leche (mL, opcional)|Volume de leite (mL, opcional)|Volume de lait (mL, facultatif)|Milchmenge (mL, optional)|Volume susu (mL, opsional)|दूध की मात्रा (mL, वैकल्पिक)
Mom & baby|Mamá y bebé|Mãe e bebê|Maman et bébé|Mama & Baby|Ibu & bayi|माँ और शिशु
Mom & baby appointments|Citas de mamá y bebé|Consultas da mãe e bebê|Rendez-vous maman et bébé|Termine für Mama & Baby|Janji ibu dan bayi|माँ और शिशु की मुलाकातें
Mom & baby calendar|Calendario de mamá y bebé|Calendário da mãe e bebê|Calendrier maman et bébé|Mama & Baby Kalender|Kalender ibu dan bayi|माँ और शिशु का कैलेंडर
Mom & baby journal|Diario de mamá y bebé|Diário da mãe e bebê|Journal maman et bébé|Mama & Baby Tagebuch|Jurnal ibu dan bayi|माँ और शिशु की डायरी
Mom and baby logs will be kept. Use this only to correct an accidental birth confirmation.|Se guardan los registros. Usa esta opción solo para corregir una confirmación por error.|Os registros serão mantidos. Use apenas para corrigir uma confirmação acidental.|Les entrées sont conservées. Utilisez ceci uniquement pour corriger une confirmation par erreur.|Einträge bleiben erhalten. Nur bei versehentlicher Geburtsbestätigung verwenden.|Catatan tetap tersimpan. Gunakan hanya untuk memperbaiki konfirmasi kelahiran yang keliru.|रिकॉर्ड सुरक्षित रहेंगे। केवल गलत जन्म पुष्टि सुधारने के लिए उपयोग करें।
Mom and baby photos|Fotos de mamá y bebé|Fotos da mãe e bebê|Photos maman et bébé|Fotos von Mama & Baby|Foto ibu dan bayi|माँ और शिशु की तस्वीरें
Mom trackers|Registros de mamá|Registros da mãe|Suivi de maman|Mama-Tracker|Catatan ibu|माँ की ट्रैकिंग
Mom’s mood|Ánimo de mamá|Humor da mãe|Humeur de maman|Mamas Stimmung|Suasana hati ibu|माँ का मूड
Mom’s weight|Peso de mamá|Peso da mãe|Poids de maman|Mamas Gewicht|Berat ibu|माँ का वजन
No entries yet today.|Aún no hay registros de hoy.|Nenhum registro hoje.|Aucune entrée aujourd’hui.|Heute noch keine Einträge.|Belum ada catatan hari ini.|आज अभी कोई प्रविष्टि नहीं है।
No entries yet.|Aún no hay registros.|Ainda sem registros.|Aucune entrée pour le moment.|Noch keine Einträge.|Belum ada catatan.|अभी कोई प्रविष्टि नहीं है।
One day at a time, make space for yourself.|Un día a la vez, reserva tiempo para ti.|Um dia de cada vez, cuide de si.|Un jour à la fois, prenez soin de vous.|Ein Tag nach dem anderen – nimm dir Zeit für dich.|Pelan-pelan, luangkan waktu untuk diri sendiri.|हर दिन थोड़ा समय अपने लिए निकालें।
Open Mamá for your mom and baby journal.|Abre Mamá para ver tu diario de mamá y bebé.|Abra Mamá para ver seu diário.|Ouvrez Mamá pour votre journal maman et bébé.|Öffne Mamá für dein Mama & Baby Tagebuch.|Buka Mamá untuk jurnal ibu dan bayi.|माँ और शिशु की डायरी के लिए Mamá खोलें।
Postpartum journey|Etapa posparto|Jornada pós-parto|Parcours post-partum|Zeit nach der Geburt|Perjalanan pascapersalinan|प्रसवोत्तर यात्रा
Postpartum learning|Información posparto|Aprendizado pós-parto|Conseils post-partum|Wissen nach der Geburt|Pengetahuan pascapersalinan|प्रसवोत्तर जानकारी
Postpartum tools|Herramientas posparto|Ferramentas pós-parto|Outils post-partum|Tools nach der Geburt|Alat pascapersalinan|प्रसवोत्तर उपकरण
Pregnancy archive|Archivo del embarazo|Arquivo da gravidez|Archives de grossesse|Schwangerschaftsarchiv|Arsip kehamilan|गर्भावस्था संग्रह
Quick log|Registro rápido|Registro rápido|Ajout rapide|Schnelleintrag|Catat cepat|त्वरित प्रविष्टि
Read article|Leer artículo|Ler artigo|Lire l’article|Artikel lesen|Baca artikel|लेख पढ़ें
Record feelings|Registrar emociones|Registrar sentimentos|Noter ses émotions|Gefühle erfassen|Catat perasaan|भावनाएँ दर्ज करें
Record how you feel|Registra cómo te sientes|Registre como se sente|Notez vos ressentis|Notiere dein Befinden|Catat perasaan Anda|अपनी भावनाएँ दर्ज करें
Record mom and baby care|Registra el cuidado de mamá y bebé|Registre os cuidados da mãe e bebê|Noter les soins maman et bébé|Mama- und Babypflege erfassen|Catat perawatan ibu dan bayi|माँ और शिशु की देखभाल दर्ज करें
Recorded history|Historial registrado|Histórico registrado|Historique enregistré|Gespeicherter Verlauf|Riwayat tercatat|दर्ज इतिहास
Return|Volver|Voltar|Retour|Zurück|Kembali|वापस
Return to pregnancy|Volver al embarazo|Voltar à gravidez|Revenir à la grossesse|Zur Schwangerschaft zurück|Kembali ke kehamilan|गर्भावस्था मोड पर लौटें
Return to pregnancy mode?|¿Volver al modo embarazo?|Voltar ao modo gravidez?|Revenir au mode grossesse ?|Zum Schwangerschaftsmodus zurück?|Kembali ke mode kehamilan?|गर्भावस्था मोड पर लौटें?
Save every little moment|Guarda cada momento|Guarde cada momento|Gardez chaque instant|Bewahre jeden Moment|Simpan setiap momen|हर पल सहेजें
Saved photos|Fotos guardadas|Fotos salvas|Photos enregistrées|Gespeicherte Fotos|Foto tersimpan|सहेजी गई तस्वीरें
Shows only your recorded data; not a health assessment or medical advice.|Solo muestra datos registrados; no es una evaluación ni consejo médico.|Mostra apenas dados registrados; não é avaliação ou conselho médico.|Affiche uniquement vos données, sans évaluation ni conseil médical.|Zeigt nur deine Einträge, keine medizinische Beurteilung oder Beratung.|Hanya menampilkan catatan, bukan penilaian kesehatan atau nasihat medis.|केवल दर्ज डेटा दिखाता है, स्वास्थ्य आकलन या चिकित्सा सलाह नहीं।
Slept|Durmió|Dormiu|A dormi|Geschlafen|Tidur|सोया
Start postpartum|Iniciar posparto|Iniciar pós-parto|Commencer le post-partum|Nach der Geburt starten|Mulai pascapersalinan|प्रसवोत्तर शुरू करें
Switch to mom and baby tracking after birth.|Cambia al seguimiento de mamá y bebé después del nacimiento.|Passe ao acompanhamento da mãe e bebê após o nascimento.|Passez au suivi maman et bébé après la naissance.|Wechsle nach der Geburt zur Mama- und Babybetreuung.|Beralih ke pelacakan ibu dan bayi setelah lahir.|जन्म के बाद माँ और शिशु की ट्रैकिंग पर जाएँ।
The due date is an estimate. Baby may arrive earlier or later. Mamá is here with you.|La fecha prevista es una estimación. El bebé puede llegar antes o después. Mamá te acompaña.|A data prevista é uma estimativa. O bebê pode chegar antes ou depois. Mamá está com você.|Le terme est une estimation. Bébé peut arriver plus tôt ou plus tard. Mamá vous accompagne.|Der Termin ist eine Schätzung. Das Baby kann früher oder später kommen. Mamá begleitet dich.|Tanggal perkiraan hanya estimasi. Bayi dapat lahir lebih awal atau lambat. Mamá menemani Anda.|प्रसव की अनुमानित तिथि केवल एक अनुमान है। बच्चा पहले या बाद में आ सकता है। Mamá आपके साथ है।
This entry will be deleted.|Se eliminará este registro.|Este registro será excluído.|Cette entrée sera supprimée.|Dieser Eintrag wird gelöscht.|Catatan ini akan dihapus.|यह प्रविष्टि हटाई जाएगी।
Today’s journal|Diario de hoy|Diário de hoje|Journal du jour|Heutiges Tagebuch|Jurnal hari ini|आज की डायरी
Track your cycle again|Vuelve a seguir tu ciclo|Volte a acompanhar seu ciclo|Suivez à nouveau votre cycle|Beobachte wieder deinen Zyklus|Lacak siklus kembali|अपने चक्र को फिर से ट्रैक करें
Tracking mode|Modo de seguimiento|Modo de acompanhamento|Mode de suivi|Tracking-Modus|Mode pelacakan|ट्रैकिंग मोड
View saved history|Ver historial guardado|Ver histórico salvo|Voir l’historique enregistré|Gespeicherten Verlauf ansehen|Lihat riwayat tersimpan|सहेजा इतिहास देखें
View, edit and delete entries|Ver, editar y eliminar registros|Ver, editar e excluir registros|Voir, modifier et supprimer les entrées|Einträge ansehen, ändern und löschen|Lihat, edit dan hapus catatan|प्रविष्टियाँ देखें, बदलें और हटाएँ
Wet|Mojado|Molhada|Mouillée|Nass|Basah|गीला
When you’re ready, explore our companion period tracker.|Cuando estés lista, explora nuestra app complementaria del ciclo.|Quando estiver pronta, explore nosso app de ciclo.|Lorsque vous serez prête, découvrez notre application de suivi des règles.|Wenn du bereit bist, entdecke unsere Zyklus-App.|Saat siap, jelajahi aplikasi pendamping siklus kami.|जब आप तैयार हों, हमारा साथी मासिक चक्र ऐप देखें।
Worried|Preocupada|Preocupada|Inquiète|Besorgt|Khawatir|चिंतित
You have come such a long way.|Has recorrido un gran camino.|Você percorreu um longo caminho.|Vous avez parcouru un long chemin.|Du bist so weit gekommen.|Anda telah menempuh perjalanan panjang.|आपने एक लंबा सफ़र तय किया है।
Your due date is here!|¡Llegó tu fecha prevista!|Chegou a data prevista!|Votre terme est arrivé !|Dein errechneter Termin ist da!|Hari perkiraan lahir tiba!|प्रसव की अनुमानित तिथि आ गई!
Your planned routines|Tus rutinas planificadas|Suas rotinas planejadas|Vos routines prévues|Deine geplanten Routinen|Rutinitas terencana Anda|आपकी तय दिनचर्या
Your postpartum journey|Tu etapa posparto|Sua jornada pós-parto|Votre parcours post-partum|Deine Zeit nach der Geburt|Perjalanan pascapersalinan Anda|आपकी प्रसवोत्तर यात्रा
Your pregnancy journey|Tu viaje de embarazo|Sua jornada da gravidez|Votre parcours de grossesse|Deine Schwangerschaftsreise|Perjalanan kehamilan Anda|आपकी गर्भावस्था यात्रा
birth date|fecha de nacimiento|data de nascimento|date de naissance|Geburtsdatum|tanggal lahir|जन्म तिथि
contractions|contracciones|contrações|contractions|Wehen|kontraksi|संकुचन
days|días|dias|jours|Tage|hari|दिन
days old|días de vida|dias de vida|jours de vie|Tage alt|hari usia|दिन की उम्र
due date|fecha prevista|data prevista|terme|errechneter Termin|perkiraan lahir|अनुमानित प्रसव तिथि
kick sessions|sesiones de patadas|sessões de chutes|séances de mouvements|Trittsitzungen|sesi tendangan|हलचल सत्र
kicks|patadas|chutes|mouvements|Tritte|tendangan|हलचल
weeks|semanas|semanas|semaines|Wochen|minggu|सप्ताह
How are you today?|¿Cómo estás hoy?|Como está hoje?|Comment allez-vous aujourd’hui ?|Wie geht es dir heute?|Bagaimana kabarmu hari ini?|आज आप कैसी हैं?
Save a little note, if you like.|Guarda una pequeña nota, si quieres.|Guarde uma pequena nota, se quiser.|Notez un petit souvenir si vous le souhaitez.|Speichere eine kleine Notiz, wenn du magst.|Simpan catatan kecil jika kamu mau.|चाहें तो एक छोटा नोट सहेजें।
A read for today|Una lectura para hoy|Uma leitura para hoje|Une lecture pour aujourd’hui|Eine Lektüre für heute|Bacaan hari ini|आज के लिए एक लेख
Explore articles|Explora artículos|Explore artigos|Découvrez les articles|Artikel entdecken|Jelajahi artikel|लेख देखें
Baby’s journey|El viaje del bebé|A jornada do bebé|Le parcours de bébé|Babys Reise|Perjalanan bayi|शिशु का सफ़र
Explore your current pregnancy week.|Explora tu semana actual de embarazo.|Explore a sua semana atual de gravidez.|Explorez votre semaine de grossesse.|Entdecke deine aktuelle Schwangerschaftswoche.|Jelajahi minggu kehamilanmu saat ini.|गर्भावस्था के इस सप्ताह के बारे में जानें।
Save a little moment|Guarda un pequeño momento|Guarde um pequeno momento|Gardez un petit moment|Halte einen kleinen Moment fest|Simpan momen kecil|एक छोटा पल सहेजें
Add a photo or revisit your memories.|Añade una foto o revive tus recuerdos.|Adicione uma foto ou reveja as suas memórias.|Ajoutez une photo ou retrouvez vos souvenirs.|Füge ein Foto hinzu oder schau dir Erinnerungen an.|Tambahkan foto atau lihat kenanganmu.|एक तस्वीर जोड़ें या यादें देखें।
Questions for your doctor|Preguntas para tu médico|Perguntas para o seu médico|Questions à votre médecin|Fragen an deinen Arzt|Pertanyaan untuk dokter|डॉक्टर के लिए सवाल
Save a question for your next visit.|Guarda una pregunta para tu próxima cita.|Guarde uma pergunta para a próxima consulta.|Notez une question pour votre prochaine visite.|Notiere eine Frage für deinen nächsten Termin.|Simpan pertanyaan untuk kunjungan berikutnya.|अगली मुलाकात के लिए सवाल सहेजें।
Review your preparation list.|Revisa tu lista de preparativos.|Reveja a sua lista de preparativos.|Consultez votre liste de préparatifs.|Schau dir deine Vorbereitungsliste an.|Lihat daftar persiapanmu.|अपनी तैयारी की सूची देखें।
Review your saved appointments.|Revisa tus citas guardadas.|Reveja as suas consultas guardadas.|Consultez vos rendez-vous enregistrés.|Schau dir deine gespeicherten Termine an.|Lihat jadwal yang tersimpan.|सहेजी गई मुलाकातें देखें।
Review your personal routines.|Revisa tus rutinas personales.|Reveja as suas rotinas pessoais.|Retrouvez vos routines personnelles.|Schau dir deine persönlichen Routinen an.|Lihat rutinitas pribadimu.|अपनी दिनचर्या देखें।
Your journal|Tu diario|O seu diário|Votre journal|Dein Tagebuch|Jurnalmu|आपकी डायरी
Revisit your saved notes.|Revisa tus notas guardadas.|Reveja as suas notas guardadas.|Relisez vos notes enregistrées.|Lies deine gespeicherten Notizen.|Lihat kembali catatanmu.|अपने सहेजे नोट देखें।
A little moment today|Un pequeño momento hoy|Um pequeno momento hoje|Un petit moment aujourd’hui|Ein kleiner Moment heute|Momen kecil hari ini|आज का एक छोटा पल
Last 7 days|Últimos 7 días|Últimos 7 dias|7 derniers jours|Letzte 7 Tage|7 hari terakhir|पिछले 7 दिन
Has entries|Con registros|Com registos|Avec des notes|Mit Einträgen|Ada catatan|प्रविष्टियाँ हैं
No entries|Sin registros|Sem registos|Sans notes|Keine Einträge|Tidak ada catatan|कोई प्रविष्टि नहीं
Days with saved entries.|Días con registros guardados.|Dias com registos guardados.|Jours avec des notes enregistrées.|Tage mit gespeicherten Einträgen.|Hari dengan catatan tersimpan.|सहेजी गई प्रविष्टियों वाले दिन।
Would you like a daily reminder?|¿Quieres un recordatorio diario?|Quer um lembrete diário?|Souhaitez-vous un rappel quotidien ?|Möchtest du eine tägliche Erinnerung?|Mau pengingat harian?|क्या आप रोज़ का रिमाइंडर चाहेंगी?
No, thanks|No, gracias|Não, obrigada|Non, merci|Nein, danke|Tidak, terima kasih|नहीं, धन्यवाद
Choose a time that suits you. Only nudges on days you haven’t opened the app.|Elige una hora que te convenga. Solo avisamos si no has abierto la app ese día.|Escolha uma hora adequada. Só lembramos se ainda não abriu a app nesse dia.|Choisissez une heure qui vous convient. Rappel seulement les jours où vous n’avez pas ouvert l’app.|Wähle eine passende Uhrzeit. Nur an Tagen, an denen du die App noch nicht geöffnet hast.|Pilih waktu yang cocok. Pengingat hanya jika belum membuka aplikasi hari itu.|अपना सुविधाजनक समय चुनें। केवल उन दिनों याद दिलाया जाएगा जब ऐप नहीं खोला है।
Choose reminder time|Elegir hora del recordatorio|Escolher hora do lembrete|Choisir l’heure du rappel|Erinnerungszeit wählen|Pilih waktu pengingat|रिमाइंडर का समय चुनें
Mamá Journey · Version 2.7.1|Mamá Journey · Versión 2.7.1|Mamá Journey · Versão 2.7.1|Mamá Journey · Version 2.7.1|Mamá Journey · Version 2.7.1|Mamá Journey · Versi 2.7.1|Mamá Journey · संस्करण 2.7.1
Tap to save your mood|Toca para guardar tu ánimo|Toque para guardar o seu humor|Touchez pour noter votre humeur|Tippe, um deine Stimmung zu speichern|Ketuk untuk menyimpan suasana hati|अपनी भावनाएँ सहेजने के लिए टैप करें
Mood saved|Ánimo guardado|Humor guardado|Humeur enregistrée|Stimmung gespeichert|Suasana hati tersimpan|भावनाएँ सहेजी गईं
Unlock Mamá Journey|Desbloquear Mamá Journey|Desbloquear Mamá Journey|Déverrouiller Mamá Journey|Mamá Journey entsperren|Buka kunci Mamá Journey|Mamá Journey अनलॉक करें
Use your fingerprint or face|Usa tu huella o tu rostro|Use sua impressão digital ou rosto|Utilisez votre empreinte ou votre visage|Nutze Fingerabdruck oder Gesicht|Gunakan sidik jari atau wajah Anda|अपना फ़िंगरप्रिंट या चेहरा इस्तेमाल करें
Use PIN|Usar PIN|Usar PIN|Utiliser le code PIN|PIN verwenden|Gunakan PIN|PIN इस्तेमाल करें
Wrong PIN.|PIN incorrecto.|PIN incorreto.|Code PIN incorrect.|Falsche PIN.|PIN salah.|गलत PIN।
Enter your PIN to unlock|Introduce tu PIN para desbloquear|Digite seu PIN para desbloquear|Saisissez votre code PIN pour déverrouiller|Gib deine PIN zum Entsperren ein|Masukkan PIN untuk membuka kunci|अनलॉक करने के लिए अपना PIN डालें
Unlock with biometrics|Desbloquear con biometría|Desbloquear com biometria|Déverrouiller par biométrie|Mit Biometrie entsperren|Buka dengan biometrik|बायोमेट्रिक से अनलॉक करें
Forgot PIN?|¿Olvidaste tu PIN?|Esqueceu o PIN?|Code PIN oublié ?|PIN vergessen?|Lupa PIN?|PIN भूल गईं?
Your data is only stored on this device and there is no account, so the PIN cannot be recovered. You can erase all data to use the app again, then restore from a backup file if you have one.|Tus datos solo se guardan en este dispositivo y no hay cuenta, así que el PIN no se puede recuperar. Puedes borrar todos los datos para volver a usar la app y luego restaurar desde un archivo de copia si tienes uno.|Seus dados ficam apenas neste dispositivo e não há conta, então o PIN não pode ser recuperado. Você pode apagar todos os dados para usar o app novamente e depois restaurar a partir de um arquivo de backup, se tiver.|Vos données sont uniquement stockées sur cet appareil et il n’y a pas de compte : le code PIN ne peut pas être récupéré. Vous pouvez effacer toutes les données pour réutiliser l’app, puis restaurer depuis un fichier de sauvegarde si vous en avez un.|Deine Daten sind nur auf diesem Gerät gespeichert und es gibt kein Konto, daher kann die PIN nicht wiederhergestellt werden. Du kannst alle Daten löschen, um die App wieder zu nutzen, und dann aus einer Sicherungsdatei wiederherstellen, falls vorhanden.|Data Anda hanya tersimpan di perangkat ini dan tidak ada akun, jadi PIN tidak dapat dipulihkan. Anda dapat menghapus semua data untuk menggunakan aplikasi lagi, lalu memulihkan dari file cadangan jika ada.|आपका डेटा केवल इसी डिवाइस पर है और कोई खाता नहीं है, इसलिए PIN वापस नहीं पाया जा सकता। ऐप दोबारा इस्तेमाल करने के लिए आप सारा डेटा मिटा सकती हैं, फिर बैकअप फ़ाइल हो तो उससे रीस्टोर कर सकती हैं।
Back to PIN entry|Volver al PIN|Voltar ao PIN|Retour au code PIN|Zurück zur PIN-Eingabe|Kembali ke PIN|PIN डालने पर वापस जाएँ
Too many attempts. Please try again later.|Demasiados intentos. Inténtalo más tarde.|Muitas tentativas. Tente novamente mais tarde.|Trop de tentatives. Réessayez plus tard.|Zu viele Versuche. Bitte versuche es später erneut.|Terlalu banyak percobaan. Coba lagi nanti.|बहुत ज़्यादा प्रयास। कृपया बाद में फिर कोशिश करें।
PINs do not match. Please try again.|Los PIN no coinciden. Inténtalo de nuevo.|Os PINs não coincidem. Tente novamente.|Les codes PIN ne correspondent pas. Réessayez.|Die PINs stimmen nicht überein. Bitte erneut versuchen.|PIN tidak cocok. Coba lagi.|PIN मेल नहीं खाते। कृपया फिर कोशिश करें।
Enter your current PIN|Introduce tu PIN actual|Digite seu PIN atual|Saisissez votre code PIN actuel|Gib deine aktuelle PIN ein|Masukkan PIN Anda saat ini|अपना मौजूदा PIN डालें
Create a 4-digit PIN|Crea un PIN de 4 dígitos|Crie um PIN de 4 dígitos|Créez un code PIN à 4 chiffres|Erstelle eine 4-stellige PIN|Buat PIN 4 digit|4 अंकों का PIN बनाएँ
Confirm your PIN|Confirma tu PIN|Confirme seu PIN|Confirmez votre code PIN|PIN bestätigen|Konfirmasi PIN Anda|अपने PIN की पुष्टि करें
PIN|PIN|PIN|Code PIN|PIN|PIN|PIN
Avoid birthdays or easy sequences.|Evita fechas de cumpleaños o secuencias fáciles.|Evite datas de aniversário ou sequências fáceis.|Évitez les dates d’anniversaire ou les suites simples.|Vermeide Geburtstage oder einfache Folgen.|Hindari tanggal lahir atau urutan yang mudah ditebak.|जन्मतिथि या आसान क्रम से बचें।
Immediately|Inmediatamente|Imediatamente|Immédiatement|Sofort|Segera|तुरंत
After 1 minute|Tras 1 minuto|Após 1 minuto|Après 1 minute|Nach 1 Minute|Setelah 1 menit|1 मिनट बाद
After 5 minutes|Tras 5 minutos|Após 5 minutos|Après 5 minutes|Nach 5 Minuten|Setelah 5 menit|5 मिनट बाद
App lock is on.|Bloqueo de la app activado.|Bloqueio do app ativado.|Verrouillage de l’app activé.|App-Sperre ist aktiviert.|Kunci aplikasi aktif.|ऐप लॉक चालू है।
App lock is off.|Bloqueo de la app desactivado.|Bloqueio do app desativado.|Verrouillage de l’app désactivé.|App-Sperre ist deaktiviert.|Kunci aplikasi nonaktif.|ऐप लॉक बंद है।
PIN changed.|PIN cambiado.|PIN alterado.|Code PIN modifié.|PIN geändert.|PIN diubah.|PIN बदल दिया गया।
Turn on biometric unlock|Activar desbloqueo biométrico|Ativar desbloqueio biométrico|Activer le déverrouillage biométrique|Biometrisches Entsperren aktivieren|Aktifkan buka kunci biometrik|बायोमेट्रिक अनलॉक चालू करें
Confirm your fingerprint or face|Confirma tu huella o tu rostro|Confirme sua impressão digital ou rosto|Confirmez votre empreinte ou votre visage|Bestätige Fingerabdruck oder Gesicht|Konfirmasi sidik jari atau wajah Anda|अपने फ़िंगरप्रिंट या चेहरे की पुष्टि करें
Auto-lock|Bloqueo automático|Bloqueio automático|Verrouillage automatique|Automatische Sperre|Kunci otomatis|ऑटो-लॉक
Lock again after you leave the app|Volver a bloquear al salir de la app|Bloquear de novo ao sair do app|Reverrouiller après avoir quitté l’app|Nach dem Verlassen der App wieder sperren|Kunci lagi setelah keluar dari aplikasi|ऐप छोड़ने के बाद फिर से लॉक करें
App lock|Bloqueo de la app|Bloqueio do app|Verrouillage de l’app|App-Sperre|Kunci aplikasi|ऐप लॉक
Lock with a PIN|Bloquear con PIN|Bloquear com PIN|Verrouiller avec un code PIN|Mit PIN sperren|Kunci dengan PIN|PIN से लॉक करें
Ask for a PIN whenever the app opens|Pedir PIN cada vez que se abra la app|Pedir PIN sempre que o app abrir|Demander un code PIN à chaque ouverture|Bei jedem Öffnen nach der PIN fragen|Minta PIN setiap aplikasi dibuka|ऐप खुलने पर हर बार PIN माँगें
Change PIN|Cambiar PIN|Alterar PIN|Changer le code PIN|PIN ändern|Ubah PIN|PIN बदलें
Use the biometrics set up on this device|Usa la biometría configurada en este dispositivo|Use a biometria configurada neste dispositivo|Utilisez la biométrie configurée sur cet appareil|Nutze die auf diesem Gerät eingerichtete Biometrie|Gunakan biometrik yang diatur di perangkat ini|इस डिवाइस पर सेट बायोमेट्रिक इस्तेमाल करें
No fingerprint or face is set up on this device|No hay huella ni rostro configurado en este dispositivo|Nenhuma impressão digital ou rosto configurado neste dispositivo|Aucune empreinte ni visage configuré sur cet appareil|Auf diesem Gerät ist kein Fingerabdruck oder Gesicht eingerichtet|Belum ada sidik jari atau wajah di perangkat ini|इस डिवाइस पर कोई फ़िंगरप्रिंट या चेहरा सेट नहीं है
If you forget your PIN, the only way back into the app is to erase all data. Back up your data regularly.|Si olvidas tu PIN, la única forma de volver a la app es borrar todos los datos. Haz copias de seguridad con regularidad.|Se você esquecer o PIN, a única forma de voltar ao app é apagar todos os dados. Faça backups regularmente.|Si vous oubliez votre code PIN, la seule façon de revenir dans l’app est d’effacer toutes les données. Sauvegardez régulièrement.|Wenn du deine PIN vergisst, kommst du nur durch Löschen aller Daten wieder in die App. Sichere deine Daten regelmäßig.|Jika lupa PIN, satu-satunya cara masuk lagi adalah menghapus semua data. Cadangkan data Anda secara rutin.|PIN भूलने पर ऐप में वापस आने का एकमात्र तरीका सारा डेटा मिटाना है। नियमित रूप से बैकअप लें।
Backup is not available on this device.|La copia de seguridad no está disponible en este dispositivo.|O backup não está disponível neste dispositivo.|La sauvegarde n’est pas disponible sur cet appareil.|Sicherung ist auf diesem Gerät nicht verfügbar.|Pencadangan tidak tersedia di perangkat ini.|इस डिवाइस पर बैकअप उपलब्ध नहीं है।
This file is not a valid Mamá Journey backup.|Este archivo no es una copia válida de Mamá Journey.|Este arquivo não é um backup válido do Mamá Journey.|Ce fichier n’est pas une sauvegarde Mamá Journey valide.|Diese Datei ist keine gültige Mamá-Journey-Sicherung.|File ini bukan cadangan Mamá Journey yang valid.|यह फ़ाइल मान्य Mamá Journey बैकअप नहीं है।
This backup was made by a newer version. Please update the app.|Esta copia se creó con una versión más reciente. Actualiza la app.|Este backup foi criado por uma versão mais nova. Atualize o app.|Cette sauvegarde provient d’une version plus récente. Mettez l’app à jour.|Diese Sicherung stammt aus einer neueren Version. Bitte aktualisiere die App.|Cadangan ini dibuat oleh versi yang lebih baru. Perbarui aplikasi.|यह बैकअप नए संस्करण से बना है। कृपया ऐप अपडेट करें।
Wrong password.|Contraseña incorrecta.|Senha incorreta.|Mot de passe incorrect.|Falsches Passwort.|Kata sandi salah.|गलत पासवर्ड।
Could not save the backup. Please try again.|No se pudo guardar la copia. Inténtalo de nuevo.|Não foi possível salvar o backup. Tente novamente.|Impossible d’enregistrer la sauvegarde. Réessayez.|Sicherung konnte nicht gespeichert werden. Bitte erneut versuchen.|Cadangan tidak dapat disimpan. Coba lagi.|बैकअप सहेजा नहीं जा सका। कृपया फिर कोशिश करें।
Password must be at least 6 characters.|La contraseña debe tener al menos 6 caracteres.|A senha deve ter pelo menos 6 caracteres.|Le mot de passe doit comporter au moins 6 caractères.|Das Passwort muss mindestens 6 Zeichen haben.|Kata sandi minimal 6 karakter.|पासवर्ड कम से कम 6 अक्षरों का होना चाहिए।
Passwords do not match.|Las contraseñas no coinciden.|As senhas não coincidem.|Les mots de passe ne correspondent pas.|Die Passwörter stimmen nicht überein.|Kata sandi tidak cocok.|पासवर्ड मेल नहीं खाते।
Back up data|Hacer copia de seguridad|Fazer backup dos dados|Sauvegarder les données|Daten sichern|Cadangkan data|डेटा का बैकअप लें
Save a copy wherever you choose|Guarda una copia donde quieras|Salve uma cópia onde quiser|Enregistrez une copie où vous voulez|Speichere eine Kopie, wo du möchtest|Simpan salinan di tempat pilihan Anda|अपनी पसंद की जगह कॉपी सहेजें
Create backup file|Crear archivo de copia|Criar arquivo de backup|Créer le fichier de sauvegarde|Sicherungsdatei erstellen|Buat file cadangan|बैकअप फ़ाइल बनाएँ
Protect with a password|Proteger con contraseña|Proteger com senha|Protéger par mot de passe|Mit Passwort schützen|Lindungi dengan kata sandi|पासवर्ड से सुरक्षित करें
Recommended: the file holds health data|Recomendado: el archivo contiene datos de salud|Recomendado: o arquivo contém dados de saúde|Recommandé : le fichier contient des données de santé|Empfohlen: Die Datei enthält Gesundheitsdaten|Disarankan: file berisi data kesehatan|सुझाव: फ़ाइल में स्वास्थ्य डेटा है
Password|Contraseña|Senha|Mot de passe|Passwort|Kata sandi|पासवर्ड
Confirm password|Confirmar contraseña|Confirmar senha|Confirmer le mot de passe|Passwort bestätigen|Konfirmasi kata sandi|पासवर्ड की पुष्टि करें
The file cannot be restored without this password.|El archivo no se puede restaurar sin esta contraseña.|O arquivo não pode ser restaurado sem esta senha.|Le fichier ne peut pas être restauré sans ce mot de passe.|Ohne dieses Passwort kann die Datei nicht wiederhergestellt werden.|File tidak dapat dipulihkan tanpa kata sandi ini.|इस पासवर्ड के बिना फ़ाइल रीस्टोर नहीं हो सकती।
Backup saved.|Copia guardada.|Backup salvo.|Sauvegarde enregistrée.|Sicherung gespeichert.|Cadangan tersimpan.|बैकअप सहेजा गया।
Enter password|Introduce la contraseña|Digite a senha|Saisissez le mot de passe|Passwort eingeben|Masukkan kata sandi|पासवर्ड डालें
This backup is protected|Esta copia está protegida|Este backup está protegido|Cette sauvegarde est protégée|Diese Sicherung ist geschützt|Cadangan ini dilindungi|यह बैकअप सुरक्षित है
Open backup|Abrir copia|Abrir backup|Ouvrir la sauvegarde|Sicherung öffnen|Buka cadangan|बैकअप खोलें
Working…|Procesando…|Processando…|Traitement…|Wird bearbeitet…|Memproses…|प्रोसेस हो रहा है…
Restore from a backup?|¿Restaurar desde una copia?|Restaurar a partir de um backup?|Restaurer depuis une sauvegarde ?|Aus einer Sicherung wiederherstellen?|Pulihkan dari cadangan?|बैकअप से रीस्टोर करें?
All data currently on this device will be replaced by the data in the backup file.|Todos los datos actuales de este dispositivo se reemplazarán por los del archivo de copia.|Todos os dados atuais deste dispositivo serão substituídos pelos dados do arquivo de backup.|Toutes les données actuelles de cet appareil seront remplacées par celles du fichier de sauvegarde.|Alle aktuellen Daten auf diesem Gerät werden durch die Daten der Sicherungsdatei ersetzt.|Semua data saat ini di perangkat ini akan diganti dengan data dari file cadangan.|इस डिवाइस का मौजूदा सारा डेटा बैकअप फ़ाइल के डेटा से बदल दिया जाएगा।
Choose file|Elegir archivo|Escolher arquivo|Choisir un fichier|Datei auswählen|Pilih file|फ़ाइल चुनें
Restore this backup?|¿Restaurar esta copia?|Restaurar este backup?|Restaurer cette sauvegarde ?|Diese Sicherung wiederherstellen?|Pulihkan cadangan ini?|यह बैकअप रीस्टोर करें?
Restore|Restaurar|Restaurar|Restaurer|Wiederherstellen|Pulihkan|रीस्टोर करें
Data restored.|Datos restaurados.|Dados restaurados.|Données restaurées.|Daten wiederhergestellt.|Data dipulihkan.|डेटा रीस्टोर हो गया।
On|Activado|Ativado|Activé|An|Aktif|चालू
Off|Desactivado|Desativado|Désactivé|Aus|Nonaktif|बंद
Export to a file, optionally password-protected|Exportar a un archivo, con contraseña opcional|Exportar para um arquivo, com senha opcional|Exporter dans un fichier, avec mot de passe facultatif|Als Datei exportieren, optional mit Passwort|Ekspor ke file, bisa dengan kata sandi|फ़ाइल में एक्सपोर्ट करें, चाहें तो पासवर्ड के साथ
Restore from a backup|Restaurar desde una copia|Restaurar de um backup|Restaurer depuis une sauvegarde|Aus Sicherung wiederherstellen|Pulihkan dari cadangan|बैकअप से रीस्टोर करें
Have a backup? Restore it|¿Tienes una copia? Restáurala|Tem um backup? Restaure|Vous avez une sauvegarde ? Restaurez-la|Hast du eine Sicherung? Wiederherstellen|Punya cadangan? Pulihkan|बैकअप है? रीस्टोर करें
No reference length yet.|Aún no hay longitud de referencia.|Ainda não há comprimento de referência.|Pas encore de taille de référence.|Noch keine Referenzlänge.|Belum ada panjang acuan.|अभी कोई संदर्भ लंबाई नहीं है।
Save appointments and little moments here.|Guarda aquí tus citas y pequeños momentos.|Salve aqui consultas e pequenos momentos.|Enregistrez ici vos rendez-vous et petits moments.|Speichere hier Termine und kleine Momente.|Simpan jadwal kontrol dan momen kecil di sini.|अपॉइंटमेंट और छोटे-छोटे पल यहाँ सहेजें।
Keep a moment from your journey|Guarda un momento de tu camino|Guarde um momento da sua jornada|Gardez un moment de votre parcours|Halte einen Moment deiner Reise fest|Simpan momen dari perjalananmu|अपने सफ़र का एक पल सहेजें
What was special today?|¿Qué fue especial hoy?|O que foi especial hoje?|Qu’est-ce qui était spécial aujourd’hui ?|Was war heute besonders?|Apa yang istimewa hari ini?|आज क्या ख़ास रहा?
Mamá Journey · Updated 20 Dec 2026|Mamá Journey · Actualizado el 20 dic 2026|Mamá Journey · Atualizado em 20 dez. 2026|Mamá Journey · Mis à jour le 20 déc. 2026|Mamá Journey · Aktualisiert am 20. Dez. 2026|Mamá Journey · Diperbarui 20 Des 2026|Mamá Journey · 20 दिस॰ 2026 को अपडेट किया गया
Device language|Idioma del dispositivo|Idioma do dispositivo|Langue de l’appareil|Gerätesprache|Bahasa perangkat|डिवाइस की भाषा
Pregnancy character illustration|Ilustración de personaje del embarazo|Ilustração de personagem da gravidez|Illustration d’un personnage enceinte|Illustration einer Schwangerschaftsfigur|Ilustrasi karakter kehamilan|गर्भावस्था पात्र का चित्र
Save a little moment from today.|Guarda un pequeño momento de hoy.|Salve um pequeno momento de hoje.|Enregistrez un petit moment d’aujourd’hui.|Halte einen kleinen Moment von heute fest.|Simpan momen kecil hari ini.|आज का एक छोटा-सा पल सहेजें।
There was a storage error. Please check device storage.|Hubo un error de almacenamiento. Revisa el almacenamiento del dispositivo.|Ocorreu um erro de armazenamento. Verifique o armazenamento do dispositivo.|Une erreur de stockage s’est produite. Vérifiez l’espace de stockage de l’appareil.|Speicherfehler. Bitte prüfe den Gerätespeicher.|Terjadi kesalahan penyimpanan. Periksa penyimpanan perangkat.|स्टोरेज में त्रुटि हुई। कृपया डिवाइस स्टोरेज जाँचें।
Pregnant mother illustration|Ilustración de mamá embarazada|Ilustração de mãe grávida|Illustration d’une maman enceinte|Illustration einer schwangeren Mutter|Ilustrasi ibu hamil|गर्भवती माँ का चित्र
Your motherhood\njourney starts here.|Tu camino como mamá\nempieza aquí.|Sua jornada como mãe\ncomeça aqui.|Votre parcours de maman\ncommence ici.|Deine Reise als Mama\nbeginnt hier.|Perjalananmu menjadi ibu\ndimulai di sini.|आपका मातृत्व का सफ़र\nयहीं से शुरू होता है।
Create your private profile to follow your pregnancy journey.|Crea tu perfil privado para seguir tu embarazo.|Crie seu perfil privado para acompanhar sua gravidez.|Créez votre profil privé pour suivre votre grossesse.|Erstelle dein privates Profil, um deine Schwangerschaft zu begleiten.|Buat profil pribadimu untuk mengikuti perjalanan kehamilanmu.|अपनी गर्भावस्था के सफ़र पर नज़र रखने के लिए अपनी निजी प्रोफ़ाइल बनाएँ।
A personal tracking journal, not a medical diagnostic app.|Un diario personal de seguimiento, no una app de diagnóstico médico.|Um diário pessoal de acompanhamento, não um app de diagnóstico médico.|Un journal de suivi personnel, pas une app de diagnostic médical.|Ein persönliches Tagebuch, keine App für medizinische Diagnosen.|Jurnal pemantauan pribadi, bukan aplikasi diagnosis medis.|एक निजी ट्रैकिंग डायरी, मेडिकल जाँच-निदान वाला ऐप नहीं।
Record results provided by your clinician. The app does not interpret tests.|Registra los resultados que te dio tu profesional de salud. La app no interpreta pruebas.|Registre os resultados fornecidos pelo seu profissional de saúde. O app não interpreta exames.|Notez les résultats fournis par votre professionnel de santé. L’app n’interprète pas les examens.|Trage die Ergebnisse ein, die du von deiner Ärztin oder Hebamme bekommen hast. Die App wertet keine Untersuchungen aus.|Catat hasil yang diberikan tenaga kesehatanmu. Aplikasi ini tidak menafsirkan hasil pemeriksaan.|अपने डॉक्टर से मिले नतीजे दर्ज करें। ऐप जाँचों का मतलब नहीं बताता।
Save visit results and notes|Guarda resultados y notas de consultas|Salve resultados e anotações das consultas|Enregistrez résultats et notes de consultation|Ergebnisse und Notizen von Terminen speichern|Simpan hasil dan catatan kontrol|जाँच के नतीजे और नोट्स सहेजें
e.g. Second ultrasound|p. ej., Segunda ecografía|ex.: Segundo ultrassom|ex. : Deuxième échographie|z. B. Zweiter Ultraschall|mis. USG kedua|जैसे: दूसरा अल्ट्रासाउंड
e.g. Lab result|p. ej., Resultado de laboratorio|ex.: Resultado de exame|ex. : Résultat d’analyse|z. B. Laborergebnis|mis. Hasil lab|जैसे: लैब रिपोर्ट
Enter a record title|Escribe un título para el registro|Digite um título para o registro|Saisissez un titre|Gib einen Titel ein|Masukkan judul catatan|रिकॉर्ड का शीर्षक लिखें
Vietnamese dong|Dong vietnamita|Dong vietnamita|Dong vietnamien|Vietnamesischer Dong|Dong Vietnam|वियतनामी डोंग
US dollar|Dólar estadounidense|Dólar americano|Dollar américain|US-Dollar|Dolar AS|अमेरिकी डॉलर
Euro|Euro|Euro|Euro|Euro|Euro|यूरो
British pound|Libra esterlina|Libra esterlina|Livre sterling|Britisches Pfund|Pound sterling|ब्रिटिश पाउंड
Indian rupee|Rupia india|Rupia indiana|Roupie indienne|Indische Rupie|Rupee India|भारतीय रुपया
Japanese yen|Yen japonés|Iene japonês|Yen japonais|Japanischer Yen|Yen Jepang|जापानी येन
Choose the currency; amounts are not converted.|Elige la moneda; los montos no se convierten.|Escolha a moeda; os valores não são convertidos.|Choisissez la devise ; les montants ne sont pas convertis.|Wähle die Währung; Beträge werden nicht umgerechnet.|Pilih mata uang; jumlah tidak dikonversi.|मुद्रा चुनें; रकम बदली नहीं जाती।
No expenses in this filter.|No hay gastos en este filtro.|Nenhuma despesa neste filtro.|Aucune dépense dans ce filtre.|Keine Ausgaben in diesem Filter.|Tidak ada pengeluaran di filter ini.|इस फ़िल्टर में कोई ख़र्च नहीं।
Currencies are totaled separately, without conversion.|Las monedas se suman por separado, sin conversión.|As moedas são somadas separadamente, sem conversão.|Les devises sont totalisées séparément, sans conversion.|Währungen werden getrennt summiert, ohne Umrechnung.|Mata uang dijumlahkan terpisah, tanpa konversi.|मुद्राओं का जोड़ अलग-अलग होता है, बिना बदले।
Track mama and baby spending|Controla los gastos de mamá y bebé|Acompanhe os gastos da mamãe e do bebê|Suivez les dépenses de maman et bébé|Ausgaben für Mama und Baby im Blick|Pantau pengeluaran ibu dan bayi|माँ और बच्चे के ख़र्च पर नज़र रखें
Enter an expense name|Escribe el nombre del gasto|Digite o nome da despesa|Saisissez le nom de la dépense|Gib einen Namen für die Ausgabe ein|Masukkan nama pengeluaran|ख़र्च का नाम लिखें
Medication / supplements|Medicamentos / suplementos|Medicamentos / suplementos|Médicaments / compléments|Medikamente / Nahrungsergänzung|Obat / suplemen|दवाएँ / सप्लीमेंट
No items for this day. Create a personal plan using Add.|No hay elementos para este día. Crea un plan personal con Añadir.|Nenhum item para este dia. Crie um plano pessoal em Adicionar.|Rien pour ce jour. Créez un plan personnel avec Ajouter.|Keine Einträge für diesen Tag. Erstelle mit Hinzufügen einen eigenen Plan.|Belum ada item untuk hari ini. Buat rencana pribadi lewat Tambah.|इस दिन के लिए कुछ नहीं है। जोड़ें से अपना निजी प्लान बनाएँ।
This is a future plan. Mark it only when that day arrives.|Es un plan futuro. Márcalo solo cuando llegue ese día.|Este é um plano futuro. Marque somente quando o dia chegar.|C’est un plan à venir. Cochez-le seulement le jour venu.|Das ist ein zukünftiger Plan. Hake ihn erst an diesem Tag ab.|Ini rencana mendatang. Tandai hanya saat harinya tiba.|यह आगे का प्लान है। उसी दिन आने पर ही निशान लगाएँ।
Toggle completion|Marcar como hecho|Marcar como concluído|Cocher / décocher|Erledigt umschalten|Ubah status selesai|पूरा होने का निशान बदलें
Add your own tasks and select repeat days. Times are a personal schedule, not automatic alarms.|Añade tus propias tareas y elige los días de repetición. Las horas son un horario personal, no alarmas automáticas.|Adicione suas próprias tarefas e escolha os dias de repetição. Os horários são uma agenda pessoal, não alarmes automáticos.|Ajoutez vos propres tâches et choisissez les jours de répétition. Les horaires sont un planning personnel, pas des alarmes automatiques.|Füge eigene Aufgaben hinzu und wähle Wiederholungstage. Die Zeiten sind ein persönlicher Plan, keine automatischen Alarme.|Tambahkan tugasmu sendiri dan pilih hari pengulangan. Waktu hanyalah jadwal pribadi, bukan alarm otomatis.|अपने काम जोड़ें और दोहराने के दिन चुनें। समय आपका निजी शेड्यूल है, अपने-आप बजने वाला अलार्म नहीं।
Delete this plan?|¿Eliminar este plan?|Excluir este plano?|Supprimer ce plan ?|Diesen Plan löschen?|Hapus rencana ini?|यह प्लान हटाएँ?
The plan and all its checkmarks will be deleted.|Se eliminarán el plan y todas sus marcas.|O plano e todas as suas marcações serão excluídos.|Le plan et toutes ses coches seront supprimés.|Der Plan und alle Häkchen werden gelöscht.|Rencana dan semua tanda centangnya akan dihapus.|प्लान और उसके सभी निशान हट जाएँगे।
Choose a time and repeat days|Elige una hora y los días de repetición|Escolha um horário e os dias de repetição|Choisissez une heure et les jours de répétition|Wähle eine Uhrzeit und Wiederholungstage|Pilih waktu dan hari pengulangan|समय और दोहराने के दिन चुनें
Enter a task name|Escribe el nombre de la tarea|Digite o nome da tarefa|Saisissez le nom de la tâche|Gib einen Aufgabennamen ein|Masukkan nama tugas|काम का नाम लिखें
Record only the schedule already given by your healthcare team. The app does not advise medicines or doses.|Registra solo el horario que ya te indicó tu equipo de salud. La app no recomienda medicamentos ni dosis.|Registre apenas o esquema já indicado pela sua equipe de saúde. O app não recomenda medicamentos nem doses.|Notez uniquement le schéma déjà indiqué par votre équipe soignante. L’app ne conseille ni médicaments ni doses.|Trage nur den Plan ein, den dein Behandlungsteam dir bereits gegeben hat. Die App empfiehlt keine Medikamente oder Dosierungen.|Catat hanya jadwal yang sudah diberikan tim kesehatanmu. Aplikasi ini tidak menyarankan obat atau dosis.|सिर्फ़ वही शेड्यूल दर्ज करें जो आपकी स्वास्थ्य टीम ने पहले से दिया है। ऐप दवा या खुराक की सलाह नहीं देता।
Unsaved edits for the current day will be discarded.|Se descartarán los cambios sin guardar de este día.|As alterações não salvas deste dia serão descartadas.|Les modifications non enregistrées de ce jour seront perdues.|Nicht gespeicherte Änderungen für diesen Tag werden verworfen.|Perubahan yang belum disimpan untuk hari ini akan dibuang.|इस दिन के बिना सहेजे बदलाव हटा दिए जाएँगे।
Seek care for concerning or severe symptoms. The log cannot establish safety.|Busca atención médica ante síntomas preocupantes o graves. El registro no puede garantizar que todo esté bien.|Procure atendimento em caso de sintomas preocupantes ou graves. O registro não garante que está tudo bem.|Consultez en cas de symptômes inquiétants ou sévères. Le journal ne permet pas de garantir que tout va bien.|Lass besorgniserregende oder starke Beschwerden ärztlich abklären. Das Tagebuch kann keine Sicherheit geben.|Segera cari pertolongan medis jika ada gejala yang mengkhawatirkan atau berat. Catatan ini tidak dapat memastikan kondisimu aman.|चिंता वाले या गंभीर लक्षणों पर डॉक्टर से संपर्क करें। यह लॉग सुरक्षा की पुष्टि नहीं कर सकता।
Anything to remember today…|Algo que recordar hoy…|Algo para lembrar hoje…|Quelque chose à retenir aujourd’hui…|Was möchtest du dir heute merken…|Ada yang ingin diingat hari ini…|आज याद रखने लायक कुछ…
Mean of recorded days|Promedio de los días registrados|Média dos dias registrados|Moyenne des jours enregistrés|Durchschnitt der erfassten Tage|Rata-rata hari yang tercatat|दर्ज दिनों का औसत
Routine checkmarks|Marcas de rutina|Marcações da rotina|Coches de routine|Routine-Häkchen|Centang rutinitas|रूटीन के निशान
h|h|h|h|Std.|j|घं॰
min|min|min|min|Min.|mnt|मि॰
Entries in this period|Registros en este periodo|Registros neste período|Entrées sur cette période|Einträge in diesem Zeitraum|Catatan pada periode ini|इस अवधि की एंट्री
BP (mmHg)|PA (mmHg)|PA (mmHg)|TA (mmHg)|RR (mmHg)|TD (mmHg)|BP (mmHg)
Pulse (bpm)|Pulso (lpm)|Pulso (bpm)|Pouls (bpm)|Puls (bpm)|Nadi (bpm)|नब्ज़ (bpm)
Record actual measurements only. This app does not classify readings. Discuss measurement and follow-up with your clinician.|Registra solo mediciones reales. Esta app no clasifica las lecturas. Habla con tu profesional de salud sobre las mediciones y el seguimiento.|Registre apenas medições reais. Este app não classifica as leituras. Converse com seu profissional de saúde sobre as medições e o acompanhamento.|Notez uniquement des mesures réelles. Cette app ne classe pas les valeurs. Parlez des mesures et du suivi avec votre professionnel de santé.|Trage nur tatsächlich gemessene Werte ein. Diese App bewertet keine Werte. Besprich Messung und weitere Kontrollen mit deiner Ärztin oder deinem Arzt.|Catat hanya hasil pengukuran sebenarnya. Aplikasi ini tidak mengelompokkan hasil. Diskusikan pengukuran dan tindak lanjutnya dengan tenaga kesehatanmu.|सिर्फ़ असली माप ही दर्ज करें। यह ऐप रीडिंग का वर्गीकरण नहीं करता। माप और आगे की जाँच के बारे में अपने डॉक्टर से बात करें।
Last 7 reading trends|Tendencia de las últimas 7 lecturas|Tendência das últimas 7 leituras|Tendance des 7 dernières mesures|Verlauf der letzten 7 Messungen|Tren 7 pengukuran terakhir|पिछली 7 रीडिंग का रुझान
Save readings, not a diagnosis|Guarda lecturas, no un diagnóstico|Salve leituras, não um diagnóstico|Enregistrez des mesures, pas un diagnostic|Werte speichern, keine Diagnose|Simpan hasil ukur, bukan diagnosis|रीडिंग सहेजें, निदान नहीं
Enter a valid pressure pair or pulse.|Ingresa un par de presión o un pulso válido.|Digite um par de pressão ou um pulso válido.|Saisissez une paire de tension ou un pouls valide.|Gib ein gültiges Blutdruckpaar oder einen Puls ein.|Masukkan pasangan tekanan darah atau nadi yang valid.|सही प्रेशर जोड़ी या नब्ज़ दर्ज करें।
Blood pressure (mmHg)|Presión arterial (mmHg)|Pressão arterial (mmHg)|Tension artérielle (mmHg)|Blutdruck (mmHg)|Tekanan darah (mmHg)|ब्लड प्रेशर (mmHg)
Included in your calendar|Incluida en tu calendario|Incluída na sua agenda|Inclus dans votre calendrier|In deinem Kalender|Masuk ke kalendermu|आपके कैलेंडर में शामिल
No appointments yet.|Aún no hay citas.|Ainda não há consultas.|Aucun rendez-vous pour l’instant.|Noch keine Termine.|Belum ada jadwal kontrol.|अभी कोई अपॉइंटमेंट नहीं।
No completed visits.|No hay consultas completadas.|Nenhuma consulta concluída.|Aucune consultation terminée.|Keine abgeschlossenen Termine.|Belum ada kontrol yang selesai.|कोई पूरी हुई विज़िट नहीं।
Android reminders may be delayed by battery or notification settings. Do not use them for emergencies.|Los recordatorios de Android pueden retrasarse por la configuración de batería o notificaciones. No los uses para emergencias.|Os lembretes do Android podem atrasar por causa das configurações de bateria ou notificações. Não os use em emergências.|Les rappels Android peuvent être retardés par les réglages de batterie ou de notifications. Ne les utilisez pas en cas d’urgence.|Android-Erinnerungen können durch Akku- oder Benachrichtigungseinstellungen verzögert werden. Verlass dich in Notfällen nicht darauf.|Pengingat Android bisa terlambat karena pengaturan baterai atau notifikasi. Jangan mengandalkannya untuk keadaan darurat.|बैटरी या नोटिफ़िकेशन सेटिंग की वजह से Android रिमाइंडर देर से आ सकते हैं। आपात स्थिति के लिए इन पर निर्भर न रहें।
Plan and set a reminder|Planifica y pon un recordatorio|Planeje e crie um lembrete|Planifier et créer un rappel|Planen und Erinnerung einstellen|Rencanakan dan pasang pengingat|प्लान बनाएँ और रिमाइंडर लगाएँ
Saving…|Guardando…|Salvando…|Enregistrement…|Wird gespeichert…|Menyimpan…|सहेजा जा रहा है…
Appointment saved; reminder unavailable. Check permission and time.|Cita guardada; recordatorio no disponible. Revisa el permiso y la hora.|Consulta salva; lembrete indisponível. Verifique a permissão e o horário.|Rendez-vous enregistré ; rappel indisponible. Vérifiez l’autorisation et l’heure.|Termin gespeichert; Erinnerung nicht verfügbar. Prüfe Berechtigung und Uhrzeit.|Jadwal tersimpan; pengingat tidak tersedia. Periksa izin dan waktunya.|अपॉइंटमेंट सहेजा गया; रिमाइंडर उपलब्ध नहीं। अनुमति और समय जाँचें।
Week tags are planning suggestions, not medical requirements.|Las etiquetas de semana son sugerencias para planificar, no requisitos médicos.|As semanas indicadas são sugestões de planejamento, não exigências médicas.|Les semaines indiquées sont des suggestions de planification, pas des obligations médicales.|Wochenangaben sind Planungsvorschläge, keine medizinischen Vorgaben.|Label minggu adalah saran perencanaan, bukan keharusan medis.|हफ़्ते के टैग योजना के सुझाव हैं, मेडिकल ज़रूरत नहीं।
No items in this filter.|No hay elementos en este filtro.|Nenhum item neste filtro.|Aucun élément dans ce filtre.|Keine Einträge in diesem Filter.|Tidak ada item di filter ini.|इस फ़िल्टर में कुछ नहीं।
Pain relief preferences / questions|Preferencias / preguntas sobre alivio del dolor|Preferências / dúvidas sobre alívio da dor|Préférences / questions sur le soulagement de la douleur|Wünsche / Fragen zur Schmerzlinderung|Preferensi / pertanyaan soal pereda nyeri|दर्द से राहत की पसंद / सवाल
Newborn care preferences|Preferencias de cuidado del recién nacido|Preferências de cuidados com o recém-nascido|Préférences de soins du nouveau-né|Wünsche zur Versorgung des Neugeborenen|Preferensi perawatan bayi baru lahir|नवजात की देखभाल की पसंद
Other discussion notes|Otras notas para conversar|Outras anotações para conversar|Autres points à aborder|Weitere Gesprächsnotizen|Catatan diskusi lainnya|चर्चा के अन्य नोट्स
Preferences to discuss with your maternity team. Plans may need to adapt.|Preferencias para hablar con tu equipo de maternidad. Los planes pueden tener que cambiar.|Preferências para conversar com sua equipe de maternidade. Os planos podem precisar mudar.|Préférences à discuter avec votre équipe de maternité. Les plans peuvent devoir s’adapter.|Wünsche, die du mit deinem Geburtsteam besprechen kannst. Pläne müssen eventuell angepasst werden.|Preferensi untuk didiskusikan dengan tim persalinanmu. Rencana mungkin perlu disesuaikan.|अपनी मैटरनिटी टीम से चर्चा करने वाली पसंद। प्लान में बदलाव की ज़रूरत पड़ सकती है।
Reference: NHS birth preferences.|Referencia: preferencias de parto del NHS.|Referência: preferências de parto do NHS.|Référence : préférences d’accouchement du NHS.|Quelle: NHS-Geburtswünsche.|Referensi: preferensi persalinan NHS.|संदर्भ: NHS बर्थ प्रेफ़रेंस।
Repeat plans · daily checkmarks|Planes repetidos · marcas diarias|Planos repetidos · marcações diárias|Plans répétés · coches quotidiennes|Wiederkehrende Pläne · tägliche Häkchen|Rencana berulang · centang harian|दोहराए जाने वाले प्लान · रोज़ के निशान
CDC reference information|Información de referencia de los CDC|Informações de referência do CDC|Informations de référence du CDC|CDC-Referenzinformationen|Informasi referensi CDC|CDC की संदर्भ जानकारी
Your recording goal is reached|Alcanzaste tu meta de registro|Você atingiu sua meta de registro|Votre objectif d’enregistrement est atteint|Dein Aufzeichnungsziel ist erreicht|Target pencatatanmu tercapai|आपका रिकॉर्डिंग लक्ष्य पूरा हुआ
The goal is for personal logging only.|La meta es solo para tu registro personal.|A meta é apenas para seu registro pessoal.|L’objectif sert uniquement à votre suivi personnel.|Das Ziel dient nur deiner persönlichen Aufzeichnung.|Target ini hanya untuk catatan pribadi.|यह लक्ष्य सिर्फ़ आपके निजी रिकॉर्ड के लिए है।
Saved sessions will appear here.|Las sesiones guardadas aparecerán aquí.|As sessões salvas aparecerão aqui.|Les séances enregistrées apparaîtront ici.|Gespeicherte Sitzungen erscheinen hier.|Sesi yang disimpan akan muncul di sini.|सहेजे गए सेशन यहाँ दिखेंगे।
Recording goal|Meta de registro|Meta de registro|Objectif d’enregistrement|Aufzeichnungsziel|Target pencatatan|रिकॉर्डिंग लक्ष्य
Movements to record in one session|Movimientos a registrar por sesión|Movimentos a registrar por sessão|Mouvements à noter par séance|Bewegungen pro Sitzung|Gerakan yang dicatat per sesi|एक सेशन में दर्ज करने वाली हलचलें
Tap stop when it ends.|Toca detener cuando termine.|Toque em parar quando terminar.|Touchez Arrêter quand elle se termine.|Tippe auf Stopp, wenn sie endet.|Ketuk berhenti saat selesai.|ख़त्म होने पर रोकें दबाएँ।
Tap start to record a contraction.|Toca iniciar para registrar una contracción.|Toque em iniciar para registrar uma contração.|Touchez Démarrer pour noter une contraction.|Tippe auf Start, um eine Wehe zu erfassen.|Ketuk mulai untuk mencatat kontraksi.|संकुचन दर्ज करने के लिए शुरू करें दबाएँ।
No contractions recorded yet.|Aún no hay contracciones registradas.|Nenhuma contração registrada ainda.|Aucune contraction enregistrée.|Noch keine Wehen erfasst.|Belum ada kontraksi yang tercatat.|अभी कोई संकुचन दर्ज नहीं।
Timing only, not a diagnosis. Seek urgent maternity advice for ruptured membranes, bleeding, reduced movements or suspected labour before 37 weeks.|Solo mide tiempos, no es un diagnóstico. Busca atención de maternidad urgente si rompes fuente, tienes sangrado, notas menos movimientos o sospechas trabajo de parto antes de las 37 semanas.|Apenas cronometra, não é um diagnóstico. Procure atendimento obstétrico urgente se a bolsa romper, houver sangramento, menos movimentos do bebê ou suspeita de trabalho de parto antes de 37 semanas.|Chronométrage uniquement, pas un diagnostic. Contactez d’urgence la maternité en cas de perte des eaux, de saignements, de mouvements réduits ou de suspicion de travail avant 37 semaines.|Nur Zeitmessung, keine Diagnose. Wende dich sofort an den Kreißsaal bei Blasensprung, Blutungen, weniger Kindsbewegungen oder Verdacht auf Wehen vor der 37. Woche.|Hanya pencatat waktu, bukan diagnosis. Segera cari pertolongan persalinan jika ketuban pecah, ada perdarahan, gerakan janin berkurang, atau ada tanda persalinan sebelum 37 minggu.|सिर्फ़ समय दर्ज करता है, निदान नहीं। पानी की थैली फटने, ख़ून आने, बच्चे की हलचल कम होने या 37 हफ़्ते से पहले प्रसव पीड़ा का शक होने पर तुरंत मैटरनिटी सलाह लें।
Prepare your hospital bag|Prepara tu maleta para el hospital|Prepare sua mala da maternidade|Préparez votre valise de maternité|Pack deine Kliniktasche|Siapkan tas persalinanmu|अस्पताल का बैग तैयार करें
Change within selected readings|Cambio entre las lecturas seleccionadas|Variação entre as leituras selecionadas|Variation entre les mesures sélectionnées|Veränderung zwischen den ausgewählten Messungen|Perubahan pada hasil ukur yang dipilih|चुनी गई रीडिंग के बीच बदलाव
Measurements are your personal history, without weight-change targets.|Las mediciones son tu historial personal, sin metas de cambio de peso.|As medidas são seu histórico pessoal, sem metas de variação de peso.|Les mesures sont votre historique personnel, sans objectif de variation de poids.|Die Messungen sind deine persönliche Übersicht, ohne Gewichtsziele.|Ukuran ini adalah riwayat pribadimu, tanpa target perubahan berat badan.|माप आपका निजी रिकॉर्ड हैं, वज़न बदलने के किसी लक्ष्य के बिना।
Track your measurements over time|Sigue tus mediciones a lo largo del tiempo|Acompanhe suas medidas ao longo do tempo|Suivez vos mesures au fil du temps|Verfolge deine Maße im Zeitverlauf|Pantau ukuranmu dari waktu ke waktu|समय के साथ अपने माप पर नज़र रखें
Use last measurement|Usar la última medición|Usar a última medida|Utiliser la dernière mesure|Letzte Messung übernehmen|Pakai ukuran terakhir|पिछला माप इस्तेमाल करें
No week|Sin semana|Sem semana|Sans semaine|Keine Woche|Tanpa minggu|कोई हफ़्ता नहीं
Choose a week with photos|Elige una semana con fotos|Escolha uma semana com fotos|Choisissez une semaine avec des photos|Wähle eine Woche mit Fotos|Pilih minggu yang ada fotonya|फ़ोटो वाला हफ़्ता चुनें
Album limit: 300 photos. Remove some before adding more.|Límite del álbum: 300 fotos. Elimina algunas antes de añadir más.|Limite do álbum: 300 fotos. Remova algumas antes de adicionar mais.|Limite de l’album : 300 photos. Supprimez-en avant d’en ajouter.|Albumlimit: 300 Fotos. Entferne einige, bevor du neue hinzufügst.|Batas album: 300 foto. Hapus beberapa sebelum menambah lagi.|एल्बम की सीमा: 300 फ़ोटो। और जोड़ने से पहले कुछ हटाएँ।
A bump photo, ultrasound image or a favorite memory.|Una foto de la pancita, una ecografía o un recuerdo favorito.|Uma foto da barriga, um ultrassom ou uma lembrança favorita.|Une photo du ventre, une échographie ou un souvenir préféré.|Ein Babybauch-Foto, ein Ultraschallbild oder eine Lieblingserinnerung.|Foto perut, gambar USG, atau kenangan favorit.|बेबी बंप की फ़ोटो, अल्ट्रासाउंड तस्वीर या कोई प्यारी याद।
Try another week or category.|Prueba otra semana u otra categoría.|Tente outra semana ou categoria.|Essayez une autre semaine ou catégorie.|Probiere eine andere Woche oder Kategorie.|Coba minggu atau kategori lain.|कोई और हफ़्ता या श्रेणी आज़माएँ।
Album is full. Remove a photo before adding.|El álbum está lleno. Elimina una foto antes de añadir.|O álbum está cheio. Remova uma foto antes de adicionar.|L’album est plein. Supprimez une photo avant d’en ajouter.|Das Album ist voll. Entferne ein Foto, bevor du eins hinzufügst.|Album penuh. Hapus satu foto sebelum menambah.|एल्बम भर गया है। जोड़ने से पहले एक फ़ोटो हटाएँ।
Photo stays in your private app album|La foto se queda en el álbum privado de la app|A foto fica no álbum privado do app|La photo reste dans l’album privé de l’app|Das Foto bleibt im privaten App-Album|Foto tetap di album pribadi aplikasi|फ़ोटो ऐप के निजी एल्बम में ही रहती है
Could not save photo. Check storage and retry.|No se pudo guardar la foto. Revisa el almacenamiento e inténtalo de nuevo.|Não foi possível salvar a foto. Verifique o armazenamento e tente de novo.|Impossible d’enregistrer la photo. Vérifiez le stockage et réessayez.|Foto konnte nicht gespeichert werden. Prüfe den Speicher und versuche es erneut.|Gagal menyimpan foto. Periksa penyimpanan lalu coba lagi.|फ़ोटो सहेजी नहीं जा सकी। स्टोरेज जाँचें और फिर कोशिश करें।
Unable to import photo. Choose another image (up to 25 MB).|No se pudo importar la foto. Elige otra imagen (hasta 25 MB).|Não foi possível importar a foto. Escolha outra imagem (até 25 MB).|Impossible d’importer la photo. Choisissez une autre image (25 Mo max.).|Foto konnte nicht importiert werden. Wähle ein anderes Bild (bis 25 MB).|Tidak dapat mengimpor foto. Pilih gambar lain (maks. 25 MB).|फ़ोटो इंपोर्ट नहीं हो सकी। कोई दूसरी तस्वीर चुनें (25 MB तक)।
Could not fully remove photo|No se pudo eliminar la foto por completo|Não foi possível remover a foto por completo|Impossible de supprimer entièrement la photo|Foto konnte nicht vollständig entfernt werden|Foto tidak dapat dihapus sepenuhnya|फ़ोटो पूरी तरह हटाई नहीं जा सकी
Pinch to zoom in.|Pellizca para ampliar.|Faça pinça para ampliar.|Pincez pour zoomer.|Zum Vergrößern mit zwei Fingern zoomen.|Cubit untuk memperbesar.|ज़ूम करने के लिए पिंच करें।
Add at least 2 bump photos.|Añade al menos 2 fotos de la pancita.|Adicione pelo menos 2 fotos da barriga.|Ajoutez au moins 2 photos du ventre.|Füge mindestens 2 Babybauch-Fotos hinzu.|Tambahkan minimal 2 foto perut.|कम से कम 2 बेबी बंप फ़ोटो जोड़ें।
Saved bump photos|Fotos de la pancita guardadas|Fotos da barriga salvas|Photos du ventre enregistrées|Gespeicherte Babybauch-Fotos|Foto perut tersimpan|सहेजी गई बेबी बंप फ़ोटो
Look back at your journey through two moments.|Mira atrás en tu camino a través de dos momentos.|Relembre sua jornada através de dois momentos.|Revivez votre parcours à travers deux moments.|Blicke anhand von zwei Momenten auf deine Reise zurück.|Kenang perjalananmu lewat dua momen.|दो पलों के ज़रिए अपने सफ़र को फिर से देखें।
For memories only; photos do not assess fetal growth.|Solo para recuerdos; las fotos no evalúan el crecimiento fetal.|Apenas para recordação; as fotos não avaliam o crescimento fetal.|Pour les souvenirs uniquement ; les photos n’évaluent pas la croissance du fœtus.|Nur als Erinnerung; Fotos beurteilen nicht das Wachstum des Babys.|Hanya untuk kenangan; foto tidak menilai pertumbuhan janin.|सिर्फ़ यादों के लिए; फ़ोटो से गर्भ में बच्चे की बढ़त नहीं आँकी जाती।
General milestones, not an assessment of your baby’s health. Illustration is not to scale.|Hitos generales, no una evaluación de la salud de tu bebé. La ilustración no está a escala.|Marcos gerais, não uma avaliação da saúde do seu bebê. A ilustração não está em escala.|Étapes générales, pas une évaluation de la santé de votre bébé. Illustration non à l’échelle.|Allgemeine Meilensteine, keine Beurteilung der Gesundheit deines Babys. Illustration nicht maßstabsgetreu.|Tahapan umum, bukan penilaian kesehatan bayimu. Ilustrasi tidak sesuai skala.|सामान्य पड़ाव, आपके बच्चे की सेहत का आकलन नहीं। चित्र असली अनुपात में नहीं है।
View full preparation list|Ver la lista completa de preparativos|Ver lista completa de preparativos|Voir toute la liste de préparation|Ganze Vorbereitungsliste ansehen|Lihat daftar persiapan lengkap|तैयारी की पूरी सूची देखें
MedlinePlus – fetal development|MedlinePlus – desarrollo fetal|MedlinePlus – desenvolvimento fetal|MedlinePlus – développement du fœtus|MedlinePlus – Entwicklung des Babys|MedlinePlus – perkembangan janin|MedlinePlus – गर्भ में शिशु का विकास
NHS – week-by-week guide|NHS – guía semana a semana|NHS – guia semana a semana|NHS – guide semaine par semaine|NHS – Woche-für-Woche-Ratgeber|NHS – panduan per minggu|NHS – हफ़्ते-दर-हफ़्ते गाइड
NHS reference|Referencia del NHS|Referência do NHS|Référence NHS|NHS-Quelle|Referensi NHS|NHS संदर्भ
Reference link copied|Enlace de referencia copiado|Link de referência copiado|Lien de référence copié|Quellenlink kopiert|Tautan referensi disalin|संदर्भ लिंक कॉपी हो गया
Filter by stage; all articles remain available.|Filtra por etapa; todos los artículos siguen disponibles.|Filtre por fase; todos os artigos continuam disponíveis.|Filtrez par étape ; tous les articles restent disponibles.|Nach Phase filtern; alle Artikel bleiben verfügbar.|Filter menurut tahap; semua artikel tetap tersedia.|चरण के अनुसार फ़िल्टर करें; सभी लेख उपलब्ध रहते हैं।
No saved articles. Tap a bookmark to save one.|No hay artículos guardados. Toca un marcador para guardar uno.|Nenhum artigo salvo. Toque no marcador para salvar um.|Aucun article enregistré. Touchez un signet pour en enregistrer un.|Keine gespeicherten Artikel. Tippe auf ein Lesezeichen, um einen zu speichern.|Belum ada artikel tersimpan. Ketuk ikon penanda untuk menyimpan.|कोई सहेजा गया लेख नहीं। सहेजने के लिए बुकमार्क पर टैप करें।
Original educational summaries informed by NHS, MedlinePlus and CDC. Each article includes a reference.|Resúmenes educativos originales basados en NHS, MedlinePlus y CDC. Cada artículo incluye una referencia.|Resumos educativos originais baseados em NHS, MedlinePlus e CDC. Cada artigo inclui uma referência.|Résumés éducatifs originaux inspirés du NHS, de MedlinePlus et du CDC. Chaque article indique une référence.|Eigene Infotexte auf Grundlage von NHS, MedlinePlus und CDC. Jeder Artikel nennt eine Quelle.|Ringkasan edukasi orisinal berdasarkan NHS, MedlinePlus, dan CDC. Setiap artikel mencantumkan referensi.|NHS, MedlinePlus और CDC पर आधारित मौलिक शैक्षिक सारांश। हर लेख में एक संदर्भ दिया गया है।
Includes urgent-care guidance|Incluye orientación de atención urgente|Inclui orientações de atendimento urgente|Inclut des conseils en cas d’urgence|Mit Hinweisen für dringende Fälle|Termasuk panduan kondisi darurat|तुरंत देखभाल से जुड़ी सलाह शामिल
This action may contain ads.|Esta acción puede contener anuncios.|Esta ação pode conter anúncios.|Cette action peut contenir des publicités.|Diese Aktion kann Werbung enthalten.|Tindakan ini mungkin berisi iklan.|इस क्रिया में विज्ञापन हो सकते हैं।
Turn on notifications in Settings|Activa las notificaciones en Ajustes|Ative as notificações nas Configurações|Activez les notifications dans les Paramètres|Aktiviere Benachrichtigungen in den Einstellungen|Aktifkan notifikasi di Pengaturan|सेटिंग्स में सूचनाएँ चालू करें
Allow notifications?|¿Permitir notificaciones?|Permitir notificações?|Autoriser les notifications ?|Benachrichtigungen erlauben?|Izinkan notifikasi?|सूचनाओं की अनुमति दें?
We'll remind you before each appointment so you never miss one.|Te recordaremos cada cita para que no se te pase ninguna.|Vamos lembrar você antes de cada consulta para você não perder nenhuma.|Nous vous rappellerons chaque rendez-vous pour que vous n’en manquiez aucun.|Wir erinnern dich vor jedem Termin, damit du keinen verpasst.|Kami akan mengingatkan Bunda sebelum setiap janji temu agar tidak ada yang terlewat.|हम हर अपॉइंटमेंट से पहले आपको याद दिलाएँगे, ताकि कोई भी छूटे नहीं।
A gentle daily nudge helps you keep logging and caring for yourself.|Un suave recordatorio diario te ayuda a seguir registrando y cuidándote.|Um lembrete diário gentil ajuda você a continuar registrando e se cuidando.|Un petit rappel quotidien vous aide à continuer à noter et à prendre soin de vous.|Ein sanfter täglicher Hinweis hilft dir, dranzubleiben und gut für dich zu sorgen.|Pengingat harian yang lembut membantu Bunda tetap mencatat dan merawat diri.|रोज़ का एक हल्का-सा रिमाइंडर आपको लॉग करते रहने और अपना ख़याल रखने में मदद करता है।
Notifications let you get appointment and routine reminders on time.|Con las notificaciones recibirás a tiempo los recordatorios de citas y rutinas.|Com as notificações, você recebe na hora certa os lembretes de consultas e rotinas.|Les notifications vous permettent de recevoir à temps les rappels de rendez-vous et de routine.|Mit Benachrichtigungen bekommst du Termin- und Routine-Erinnerungen pünktlich.|Dengan notifikasi, pengingat janji temu dan rutinitas datang tepat waktu.|सूचनाओं से आपको अपॉइंटमेंट और दिनचर्या के रिमाइंडर समय पर मिलते हैं।
On-time prenatal appointment reminders|Recordatorios puntuales de citas prenatales|Lembretes pontuais de consultas de pré-natal|Rappels ponctuels des rendez-vous prénataux|Pünktliche Erinnerungen an Vorsorgetermine|Pengingat kontrol kehamilan tepat waktu|प्रसवपूर्व जाँच के समय पर रिमाइंडर
Medication, vitamin and daily routine reminders|Recordatorios de medicamentos, vitaminas y rutina diaria|Lembretes de remédios, vitaminas e rotina diária|Rappels de médicaments, vitamines et routine quotidienne|Erinnerungen an Medikamente, Vitamine und Tagesroutine|Pengingat obat, vitamin, dan rutinitas harian|दवा, विटामिन और रोज़ की दिनचर्या के रिमाइंडर
You can turn them off anytime|Puedes desactivarlas cuando quieras|Você pode desativá-las quando quiser|Vous pouvez les désactiver à tout moment|Du kannst sie jederzeit ausschalten|Bisa dimatikan kapan saja|आप इन्हें कभी भी बंद कर सकती हैं
In Settings: tap Notifications, then turn on Allow notifications.|En Ajustes: toca Notificaciones y luego activa Permitir notificaciones.|Nas Configurações: toque em Notificações e ative Permitir notificações.|Dans les Paramètres : touchez Notifications, puis activez Autoriser les notifications.|In den Einstellungen: Tippe auf Benachrichtigungen und aktiviere Benachrichtigungen zulassen.|Di Pengaturan: ketuk Notifikasi, lalu aktifkan Izinkan notifikasi.|सेटिंग्स में: सूचनाएँ पर टैप करें, फिर सूचनाओं की अनुमति दें चालू करें।
Next, tap “Allow” in the system dialog.|Ahora toca “Permitir” en el aviso del sistema.|Agora toque em “Permitir” no aviso do sistema.|Ensuite, touchez « Autoriser » dans la fenêtre du système.|Tippe als Nächstes im Systemdialog auf „Zulassen“.|Selanjutnya, ketuk “Izinkan” di dialog sistem.|अब सिस्टम डायलॉग में “अनुमति दें” पर टैप करें।
Open settings|Abrir ajustes|Abrir configurações|Ouvrir les paramètres|Einstellungen öffnen|Buka pengaturan|सेटिंग्स खोलें
Not now|Ahora no|Agora não|Plus tard|Nicht jetzt|Nanti saja|अभी नहीं
No ads · 5 themes · Unlimited album|Sin anuncios · 5 temas · Álbum ilimitado|Sem anúncios · 5 temas · Álbum ilimitado|Sans pub · 5 thèmes · Album illimité|Keine Werbung · 5 Designs · Unbegrenztes Album|Tanpa iklan · 5 tema · Album tanpa batas|कोई विज्ञापन नहीं · 5 थीम · असीमित एल्बम
Mamá Plus is coming soon. Nothing can be bought yet and you will not be charged.|Mamá Plus llegará pronto. Aún no se puede comprar nada y no se te cobrará.|O Mamá Plus chega em breve. Ainda não é possível comprar nada e você não será cobrada.|Mamá Plus arrive bientôt. Aucun achat n’est encore possible et vous ne serez pas débitée.|Mamá Plus kommt bald. Noch kann nichts gekauft werden und dir wird nichts berechnet.|Mamá Plus segera hadir. Belum ada yang bisa dibeli dan Bunda tidak akan dikenai biaya.|Mamá Plus जल्द आ रहा है। अभी कुछ भी खरीदा नहीं जा सकता और आपसे कोई शुल्क नहीं लिया जाएगा।
Nothing to restore yet: the store is not connected.|Aún no hay nada que restaurar: la tienda no está conectada.|Nada para restaurar ainda: a loja não está conectada.|Rien à restaurer pour l’instant : la boutique n’est pas connectée.|Noch nichts wiederherzustellen: Der Store ist nicht verbunden.|Belum ada yang bisa dipulihkan: toko belum terhubung.|अभी रीस्टोर करने के लिए कुछ नहीं है: स्टोर कनेक्ट नहीं है।
Could not open the link.|No se pudo abrir el enlace.|Não foi possível abrir o link.|Impossible d’ouvrir le lien.|Der Link konnte nicht geöffnet werden.|Tidak dapat membuka tautan.|लिंक नहीं खुल सका।
Coming soon|Próximamente|Em breve|Bientôt disponible|Demnächst|Segera hadir|जल्द आ रहा है
Renews automatically. Cancel any time in Google Play › Payments & subscriptions.|Se renueva automáticamente. Cancela cuando quieras en Google Play › Pagos y suscripciones.|Renovação automática. Cancele quando quiser em Google Play › Pagamentos e assinaturas.|Renouvellement automatique. Résiliez à tout moment dans Google Play › Paiements et abonnements.|Verlängert sich automatisch. Jederzeit kündbar unter Google Play › Zahlungen und Abos.|Diperpanjang otomatis. Batalkan kapan saja di Google Play › Pembayaran & langganan.|अपने-आप रिन्यू होता है। Google Play › भुगतान और सदस्यताएँ में कभी भी रद्द करें।
Terms|Términos|Termos|Conditions|Bedingungen|Ketentuan|शर्तें
Mother|Mamá|Mamãe|Maman|Mama|Bunda|माँ
No ads, more themes, unlimited memories and polished reports to bring to your check-ups.|Sin anuncios, más temas, recuerdos ilimitados e informes cuidados para llevar a tus controles.|Sem anúncios, mais temas, memórias ilimitadas e relatórios caprichados para levar às consultas.|Sans pub, plus de thèmes, des souvenirs illimités et des rapports soignés à apporter à vos consultations.|Keine Werbung, mehr Designs, unbegrenzte Erinnerungen und schöne Berichte für deine Vorsorgetermine.|Tanpa iklan, lebih banyak tema, kenangan tanpa batas, dan laporan rapi untuk dibawa saat kontrol.|कोई विज्ञापन नहीं, ज़्यादा थीम, असीमित यादें और जाँच पर ले जाने के लिए सुंदर रिपोर्ट।
No ads, ever|Sin anuncios, nunca|Sem anúncios, nunca|Jamais de pub|Nie wieder Werbung|Tanpa iklan, selamanya|कभी कोई विज्ञापन नहीं
Nothing in the way while you log|Nada te interrumpe mientras registras|Nada atrapalha enquanto você registra|Rien ne vous gêne quand vous notez|Nichts stört dich beim Eintragen|Tidak ada yang mengganggu saat mencatat|लॉग करते समय कोई रुकावट नहीं
4 premium themes|4 temas premium|4 temas premium|4 thèmes premium|4 Premium-Designs|4 tema premium|4 प्रीमियम थीम
Unlimited album|Álbum ilimitado|Álbum ilimitado|Album illimité|Unbegrenztes Album|Album tanpa batas|असीमित एल्बम
Keep every photo, beyond the 300-photo limit|Guarda todas tus fotos, más allá del límite de 300|Guarde todas as fotos, além do limite de 300|Gardez toutes vos photos, au-delà de la limite de 300|Behalte jedes Foto, auch über das Limit von 300 hinaus|Simpan semua foto, melebihi batas 300 foto|300 फ़ोटो की सीमा से आगे भी हर फ़ोटो सहेजें
Advanced reports|Informes avanzados|Relatórios avançados|Rapports avancés|Erweiterte Berichte|Laporan lanjutan|एडवांस्ड रिपोर्ट
Whole-pregnancy trends and a PDF for check-ups|Tendencias de todo el embarazo y un PDF para tus controles|Tendências da gravidez inteira e um PDF para as consultas|Tendances de toute la grossesse et un PDF pour vos consultations|Verläufe der ganzen Schwangerschaft und ein PDF für die Vorsorge|Tren sepanjang kehamilan dan PDF untuk kontrol|पूरी प्रेग्नेंसी के रुझान और जाँच के लिए PDF
Extra privacy|Más privacidad|Mais privacidade|Confidentialité renforcée|Mehr Privatsphäre|Privasi ekstra|अतिरिक्त गोपनीयता
App lock and password-protected backups|Bloqueo de la app y copias de seguridad con contraseña|Bloqueio do app e backups protegidos por senha|Verrouillage de l’app et sauvegardes protégées par mot de passe|App-Sperre und passwortgeschützte Backups|Kunci aplikasi dan cadangan yang dilindungi kata sandi|ऐप लॉक और पासवर्ड से सुरक्षित बैकअप
Kick counter, contraction timer, blood pressure, warning signs and health articles are always free.|El contador de patadas, el cronómetro de contracciones, la presión arterial, las señales de alerta y los artículos de salud siempre son gratis.|Contador de chutes, cronômetro de contrações, pressão arterial, sinais de alerta e artigos de saúde são sempre gratuitos.|Le compteur de mouvements, le chronomètre des contractions, la tension artérielle, les signes d’alerte et les articles santé restent toujours gratuits.|Trittzähler, Wehentimer, Blutdruck, Warnzeichen und Gesundheitsartikel sind immer kostenlos.|Penghitung gerakan, pengukur kontraksi, tekanan darah, tanda bahaya, dan artikel kesehatan selalu gratis.|शिशु की हलचल गिनना, संकुचन टाइमर, रक्तचाप, चेतावनी के संकेत और स्वास्थ्य लेख हमेशा मुफ़्त हैं।
Yearly|Anual|Anual|Annuel|Jährlich|Tahunan|सालाना
Monthly|Mensual|Mensal|Mensuel|Monatlich|Bulanan|मासिक
Lifetime|De por vida|Vitalício|À vie|Lebenslang|Seumur hidup|आजीवन
12 months, billed yearly|12 meses, con cobro anual|12 meses, cobrança anual|12 mois, facturé chaque année|12 Monate, jährliche Abrechnung|12 bulan, ditagih tahunan|12 महीने, सालाना बिलिंग
Flexible, cancel any time|Flexible, cancela cuando quieras|Flexível, cancele quando quiser|Flexible, résiliable à tout moment|Flexibel, jederzeit kündbar|Fleksibel, batalkan kapan saja|लचीला, कभी भी रद्द करें
Pay once, keep it forever|Paga una vez, tenlo para siempre|Pague uma vez, use para sempre|Payez une fois, pour toujours|Einmal zahlen, für immer behalten|Bayar sekali, milik selamanya|एक बार भुगतान, हमेशा के लिए
Soon|Pronto|Em breve|Bientôt|Bald|Segera|जल्द
Unavailable|No disponible|Indisponível|Indisponible|Nicht verfügbar|Tidak tersedia|उपलब्ध नहीं
Most popular|Más popular|Mais popular|Le plus choisi|Am beliebtesten|Paling populer|सबसे लोकप्रिय
The yearly plan is planned to include a 7-day free trial. Google Play reminds you before any charge.|Está previsto que el plan anual incluya 7 días de prueba gratis. Google Play te avisará antes de cualquier cobro.|O plano anual deve incluir 7 dias de teste grátis. O Google Play avisa você antes de qualquer cobrança.|L’abonnement annuel devrait inclure un essai gratuit de 7 jours. Google Play vous prévient avant tout prélèvement.|Für das Jahresabo ist ein 7-tägiger kostenloser Test geplant. Google Play erinnert dich vor jeder Abbuchung.|Paket tahunan direncanakan mencakup uji coba gratis 7 hari. Google Play akan mengingatkan sebelum ada tagihan.|सालाना प्लान में 7 दिन का मुफ़्त ट्रायल शामिल करने की योजना है। कोई भी शुल्क लगने से पहले Google Play आपको याद दिलाता है।
One-time payment, no renewal.|Pago único, sin renovación.|Pagamento único, sem renovação.|Paiement unique, sans renouvellement.|Einmalzahlung, keine Verlängerung.|Pembayaran sekali, tanpa perpanjangan.|एक बार का भुगतान, कोई रिन्यूअल नहीं।
No free trial for this plan.|Este plan no incluye prueba gratis.|Este plano não tem teste grátis.|Pas d’essai gratuit pour cette formule.|Kein kostenloser Test für diesen Tarif.|Paket ini tidak memiliki uji coba gratis.|इस प्लान में मुफ़्त ट्रायल नहीं है।
Estimated fetal weight|Peso fetal estimado|Peso fetal estimado|Poids fœtal estimé|Geschätztes Kindsgewicht|Perkiraan berat janin|शिशु का अनुमानित वज़न
From scan measurements|A partir de las medidas de la ecografía|A partir das medidas do ultrassom|D’après les mesures de l’échographie|Aus den Ultraschallmaßen|Dari ukuran hasil USG|स्कैन के माप से
Time of day|Hora del día|Hora do dia|Moment de la journée|Tageszeit|Waktu dalam sehari|दिन का समय
Trend|Tendencia|Tendência|Tendance|Verlauf|Tren|रुझान
For reference only, not medical advice.|Solo como referencia, no es consejo médico.|Apenas para referência, não é orientação médica.|À titre indicatif uniquement, ne remplace pas un avis médical.|Nur zur Orientierung, keine medizinische Beratung.|Hanya sebagai referensi, bukan saran medis.|केवल जानकारी के लिए, यह चिकित्सीय सलाह नहीं है।
Optional|Opcional|Opcional|Facultatif|Optional|Opsional|वैकल्पिक
Copy the measurements from your scan report to see the Hadlock (1985) weight estimate.|Copia las medidas de tu informe de ecografía para ver la estimación de peso de Hadlock (1985).|Copie as medidas do laudo do ultrassom para ver a estimativa de peso de Hadlock (1985).|Recopiez les mesures de votre compte rendu d’échographie pour voir l’estimation de poids de Hadlock (1985).|Übertrage die Maße aus deinem Ultraschallbefund, um die Gewichtsschätzung nach Hadlock (1985) zu sehen.|Salin ukuran dari laporan USG Bunda untuk melihat perkiraan berat menurut Hadlock (1985).|Hadlock (1985) से वज़न का अनुमान देखने के लिए अपनी स्कैन रिपोर्ट से माप भरें।
Report measurements|Medidas del informe|Medidas do laudo|Mesures du compte rendu|Maße aus dem Befund|Ukuran di laporan|रिपोर्ट के माप
Head circumference (HC)|Circunferencia cefálica (HC)|Circunferência cefálica (HC)|Périmètre crânien (HC)|Kopfumfang (HC)|Lingkar kepala (HC)|सिर की परिधि (HC)
Abdominal circumference (AC)|Circunferencia abdominal (AC)|Circunferência abdominal (AC)|Périmètre abdominal (AC)|Bauchumfang (AC)|Lingkar perut (AC)|पेट की परिधि (AC)
Femur length (FL)|Longitud del fémur (FL)|Comprimento do fêmur (FL)|Longueur fémorale (FL)|Oberschenkelknochenlänge (FL)|Panjang tulang paha (FL)|जांघ की हड्डी की लंबाई (FL)
Biparietal diameter (BPD)|Diámetro biparietal (BPD)|Diâmetro biparietal (BPD)|Diamètre bipariétal (BPD)|Biparietaler Durchmesser (BPD)|Diameter biparietal (BPD)|बाइपेराइटल व्यास (BPD)
HC, AC and FL are all needed and must be valid. Check the mm or cm unit.|Se necesitan HC, AC y FL, y deben ser válidos. Revisa la unidad mm o cm.|HC, AC e FL são obrigatórios e precisam ser válidos. Confira a unidade mm ou cm.|HC, AC et FL sont tous nécessaires et doivent être valides. Vérifiez l’unité mm ou cm.|HC, AC und FL werden alle benötigt und müssen gültig sein. Prüfe die Einheit mm oder cm.|HC, AC, dan FL wajib diisi dan harus valid. Periksa satuan mm atau cm.|HC, AC और FL तीनों ज़रूरी हैं और सही होने चाहिए। mm या cm इकाई जाँच लें।
Enter HC, AC and FL to see the estimate. BPD enables the four-measurement formula.|Ingresa HC, AC y FL para ver la estimación. Con BPD se usa la fórmula de cuatro medidas.|Informe HC, AC e FL para ver a estimativa. Com o BPD, é usada a fórmula de quatro medidas.|Saisissez HC, AC et FL pour voir l’estimation. Avec le BPD, la formule à quatre mesures est utilisée.|Gib HC, AC und FL ein, um die Schätzung zu sehen. Mit BPD wird die Formel mit vier Maßen genutzt.|Masukkan HC, AC, dan FL untuk melihat perkiraan. Dengan BPD, rumus empat ukuran digunakan.|अनुमान देखने के लिए HC, AC और FL भरें। BPD भरने पर चार-माप वाला फ़ॉर्मूला इस्तेमाल होता है।
Ultrasound estimates carry error. The result does not say whether growth is fast or slow; ask your clinician about your scan.|Las estimaciones por ecografía tienen margen de error. El resultado no indica si el crecimiento es rápido o lento; consulta tu ecografía con tu profesional de salud.|Estimativas por ultrassom têm margem de erro. O resultado não indica se o crescimento está rápido ou lento; converse com seu médico sobre o seu exame.|Les estimations échographiques comportent une marge d’erreur. Le résultat n’indique pas si la croissance est rapide ou lente ; parlez de votre échographie à votre professionnel de santé.|Ultraschallschätzungen sind ungenau. Das Ergebnis sagt nicht, ob das Wachstum schnell oder langsam ist; frag deine Ärztin, deinen Arzt oder deine Hebamme nach deinem Befund.|Perkiraan dari USG memiliki margin kesalahan. Hasilnya tidak menunjukkan apakah pertumbuhan cepat atau lambat; tanyakan hasil USG Bunda kepada dokter atau bidan.|अल्ट्रासाउंड के अनुमान में त्रुटि हो सकती है। परिणाम यह नहीं बताता कि बढ़त तेज़ है या धीमी; अपने स्कैन के बारे में अपने डॉक्टर से पूछें।
BMI under 18.5|BMI menor de 18,5|BMI abaixo de 18,5|BMI inférieur à 18,5|BMI unter 18,5|BMI di bawah 18,5|BMI 18.5 से कम
BMI 18.5–24.9|BMI 18,5–24,9|BMI 18,5–24,9|BMI 18,5–24,9|BMI 18,5–24,9|BMI 18,5–24,9|BMI 18.5–24.9
BMI 25.0–29.9|BMI 25,0–29,9|BMI 25,0–29,9|BMI 25,0–29,9|BMI 25,0–29,9|BMI 25,0–29,9|BMI 25.0–29.9
BMI 30 or more|BMI de 30 o más|BMI 30 ou mais|BMI de 30 ou plus|BMI 30 oder mehr|BMI 30 atau lebih|BMI 30 या उससे अधिक
Reference weight gain (IOM 2009)|Aumento de peso de referencia (IOM 2009)|Ganho de peso de referência (IOM 2009)|Prise de poids de référence (IOM 2009)|Gewichtszunahme als Richtwert (IOM 2009)|Acuan kenaikan berat badan (IOM 2009)|संदर्भ वज़न वृद्धि (IOM 2009)
Add your height and pre-pregnancy weight|Agrega tu estatura y tu peso antes del embarazo|Adicione sua altura e seu peso antes da gravidez|Ajoutez votre taille et votre poids avant la grossesse|Gib deine Größe und dein Gewicht vor der Schwangerschaft ein|Tambahkan tinggi badan dan berat badan sebelum hamil|अपनी लंबाई और प्रेग्नेंसी से पहले का वज़न जोड़ें
Total gain over the pregnancy (singleton)|Aumento total durante el embarazo (de un solo bebé)|Ganho total na gravidez (de um bebê)|Prise totale pendant la grossesse (grossesse unique)|Gesamtzunahme in der Schwangerschaft (Einling)|Total kenaikan selama kehamilan (janin tunggal)|पूरी प्रेग्नेंसी में कुल वृद्धि (एक शिशु)
General IOM guidance for singleton pregnancies; twins, health conditions or teen pregnancy need a target set by your clinician.|Guía general del IOM para embarazos de un solo bebé; en embarazos de gemelos, con problemas de salud o adolescentes, tu profesional de salud debe fijar la meta.|Orientação geral do IOM para gravidez de um bebê; gêmeos, problemas de saúde ou gravidez na adolescência precisam de uma meta definida pelo seu médico.|Repères généraux de l’IOM pour les grossesses uniques ; en cas de jumeaux, de problème de santé ou de grossesse à l’adolescence, l’objectif doit être fixé par votre professionnel de santé.|Allgemeine IOM-Empfehlung für Einlingsschwangerschaften; bei Zwillingen, Vorerkrankungen oder Schwangerschaft im Teenageralter sollte das Ziel ärztlich festgelegt werden.|Panduan umum IOM untuk kehamilan janin tunggal; kehamilan kembar, kondisi kesehatan tertentu, atau kehamilan remaja perlu target yang ditetapkan dokter atau bidan.|एक शिशु वाली प्रेग्नेंसी के लिए IOM का सामान्य मार्गदर्शन; जुड़वाँ, किसी स्वास्थ्य समस्या या किशोरावस्था की प्रेग्नेंसी में लक्ष्य आपके डॉक्टर तय करेंगे।
Before pregnancy|Antes del embarazo|Antes da gravidez|Avant la grossesse|Vor der Schwangerschaft|Sebelum hamil|प्रेग्नेंसी से पहले
Used for BMI and the reference weight gain|Se usa para el BMI y el aumento de peso de referencia|Usado para o BMI e o ganho de peso de referência|Sert au calcul du BMI et de la prise de poids de référence|Wird für den BMI und die Richtwert-Gewichtszunahme verwendet|Digunakan untuk BMI dan acuan kenaikan berat badan|BMI और संदर्भ वज़न वृद्धि के लिए इस्तेमाल होता है
Height|Estatura|Altura|Taille|Größe|Tinggi badan|लंबाई
Pre-pregnancy weight|Peso antes del embarazo|Peso antes da gravidez|Poids avant la grossesse|Gewicht vor der Schwangerschaft|Berat sebelum hamil|प्रेग्नेंसी से पहले का वज़न
When you logged movements|Cuándo registraste movimientos|Quando você registrou movimentos|Quand vous avez noté des mouvements|Wann du Bewegungen eingetragen hast|Waktu Bunda mencatat gerakan|आपने हलचल कब दर्ज की
No data yet|Aún no hay datos|Ainda sem dados|Pas encore de données|Noch keine Daten|Belum ada data|अभी कोई डेटा नहीं
Save a few sessions to see the time pattern.|Guarda algunas sesiones para ver el patrón horario.|Salve algumas sessões para ver o padrão de horários.|Enregistrez quelques séances pour voir la répartition horaire.|Speichere ein paar Zählungen, um das Tagesmuster zu sehen.|Simpan beberapa sesi untuk melihat pola waktunya.|समय का पैटर्न देखने के लिए कुछ सेशन सहेजें।
It shows when you counted and does not assess your baby’s wellbeing.|Muestra cuándo contaste y no evalúa el bienestar de tu bebé.|Mostra quando você contou e não avalia o bem-estar do seu bebê.|Cela montre quand vous avez compté et n’évalue pas le bien-être de votre bébé.|Zeigt, wann du gezählt hast, und bewertet nicht das Wohlbefinden deines Babys.|Ini menunjukkan kapan Bunda menghitung dan tidak menilai kondisi bayi.|यह बताता है कि आपने कब गिनती की, यह आपके शिशु की सेहत का आकलन नहीं करता।
Last 60 minutes|Últimos 60 minutos|Últimos 60 minutos|60 dernières minutes|Letzte 60 Minuten|60 menit terakhir|पिछले 60 मिनट
Count|Cantidad|Quantidade|Nombre|Anzahl|Jumlah|गिनती
Avg duration|Duración prom.|Duração média|Durée moy.|Ø Dauer|Rata-rata durasi|औसत अवधि
Avg interval|Intervalo prom.|Intervalo médio|Intervalle moy.|Ø Abstand|Rata-rata jarak|औसत अंतराल
s|s|s|s|s|dtk|से.
Start-to-start interval (minutes)|Intervalo de inicio a inicio (minutos)|Intervalo de início a início (minutos)|Intervalle de début à début (minutes)|Abstand von Beginn zu Beginn (Minuten)|Jarak dari awal ke awal (menit)|शुरुआत से शुरुआत तक अंतराल (मिनट)
Figures only summarise the times you recorded.|Las cifras solo resumen los tiempos que registraste.|Os números apenas resumem os tempos que você registrou.|Ces chiffres résument seulement les temps que vous avez notés.|Die Werte fassen nur die von dir erfassten Zeiten zusammen.|Angka ini hanya merangkum waktu yang Bunda catat.|ये आँकड़े केवल आपके दर्ज किए गए समय का सारांश हैं।
This is a test notification. Your reminders will look like this.|Esta es una notificación de prueba. Tus recordatorios se verán así.|Esta é uma notificação de teste. Seus lembretes ficarão assim.|Ceci est une notification de test. Vos rappels ressembleront à ceci.|Dies ist eine Testbenachrichtigung. So sehen deine Erinnerungen aus.|Ini notifikasi uji. Pengingat Anda akan terlihat seperti ini.|यह एक परीक्षण सूचना है। आपके रिमाइंडर ऐसे दिखेंगे।
Test notification sent.|Notificación de prueba enviada.|Notificação de teste enviada.|Notification de test envoyée.|Testbenachrichtigung gesendet.|Notifikasi uji terkirim.|परीक्षण सूचना भेजी गई।
Could not send. Turn on notification access.|No se pudo enviar. Activa el acceso a notificaciones.|Não foi possível enviar. Ative o acesso às notificações.|Envoi impossible. Autorisez les notifications.|Senden nicht möglich. Erlaube Benachrichtigungen.|Tidak dapat mengirim. Aktifkan akses notifikasi.|भेजा नहीं जा सका। सूचना की अनुमति चालू करें।
Notifications are allowed on this device.|Las notificaciones están permitidas en este dispositivo.|As notificações estão permitidas neste dispositivo.|Les notifications sont autorisées sur cet appareil.|Benachrichtigungen sind auf diesem Gerät erlaubt.|Notifikasi diizinkan di perangkat ini.|इस डिवाइस पर सूचनाओं की अनुमति है।
Send a test|Enviar prueba|Enviar teste|Envoyer un test|Test senden|Kirim uji|परीक्षण भेजें
Sound & style|Sonido y estilo|Som e estilo|Son et style|Ton & Stil|Suara & gaya|ध्वनि और शैली
From|Desde|De|De|Von|Dari|से
Until|Hasta|Até|À|Bis|Sampai|तक
Remind every|Recordar cada|Lembrar a cada|Rappeler toutes les|Erinnern alle|Ingatkan setiap|हर बार याद दिलाएँ
Daily prompt|Aviso diario|Lembrete diário|Rappel quotidien|Tägliche Erinnerung|Pengingat harian|रोज़ का रिमाइंडर
Drink water|Beber agua|Beber água|Boire de l'eau|Wasser trinken|Minum air|पानी पिएँ
Gentle reminders to stay hydrated through the day.|Recordatorios suaves para hidratarte durante el día.|Lembretes suaves para se hidratar ao longo do dia.|De doux rappels pour bien vous hydrater dans la journée.|Sanfte Erinnerungen, über den Tag genug zu trinken.|Pengingat lembut agar tetap terhidrasi sepanjang hari.|दिन भर पानी पीते रहने के लिए हल्के रिमाइंडर।
Baby journey|Camino del bebé|Jornada do bebê|Parcours de bébé|Babys Weg|Perjalanan bayi|शिशु की यात्रा
New week|Nueva semana|Nova semana|Nouvelle semaine|Neue Woche|Minggu baru|नया सप्ताह
A note each time your baby turns another week old.|Un aviso cada vez que tu bebé cumple una semana más.|Um aviso sempre que seu bebê completa mais uma semana.|Un message chaque fois que bébé a une semaine de plus.|Ein Hinweis, wenn dein Baby wieder eine Woche älter ist.|Kabar setiap kali bayi bertambah satu minggu.|हर बार जब शिशु एक सप्ताह और बड़ा हो।
A note when a new pregnancy week begins and what has changed.|Un aviso cuando empieza una nueva semana de embarazo y lo que ha cambiado.|Um aviso quando começa uma nova semana de gestação e o que mudou.|Un message au début de chaque semaine de grossesse, avec ce qui a changé.|Ein Hinweis, wenn eine neue Schwangerschaftswoche beginnt und was sich verändert hat.|Kabar saat minggu kehamilan baru dimulai dan apa yang berubah.|जब गर्भावस्था का नया सप्ताह शुरू हो और क्या बदला है।
Kick count|Conteo de movimientos|Contagem de movimentos|Mouvements du bébé|Kindsbewegungen|Hitung gerakan|हलचल गिनना
A daily reminder to take time to notice your baby's movements.|Un recordatorio diario para dedicar tiempo a notar los movimientos de tu bebé.|Um lembrete diário para reservar um tempo e perceber os movimentos do bebê.|Un rappel quotidien pour prendre le temps de sentir les mouvements de bébé.|Eine tägliche Erinnerung, dir Zeit für die Bewegungen deines Babys zu nehmen.|Pengingat harian untuk meluangkan waktu merasakan gerakan bayi.|शिशु की हलचल महसूस करने के लिए रोज़ समय निकालने का रिमाइंडर।
Reminder time|Hora del recordatorio|Horário do lembrete|Heure du rappel|Uhrzeit der Erinnerung|Waktu pengingat|रिमाइंडर का समय
Visits & care|Citas y cuidados|Consultas e cuidados|Rendez-vous et soins|Termine & Pflege|Kunjungan & perawatan|जाँच और देखभाल
Before each visit, at the time you chose.|Antes de cada consulta, a la hora que elegiste.|Antes de cada consulta, no horário que você escolheu.|Avant chaque consultation, au moment choisi.|Vor jedem Termin, zur gewählten Zeit.|Sebelum setiap kunjungan, pada waktu yang Anda pilih.|हर जाँच से पहले, आपके चुने समय पर।
Vitamins, medication and habits you set in My routines.|Vitaminas, medicamentos y hábitos que configuraste en Mis rutinas.|Vitaminas, medicamentos e hábitos definidos em Minhas rotinas.|Vitamines, médicaments et habitudes définis dans Mes routines.|Vitamine, Medikamente und Gewohnheiten aus Meine Routinen.|Vitamin, obat, dan kebiasaan yang Anda atur di Rutinitas saya.|मेरी दिनचर्या में सेट विटामिन, दवाएँ और आदतें।
Your baby is one week older. Capture this week's moments!|Tu bebé tiene una semana más. ¡Guarda los momentos de esta semana!|Seu bebê está uma semana mais velho. Registre os momentos desta semana!|Bébé a une semaine de plus. Gardez les moments de cette semaine !|Dein Baby ist eine Woche älter. Halte die Momente dieser Woche fest!|Bayi Anda bertambah satu minggu. Abadikan momen minggu ini!|आपका शिशु एक सप्ताह और बड़ा हो गया। इस सप्ताह के पल सहेजें!
A new pregnancy week has begun. See how your baby is growing!|Ha empezado una nueva semana de embarazo. ¡Mira cómo crece tu bebé!|Começou uma nova semana de gestação. Veja como seu bebê está crescendo!|Une nouvelle semaine de grossesse commence. Découvrez comment bébé grandit !|Eine neue Schwangerschaftswoche hat begonnen. Sieh, wie dein Baby wächst!|Minggu kehamilan baru telah dimulai. Lihat perkembangan bayi Anda!|गर्भावस्था का नया सप्ताह शुरू हुआ। देखें शिशु कैसे बढ़ रहा है!
Time for a kick count. Lie on your side and notice your baby's movements.|Hora de contar movimientos. Túmbate de lado y presta atención a tu bebé.|Hora de contar os movimentos. Deite-se de lado e observe seu bebê.|C'est l'heure de compter les mouvements. Allongez-vous sur le côté et soyez attentive à bébé.|Zeit, die Bewegungen zu zählen. Leg dich auf die Seite und achte auf dein Baby.|Waktunya menghitung gerakan. Berbaring miring dan rasakan gerakan bayi.|हलचल गिनने का समय। करवट लेकर लेटें और शिशु की हलचल महसूस करें।
Time for a glass of water.|Hora de tomar un vaso de agua.|Hora de um copo de água.|C'est l'heure d'un verre d'eau.|Zeit für ein Glas Wasser.|Waktunya minum segelas air.|एक गिलास पानी पीने का समय।
Daily kick count reminder|Recordatorio diario de movimientos|Lembrete diário de movimentos|Rappel quotidien des mouvements|Tägliche Erinnerung an Kindsbewegungen|Pengingat harian hitung gerakan|हलचल गिनने का रोज़ का रिमाइंडर
Water reminders|Recordatorios de agua|Lembretes de água|Rappels d'hydratation|Trink-Erinnerungen|Pengingat minum air|पानी के रिमाइंडर
Tell me when a new week starts|Avísame cuando empiece una nueva semana|Avise quando começar uma nova semana|Me prévenir au début d'une nouvelle semaine|Bei neuer Woche benachrichtigen|Beri tahu saat minggu baru dimulai|नया सप्ताह शुरू होने पर बताएँ
From week 28|Desde la semana 28|A partir da semana 28|À partir de la semaine 28|Ab Woche 28|Mulai minggu ke-28|सप्ताह 28 से
Could not save. Try again.|No se pudo guardar. Inténtalo de nuevo.|Não foi possível salvar. Tente novamente.|Enregistrement impossible. Réessayez.|Speichern fehlgeschlagen. Versuche es erneut.|Tidak dapat menyimpan. Coba lagi.|सहेजा नहीं जा सका। फिर कोशिश करें।
Reminder turned off.|Recordatorio desactivado.|Lembrete desativado.|Rappel désactivé.|Erinnerung ausgeschaltet.|Pengingat dimatikan.|रिमाइंडर बंद किया गया।
Reminder turned on.|Recordatorio activado.|Lembrete ativado.|Rappel activé.|Erinnerung eingeschaltet.|Pengingat diaktifkan.|रिमाइंडर चालू किया गया।
Saved. Turn on notification access to get reminders.|Guardado. Activa las notificaciones para recibir recordatorios.|Salvo. Ative as notificações para receber lembretes.|Enregistré. Autorisez les notifications pour recevoir les rappels.|Gespeichert. Erlaube Benachrichtigungen, um Erinnerungen zu erhalten.|Tersimpan. Aktifkan akses notifikasi untuk menerima pengingat.|सहेजा गया। रिमाइंडर पाने के लिए सूचना की अनुमति चालू करें।
Customize|Personalizar|Personalizar|Personnaliser|Anpassen|Sesuaikan|बदलें
No reminders on|Ningún recordatorio activo|Nenhum lembrete ativo|Aucun rappel activé|Keine Erinnerungen aktiv|Belum ada pengingat aktif|कोई रिमाइंडर चालू नहीं
New|Nuevo|Novo|Nouveau|Neu|Baru|नया
Remind you to count every day?|¿Te recordamos contar cada día?|Lembrar você de contar todos os dias?|Vous rappeler de compter chaque jour ?|Täglich ans Zählen erinnern?|Ingatkan untuk menghitung setiap hari?|रोज़ गिनने के लिए याद दिलाएँ?
Remind you to drink water?|¿Te recordamos beber agua?|Lembrar você de beber água?|Vous rappeler de boire de l'eau ?|Ans Trinken erinnern?|Ingatkan untuk minum air?|पानी पीने के लिए याद दिलाएँ?
Tell you when a new week starts?|¿Te avisamos cuando empiece una nueva semana?|Avisar quando começar uma nova semana?|Vous prévenir au début d'une nouvelle semaine ?|Bei neuer Woche benachrichtigen?|Beri tahu saat minggu baru dimulai?|नया सप्ताह शुरू होने पर बताएँ?
You can change the time or turn it off anytime.|Puedes cambiar la hora o desactivarlo cuando quieras.|Você pode mudar o horário ou desativar quando quiser.|Vous pouvez changer l'heure ou le désactiver à tout moment.|Du kannst die Zeit jederzeit ändern oder es ausschalten.|Anda bisa mengubah waktu atau mematikannya kapan saja.|आप कभी भी समय बदल सकती हैं या इसे बंद कर सकती हैं।
Turn on|Activar|Ativar|Activer|Einschalten|Aktifkan|चालू करें
''';

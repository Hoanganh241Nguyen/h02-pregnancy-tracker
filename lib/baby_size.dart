/// Educational comparisons. Lengths follow the NHS Best Start in Life
/// week-by-week guide (head to bottom until week 19, head to heel from
/// week 20). The produce is chosen so that its natural size really matches:
///  * weeks 4–19 compare length with the produce's longest dimension;
///  * weeks 20–40 compare estimated weight (Hadlock 1991, 50th percentile),
///    because no common fruit is 25–51 cm long while a curled-up baby and a
///    fruit of the same weight have about the same bulk.
/// [produceRanges] records the typical natural range of each produce item and
/// a test keeps every week inside it. No value is a personal measurement.
/// Weeks 0–3 and 41–42 intentionally have no numerical estimates here.
class BabySize {
  final int week;
  final double? lengthCm;
  final String vi, en, imageKey;

  /// Estimated weight in grams; set from week 20, where it is the basis of
  /// the comparison.
  final int? weightG;
  const BabySize(this.week, this.lengthCm, this.vi, this.en, this.imageKey,
      [this.weightG]);

  bool get headToHeel => week >= 20;
  bool get comparesWeight => weightG != null;
  String get nameVi => vi;
  String name(bool english) => english ? en : vi;
  String get asset => 'assets/images/baby_sizes/$imageKey.webp';
  String get reference {
    final trimester = week <= 12
        ? '1st'
        : week <= 27
            ? '2nd'
            : '3rd';
    return 'https://www.nhs.uk/best-start-in-life/pregnancy/week-by-week-guide-to-pregnancy/$trimester-trimester/week-$week/';
  }

  String length(bool english) {
    final n = lengthCm;
    if (n == null) return '—';
    final value = n < 1
        ? (n * 10).round().toString()
        : n.toStringAsFixed(n % 1 == 0 ? 0 : 1);
    return '${english ? value : value.replaceAll('.', ',')} ${n < 1 ? 'mm' : 'cm'}';
  }

  String weight(bool english) {
    final g = weightG;
    if (g == null) return '—';
    if (g < 1000) return '$g g';
    final kg = (g / 1000).toStringAsFixed(1);
    return '${english ? kg : kg.replaceAll('.', ',')} kg';
  }
}

/// Typical natural size of each produce item, as sold whole: longest
/// dimension in cm for the length weeks, whole weight in grams for the
/// weight weeks.
class ProduceRange {
  final double min, max;
  const ProduceRange(this.min, this.max);
  bool contains(num v) => v >= min && v <= max;
}

const produceLengthCm = <String, ProduceRange>{
  'sesame': ProduceRange(.2, .4),
  'pea': ProduceRange(.6, 1),
  'grape': ProduceRange(1, 2.5), // small seedless to table grapes
  'raspberry': ProduceRange(1.5, 2.5),
  'strawberry': ProduceRange(2, 4.5),
  'apricot': ProduceRange(3, 5),
  'fig': ProduceRange(4, 6.5),
  'plum': ProduceRange(4.5, 6.5),
  'peach': ProduceRange(6, 8.5),
  'apple': ProduceRange(7, 9.5),
  'tomato': ProduceRange(8, 12), // beefsteak tomato
  'avocado': ProduceRange(10, 16), // incl. large tropical varieties
  'pomegranate': ProduceRange(8, 12.5),
  'pepper': ProduceRange(10, 15),
  'mango': ProduceRange(11, 20),
};

const produceWeightG = <String, ProduceRange>{
  'sweetpotato': ProduceRange(150, 450),
  'mango': ProduceRange(300, 700),
  'lettuce': ProduceRange(400, 700), // whole romaine head
  'celery': ProduceRange(500, 1000), // whole bunch
  'cauliflower': ProduceRange(500, 1200),
  'coconut': ProduceRange(700, 1500), // mature, husked
  'squash': ProduceRange(700, 1500), // butternut
  'cabbage': ProduceRange(900, 2000),
  'pineapple': ProduceRange(900, 2500),
  'cantaloupe': ProduceRange(1000, 2500),
  'honeydew': ProduceRange(1500, 3000),
  'watermelon': ProduceRange(1500, 4000), // small / mini watermelon
  'pumpkin': ProduceRange(2500, 6000),
};

const babySizes = <int, BabySize>{
  // Length weeks: produce longest dimension ≈ baby length.
  4: BabySize(4, .2, 'Hạt mè', 'Sesame seed', 'sesame'),
  5: BabySize(5, .2, 'Hạt mè', 'Sesame seed', 'sesame'),
  6: BabySize(6, .6, 'Hạt đậu Hà Lan', 'Pea', 'pea'),
  7: BabySize(7, 1, 'Quả nho nhỏ', 'Small grape', 'grape'),
  8: BabySize(8, 1.6, 'Quả mâm xôi', 'Raspberry', 'raspberry'),
  9: BabySize(9, 2.2, 'Quả dâu tây nhỏ', 'Small strawberry', 'strawberry'),
  10: BabySize(10, 3, 'Quả mơ nhỏ', 'Small apricot', 'apricot'),
  11: BabySize(11, 4.1, 'Quả sung', 'Fig', 'fig'),
  12: BabySize(12, 5.4, 'Quả mận', 'Plum', 'plum'),
  13: BabySize(13, 7.4, 'Quả đào', 'Peach', 'peach'),
  14: BabySize(14, 8.5, 'Quả táo', 'Apple', 'apple'),
  15: BabySize(15, 10.1, 'Cà chua lớn', 'Large tomato', 'tomato'),
  16: BabySize(16, 11.6, 'Quả bơ', 'Avocado', 'avocado'),
  17: BabySize(17, 12, 'Quả lựu', 'Pomegranate', 'pomegranate'),
  18: BabySize(18, 14.2, 'Ớt chuông', 'Bell pepper', 'pepper'),
  19: BabySize(19, 15.3, 'Quả xoài', 'Mango', 'mango'),
  // Weight weeks: produce whole weight ≈ estimated baby weight.
  20: BabySize(20, 25.6, 'Khoai lang', 'Sweet potato', 'sweetpotato', 331),
  21: BabySize(21, 26.7, 'Quả xoài lớn', 'Large mango', 'mango', 399),
  22: BabySize(22, 27.8, 'Xà lách romaine', 'Romaine lettuce', 'lettuce', 478),
  23: BabySize(23, 28.9, 'Bó cần tây', 'Celery bunch', 'celery', 568),
  24: BabySize(24, 30, 'Súp lơ trắng', 'Cauliflower', 'cauliflower', 670),
  25: BabySize(25, 34.6, 'Quả dừa', 'Coconut', 'coconut', 785),
  26: BabySize(26, 35.6, 'Bí hồ lô', 'Butternut squash', 'squash', 913),
  27: BabySize(27, 36.6, 'Bắp cải', 'Cabbage', 'cabbage', 1055),
  28: BabySize(28, 37.6, 'Quả dứa', 'Pineapple', 'pineapple', 1210),
  29: BabySize(29, 38.6, 'Dưa lưới', 'Cantaloupe', 'cantaloupe', 1379),
  30: BabySize(30, 39.9, 'Dưa mật', 'Honeydew melon', 'honeydew', 1559),
  31: BabySize(31, 41.1, 'Dưa hấu nhỏ', 'Small watermelon', 'watermelon', 1751),
  32: BabySize(
      32, 42.4, 'Dưa lưới lớn', 'Large cantaloupe', 'cantaloupe', 1953),
  33: BabySize(33, 43.7, 'Dưa mật', 'Honeydew melon', 'honeydew', 2162),
  34: BabySize(34, 45, 'Dưa mật lớn', 'Large honeydew', 'honeydew', 2377),
  35: BabySize(35, 46.2, 'Dưa hấu nhỏ', 'Small watermelon', 'watermelon', 2595),
  36: BabySize(36, 47.4, 'Quả bí đỏ', 'Pumpkin', 'pumpkin', 2813),
  37: BabySize(37, 48.6, 'Dưa hấu nhỏ', 'Small watermelon', 'watermelon', 3028),
  38: BabySize(38, 49.8, 'Quả bí đỏ', 'Pumpkin', 'pumpkin', 3236),
  39: BabySize(39, 50.7, 'Dưa hấu nhỏ', 'Small watermelon', 'watermelon', 3435),
  40: BabySize(40, 51.2, 'Quả bí đỏ', 'Pumpkin', 'pumpkin', 3619),
  41: BabySize(
      41, null, 'Quả bí đỏ hoặc dưa hấu', 'Pumpkin or watermelon', 'pumpkin'),
};

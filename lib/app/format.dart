/// Formatting of amounts (in the account's currency) and dates (in the app's
/// language). [AppFormat] holds both; [AppState] keeps it up to date.
library;

import 'currency.dart';

abstract final class AppFormat {
  /// Language code of the interface: 'fr' or 'en'.
  static String lang = 'fr';
  static Currency currency = Currencies.xof;

  static bool get fr => lang == 'fr';
}

/// Amounts are kept as whole numbers of thousandths of the currency unit, so
/// sums are exact for every currency (FCFA: no decimals; euro: 2; dinar: 3).
abstract final class Money {
  static const scale = 1000;

  /// 12.5 → 12500.
  static int fromMajor(num major) => (major * scale).round();

  /// 12500 → 12.5; whole values come back as int (Firestore keeps ints for FCFA).
  static num toMajor(int minor) => minor % scale == 0 ? minor ~/ scale : minor / scale;

  /// [major] units of the current currency's everyday magnitude ([Currency.pivot]).
  /// `Money.pivot(5)` is 5 000 FCFA or 5 €.
  static int pivot(num times) => fromMajor(times * AppFormat.currency.pivot);

  /// Rounds [v] to a multiple of [step] (stored units), never to zero step.
  static int round(num v, int step) => step <= 0 ? v.round() : (v / step).round() * step;
  static int ceil(num v, int step) => step <= 0 ? v.ceil() : (v / step).ceil() * step;

  /// Smallest amount the currency can write (1 FCFA, 0,01 €).
  static int get smallest => scale ~/ _pow10(AppFormat.currency.decimals);
}

int _pow10(int n) {
  var r = 1;
  for (var i = 0; i < n; i++) {
    r *= 10;
  }
  return r;
}

const _nbsp = '\u00A0';
const minus = '−';

String get _group => AppFormat.fr ? _nbsp : ',';
String get decimalSeparator => AppFormat.fr ? ',' : '.';

String _groupDigits(String digits) {
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(_group);
    buf.write(digits[i]);
  }
  return buf.toString();
}

/// 351000000 → "351 000" (no sign, no currency). Decimals only when there are
/// some: "12,50" but "12".
String fmt(num value) {
  final decimals = AppFormat.currency.decimals;
  final unit = Money.scale ~/ _pow10(decimals);
  final v = (value.abs() / unit).round();
  final p = _pow10(decimals);
  final whole = _groupDigits((v ~/ p).toString());
  final frac = v % p;
  if (decimals == 0 || frac == 0) return whole;
  return '$whole$decimalSeparator${frac.toString().padLeft(decimals, '0')}';
}

/// Signed amount: "+650 000" / "−351 000".
String fmtSigned(num value) => value == 0 ? '0' : (value < 0 ? minus : '+') + fmt(value);

/// Places the currency symbol around an already formatted number:
/// "12 500 FCFA", "12,50 €", "$12.50", "−$3".
String withUnit(String number) {
  final c = AppFormat.currency;
  if (AppFormat.fr || !c.prefixEn) return '$number$_nbsp${c.symbol}';
  final signed = number.startsWith(minus) || number.startsWith('+');
  return signed ? '${number[0]}${c.symbol}${number.substring(1)}' : '${c.symbol}$number';
}

/// "12 500 FCFA" / "$12.50".
String money(num value) => withUnit(fmt(value));

/// "−12 500 FCFA" / "−$12.50".
String moneySigned(num value) => withUnit(fmtSigned(value));

/// Short chart label: 351 000 FCFA → "351 k", 1 260 000 → "1,3 M".
String fmtShort(num value) {
  final v = value / Money.scale;
  String one(double x) {
    final s = x.toStringAsFixed(1).replaceAll('.', decimalSeparator);
    return s.endsWith('${decimalSeparator}0') ? s.substring(0, s.length - 2) : s;
  }

  if (v >= 1000000) return '${one(v / 1000000)}${_nbsp}M';
  if (v >= 1000) return '${(v / 1000).round()}${_nbsp}k';
  return fmt(value);
}

/// "45 %" in French, "45%" in English.
String pct(num ratio) => AppFormat.fr ? '${(ratio * 100).round()}$_nbsp%' : '${(ratio * 100).round()}%';

/// Parses a typed amount ("150 000", "12,50", "12.5") into stored units.
/// Null when empty, invalid or with more decimals than the currency has.
int? parseAmount(String s) {
  final cleaned = s.replaceAll(RegExp(r'[\s  ]'), '').replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  if (!RegExp(r'^\d+(\.\d*)?$').hasMatch(cleaned)) {
    // Grouping commas typed in English ("150,000").
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (AppFormat.currency.decimals == 0 && digits.isNotEmpty) return Money.fromMajor(int.parse(digits));
    return null;
  }
  final parts = cleaned.split('.');
  if (parts.length == 2 && parts[1].length > AppFormat.currency.decimals) {
    // "150.000" in a currency without decimals is a grouped thousand.
    if (AppFormat.currency.decimals == 0 && parts[1].length == 3) return Money.fromMajor(int.parse(parts.join()));
    return null;
  }
  return Money.fromMajor(double.parse(cleaned.endsWith('.') ? '${cleaned}0' : cleaned));
}

// ---- Dates ---------------------------------------------------------------

const _monthNamesFr = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
const _monthNamesEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const _monthShortFr = ['Janv.', 'Févr.', 'Mars', 'Avr.', 'Mai', 'Juin', 'Juil.', 'Août', 'Sept.', 'Oct.', 'Nov.', 'Déc.'];
const _monthShortEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _monthAbbrFr = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
const _dayNamesFr = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
const _dayNamesEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _dayShortFr = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
const _dayShortEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Full month name, lower case in French ("novembre"), capitalised in English.
List<String> get monthNames => AppFormat.fr ? _monthNamesFr : _monthNamesEn;

/// Chart label ("Nov." / "Nov").
List<String> get monthShort => AppFormat.fr ? _monthShortFr : _monthShortEn;

/// Abbreviation inside a sentence ("nov." / "Nov").
List<String> get monthAbbr => AppFormat.fr ? _monthAbbrFr : _monthShortEn;
List<String> get dayNames => AppFormat.fr ? _dayNamesFr : _dayNamesEn;
List<String> get dayShort => AppFormat.fr ? _dayShortFr : _dayShortEn;

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// "Novembre 2026" / "November 2026".
String monthLabel(int year, int month) => '${capitalize(monthNames[month - 1])} $year';

/// "9 nov." / "Nov 9"; "1er nov." in French.
String dayMonth(DateTime d) {
  if (AppFormat.fr) return '${d.day == 1 ? '1er' : d.day} ${monthAbbr[d.month - 1]}';
  return '${monthAbbr[d.month - 1]} ${d.day}';
}

/// "1er novembre" / "November 1".
String dayMonthLong(DateTime d) {
  if (AppFormat.fr) return '${d.day == 1 ? '1er' : d.day} ${monthNames[d.month - 1]}';
  return '${monthNames[d.month - 1]} ${d.day}';
}

String hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// "Aujourd’hui · 9 nov." / "Hier · 8 nov." / "Vendredi 6 nov." (or English).
String dayHeading(DateTime day, DateTime now) {
  final d = dayOnly(day);
  final today = dayOnly(now);
  final short = dayMonth(d);
  if (d == today) return '${AppFormat.fr ? 'Aujourd’hui' : 'Today'} · $short';
  if (d == today.subtract(const Duration(days: 1))) return '${AppFormat.fr ? 'Hier' : 'Yesterday'} · $short';
  return AppFormat.fr ? '${dayNames[d.weekday - 1]} $short' : '${dayNames[d.weekday - 1]}, $short';
}

/// "Dimanche 1er novembre" / "Sunday, November 1".
String dayLong(DateTime d) => AppFormat.fr ? '${dayNames[d.weekday - 1]} ${dayMonthLong(d)}' : '${dayNames[d.weekday - 1]}, ${dayMonthLong(d)}';

/// Month as a complement: "de novembre", "d’août" in French; "November" in English.
String ofMonth(int m) {
  final name = monthNames[m - 1];
  if (!AppFormat.fr) return name;
  return (name.startsWith('a') || name.startsWith('o')) ? 'd’$name' : 'de $name';
}

/// "12 %" / "12%" from a whole percentage.
String percent(int p) => AppFormat.fr ? '$p$_nbsp%' : '$p%';

/// Formatting helpers for FCFA amounts and French dates.
library;

const _nbsp = ' ';
const minus = '−';

/// 351000 -> "351 000" (no sign).
String fmt(num value) {
  final digits = value.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(_nbsp);
    buf.write(digits[i]);
  }
  return buf.toString();
}

/// Signed amount: "+650 000" / "−351 000".
String fmtSigned(num value) => value == 0 ? '0' : (value < 0 ? minus : '+') + fmt(value);

/// "12 500 FCFA".
String fcfa(num value) => '${fmt(value)}${_nbsp}FCFA';

/// "−12 500 FCFA".
String fcfaSigned(num value) => '${fmtSigned(value)}${_nbsp}FCFA';

/// Short chart label: 351000 -> "351 k", 1260000 -> "1,3 M".
String fmtShort(num v) {
  if (v >= 1000000) {
    final s = (v / 1000000).toStringAsFixed(1).replaceAll('.', ',');
    return '${s.endsWith(',0') ? s.substring(0, s.length - 2) : s}${_nbsp}M';
  }
  if (v >= 1000) return '${(v / 1000).round()}${_nbsp}k';
  return v.round().toString();
}

String pct(num ratio) => '${(ratio * 100).round()}$_nbsp%';

const monthNames = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
const monthShort = ['Janv.', 'Févr.', 'Mars', 'Avr.', 'Mai', 'Juin', 'Juil.', 'Août', 'Sept.', 'Oct.', 'Nov.', 'Déc.'];
const monthAbbr = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
const dayNames = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
const dayShort = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// "Novembre 2026".
String monthLabel(int year, int month) => '${capitalize(monthNames[month - 1])} $year';

String hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// "Aujourd’hui · 9 nov." / "Hier · 8 nov." / "Vendredi 6 nov." / "Dimanche 1er nov."
String dayHeading(DateTime day, DateTime now) {
  final d = dayOnly(day);
  final today = dayOnly(now);
  final num = d.day == 1 ? '1er' : '${d.day}';
  final short = '$num ${monthAbbr[d.month - 1]}';
  if (d == today) return 'Aujourd’hui · $short';
  if (d == today.subtract(const Duration(days: 1))) return 'Hier · $short';
  return '${dayNames[d.weekday - 1]} $short';
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Stroke icons from the mockups (24×24 viewBox, SVG path data).
abstract final class AppIcons {
  static const cart = 'M2 3h3l2.5 12h11L21 7H6M9 20.5a.5.5 0 1 0 0-1 .5.5 0 0 0 0 1zM18 20.5a.5.5 0 1 0 0-1 .5.5 0 0 0 0 1z';
  static const car = 'M5 11l2-5h10l2 5M3 11h18v6H3zM7 17v2M17 17v2';
  static const house = 'M3 10.5 12 3l9 7.5V21h-6v-6H9v6H3z';
  static const heart = 'M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.5-7 10-7 10z';
  static const wifi = 'M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a14 14 0 0 1 20 0M12 19.5h.01';
  static const play = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM10 8.5v7l6-3.5z';
  static const coins = 'M12 3c3.9 0 7 1.3 7 3s-3.1 3-7 3-7-1.3-7-3 3.1-3 7-3zM5 6v6c0 1.7 3.1 3 7 3s7-1.3 7-3V6M5 12v6c0 1.7 3.1 3 7 3s7-1.3 7-3v-6';
  static const dots = 'M5 12h.01M12 12h.01M19 12h.01';
  static const briefcase = 'M3 7h18v13H3zM8 7V5a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2';
  static const store = 'M3 9l1.5-5h15L21 9M3 9h18M4 9v11h16V9M9 20v-6h6v6';
  static const wrench = 'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.5 2.5-2.4-.6-.6-2.4z';
  static const plusCircle = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8v8M8 12h8';
  static const download = 'M12 3v12M7 10l5 5 5-5M4 21h16';

  static const eye = 'M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z';
  static const bell = 'M6 8a6 6 0 1 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10 21a2 2 0 0 0 4 0';
  static const arrowUpRight = 'M7 17 17 7M9 7h8v8';
  static const arrowDownLeft = 'M17 7 7 17M15 17H7V9';
  static const wallet = 'M3 7h15a3 3 0 0 1 3 3v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM3 7l12-4v4M17 14h.01';
  static const warning = 'M12 9v4M12 17h.01M10.3 3.9 2.4 18a2 2 0 0 0 1.7 3h15.8a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z';
  static const overCircle = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7.5v5.5M12 16.5h.01';
  static const chevronRight = 'm9 6 6 6-6 6';
  static const chevronLeft = 'm15 6-6 6 6 6';
  static const chevronDown = 'm6 9 6 6 6-6';
  static const close = 'M6 6l12 12M18 6 6 18';
  static const plus = 'M12 5v14M5 12h14';
  static const minusLine = 'M5 12h14';
  static const check = 'm5 12 5 5 9-10';
  static const calendar = 'M3 5h18v16H3zM3 10h18M8 3v4M16 3v4';
  static const pencil = 'M4 20h4L19 9l-4-4L4 16z';
  static const backspace = 'M9 5h11a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H9l-6-7zM12 9l6 6M18 9l-6 6';
  static const cloudCheck = 'M7 18a5 5 0 0 1-.5-10A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9zM9.5 13l2 2 3.5-3.5';
  static const cloudWarn = 'M7 18a5 5 0 0 1-.5-10A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9zM12 11v4M12 17.5h.01';
  static const cloudUp = 'M7 18a5 5 0 0 1-.5-10A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9zM12 10v6M9.5 13.5 12 16l2.5-2.5';
  static const bulb = 'M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7V16h8v-1.3A7 7 0 0 0 12 2z';
  static const trendUp = 'm3 17 6-6 4 4 8-8M15 7h6v6';
  static const shield = 'M12 3 4 6v6c0 5 3.5 8 8 9 4.5-1 8-4 8-9V6z';
  static const school = 'M2 9l10-5 10 5-10 5zM6 11v5c0 1.5 2.7 3 6 3s6-1.5 6-3v-5M22 9v6';
  static const laptop = 'M4 5h16v11H4zM2 19h20';
  static const doc = 'M6 3h9l4 4v14H6zM14 3v5h5M9 13h7M9 17h5';
  static const file = 'M6 3h9l4 4v14H6zM14 3v5h5';
  static const history = 'M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5M12 7v5l3 2';
  static const search = 'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM20 20l-3.5-3.5';
  static const alarm = 'M12 5a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM12 9v4l2 2M5 3 2 6M19 3l3 3';
  static const lock = 'M4 10h16v11H4zM8 10V7a4 4 0 0 1 8 0v3';
  static const fingerprint = 'M6.5 6.5A8 8 0 0 1 20 12v1M4 12a8 8 0 0 1 .9-3.7M8 20.5a12 12 0 0 1-2-7.5 6 6 0 0 1 12 0v1M12 13v1a10 10 0 0 0 2 6M9 13a3 3 0 0 1 6 0v1a14 14 0 0 0 1 5';
  static const sync = 'M21 12a9 9 0 0 1-15.5 6.2L3 16M3 12a9 9 0 0 1 15.5-6.2L21 8M21 3v5h-5M3 21v-5h5';
  static const money = 'M3 6h18v12H3zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM6 9h.01M18 15h.01';
  static const offline = 'M2 2l20 20M8.5 16a5 5 0 0 1 7 0M5 12.5a10 10 0 0 1 4.2-2.4M2 9a14 14 0 0 1 4.3-2.8M12 19.5h.01M16.5 10.8A10 10 0 0 1 19 12.5M22 9a14 14 0 0 0-11-4.9';
  static const key = 'M15 7a4 4 0 1 1-3.5 6L4 20.5V17h3v-3h3l1.5-1.5A4 4 0 0 1 15 7zM16 8h.01';
  static const gift = 'M3 9h18v4H3zM5 13v8h14v-8M12 9v12M12 9S10.5 4 8 4.5 7.5 9 12 9zM12 9s1.5-5 4-4.5S16.5 9 12 9z';
  static const users = 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21v-1a7 7 0 0 1 14 0v1M16 3.5a4 4 0 0 1 0 7.5M22 21v-1a7 7 0 0 0-4-6.3';
  static const shirt = 'M8 3 3 6l2 5 2-1v11h10V10l2 1 2-5-5-3a4 4 0 0 1-8 0z';
  static const fuel = 'M4 21V5a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v16M3 21h12M4 10h10M14 8h2a2 2 0 0 1 2 2v6a1.5 1.5 0 0 0 3 0V8l-3-3';
  static const tag = 'M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9zM7.5 7.5h.01';
  static const globe = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18M12 3c2.5 2.6 3.8 5.6 3.8 9s-1.3 6.4-3.8 9c-2.5-2.6-3.8-5.6-3.8-9S9.5 5.6 12 3z';
  static const logout = 'M15 4h4a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-4M10 17l-5-5 5-5M5 12h11';

  // Bottom navigation.
  static const navHome = house;
  static const navBudgets = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 3v9h9';
  static const navSavings = 'M12 3c3.9 0 7 1.3 7 3s-3.1 3-7 3-7-1.3-7-3 3.1-3 7-3zM5 6v6c0 1.7 3.1 3 7 3s7-1.3 7-3V6M5 12v6c0 1.7 3.1 3 7 3s7-1.3 7-3v-6';
  static const navStats = 'M5 20v-8M12 20V5M19 20v-11';
}

/// Renders one stroke icon from [AppIcons].
class AppIcon extends StatelessWidget {
  const AppIcon(this.path, {super.key, this.size = 20, this.color = const Color(0xFF1B3358), this.strokeWidth = 1.8});

  final String path;
  final double size;
  final Color color;
  final double strokeWidth;

  static final Map<String, String> _cache = {};

  @override
  Widget build(BuildContext context) {
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final key = '$path|$hex|$strokeWidth';
    final svg = _cache.putIfAbsent(
      key,
      () =>
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" '
          'stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round" '
          'stroke-opacity="${(color.a).toStringAsFixed(3)}"><path d="$path"/></svg>',
    );
    return ExcludeSemantics(
      child: SvgPicture.string(svg, width: size, height: size),
    );
  }
}

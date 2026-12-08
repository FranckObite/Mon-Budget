import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';

/// Colour behind the phone's own navigation buttons (Android), so they stand
/// apart from the white screens.
const systemNavBarColor = AppColors.navy;

/// Status bar: transparent with dark icons. Navigation bar: [systemNavBarColor]
/// with light icons (honoured as-is before Android 15).
const appSystemUiStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: systemNavBarColor,
  systemNavigationBarDividerColor: systemNavBarColor,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);

/// Paints [systemNavBarColor] under the system navigation bar. From Android 15
/// the app is drawn edge to edge and the system ignores the bar colour, so the
/// strip is drawn by the app itself, above every screen and bottom sheet.
class SystemBarsBackdrop extends StatelessWidget {
  const SystemBarsBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final android = defaultTargetPlatform == TargetPlatform.android;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: appSystemUiStyle,
      child: Stack(
        children: [
          child,
          if (android && bottom > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottom,
              child: const IgnorePointer(child: ColoredBox(color: systemNavBarColor)),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';

/// Colour behind the phone's own navigation buttons (Android): white, like the
/// app's bottom bar, with dark buttons.
const systemNavBarColor = Colors.white;

/// Thin line above the phone's buttons, marking where the app ends.
const systemNavBarLine = AppColors.border;

/// Status bar: transparent with dark icons. Navigation bar: white with dark
/// buttons (honoured as-is before Android 15).
const appSystemUiStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: systemNavBarColor,
  systemNavigationBarDividerColor: systemNavBarLine,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarContrastEnforced: false,
);

/// Paints the navigation-bar strip: white, with a thin line on top. From
/// Android 15 the app is drawn edge to edge and the system ignores the bar
/// colour, so the strip is drawn by the app itself, above every screen and
/// bottom sheet.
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
              child: const IgnorePointer(
                child: DecoratedBox(
                  key: Key('system-nav-strip'),
                  decoration: BoxDecoration(
                    color: systemNavBarColor,
                    border: Border(top: BorderSide(color: systemNavBarLine)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

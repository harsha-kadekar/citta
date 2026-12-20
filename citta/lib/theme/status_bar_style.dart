import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Status bar icons that are readable over [background], for a screen
/// without an [AppBar] (which does the same on its own). Like [AppBar], it
/// leaves the system navigation bar alone.
SystemUiOverlayStyle statusBarStyleOver(Color background) {
  final brightness = ThemeData.estimateBrightnessForColor(background);
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: brightness,
    statusBarIconBrightness: brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark,
  );
}

import 'package:flutter/material.dart';
import 'package:tenms/core/theme/app_theme.dart';

/// Light and dark app themes, for running a widget test in both modes.
final appThemes = {'light': AppTheme.light, 'dark': AppTheme.dark};

Widget wrapInApp(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.light,
  home: Scaffold(body: Center(child: child)),
);

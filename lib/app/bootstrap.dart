import 'dart:async';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_environment.dart';
import '../core/di/injection.dart';
import '../core/storage/local_cache.dart';
import 'app.dart';

/// Startup, in order. Everything that must exist before the first frame
/// happens here; everything else is lazy or fire-and-forget.
///
///  1. Flutter binding
///  3. DI (core, then features) — includes opening local storage
///  4. Drop cached data if the environment changed since last launch
///  5. runApp
Future<void> bootstrap(AppEnvironment env) async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies(env);
  sl<Logger>().i('Starting in ${env.key} → ${env.baseUrl}');

  await _dropCacheIfEnvironmentChanged(env);

  runApp(const App());
}

/// Data cached from one backend is meaningless on another, so switching
/// dev ↔ prod on the same install starts with an empty cache.
Future<void> _dropCacheIfEnvironmentChanged(AppEnvironment env) async {
  const key = 'app.last_environment';
  final prefs = await SharedPreferences.getInstance();
  final last = prefs.getString(key);
  if (last != null && last != env.key) {
    await sl<LocalCache>().clear();
  }
  await prefs.setString(key, env.key);
}

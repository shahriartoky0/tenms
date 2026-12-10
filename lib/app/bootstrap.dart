import 'dart:async';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_environment.dart';
import '../core/di/injection.dart';
import '../core/network/token_store.dart';
import '../core/storage/local_cache.dart';
import 'app.dart';

/// Startup, in order. Everything that must exist before the first frame
/// happens here; everything else is lazy or fire-and-forget.
///
///  1. Flutter binding
///  3. DI (core, then features) — includes opening local storage
///  4. Drop the session if the environment changed since last launch
///  5. runApp
Future<void> bootstrap(AppEnvironment env) async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies(env);
  sl<Logger>().i('Starting in ${env.key} → ${env.baseUrl}');

  await _dropSessionIfEnvironmentChanged(env);

  runApp(const App());
}

/// Tokens issued by one backend are meaningless (or dangerous) on another, so
/// switching dev ↔ prod on the same install starts logged out.
Future<void> _dropSessionIfEnvironmentChanged(AppEnvironment env) async {
  const key = 'app.last_environment';
  final prefs = await SharedPreferences.getInstance();
  final last = prefs.getString(key);
  if (last != null && last != env.key) {
    await sl<TokenStore>().clear();
    await sl<LocalCache>().clear();
  }
  await prefs.setString(key, env.key);
}

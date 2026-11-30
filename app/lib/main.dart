import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/core_providers.dart';
import 'core/storage/json_cache.dart';
import 'core/storage/token_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  // The design is phone-portrait only.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final cache = await JsonCache.create();
  final tokens = TokenStore();
  await tokens.load();

  runApp(
    ProviderScope(
      // Screens handle errors explicitly (with a retry button); don't let
      // Riverbed silently re-hit the API on failure.
      retry: (retryCount, error) => null,
      overrides: [
        jsonCacheProvider.overrideWithValue(cache),
        tokenStoreProvider.overrideWithValue(tokens),
      ],
      child: const OpreamApp(),
    ),
  );
}

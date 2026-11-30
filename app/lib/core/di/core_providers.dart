import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../storage/json_cache.dart';
import '../storage/token_store.dart';

/// Overridden in `main()` once SharedPreferences is ready.
final jsonCacheProvider = Provider<JsonCache>(
  (ref) => throw UnimplementedError('jsonCacheProvider not overridden'),
);

/// Overridden in `main()` after tokens are loaded from secure storage.
final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(tokenStoreProvider)),
);

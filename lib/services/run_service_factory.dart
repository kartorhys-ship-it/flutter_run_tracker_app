import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

/// Composes the repository once at startup and keeps the demo path available.
Future<RunService> createRunService({
  required String supabaseUrl,
  required String publishableKey,
}) async {
  final url = supabaseUrl.trim();
  final key = publishableKey.trim();
  if (url.isEmpty || key.isEmpty) return MemoryRunService();

  try {
    await Supabase.initialize(url: url, publishableKey: key);
    final client = Supabase.instance.client;
    if (client.auth.currentSession == null) {
      await client.auth.signInAnonymously();
    }
    return SupabaseService(client);
  } catch (error, stackTrace) {
    debugPrint('Supabase setup failed; using the demo repository: $error');
    debugPrintStack(stackTrace: stackTrace);
    return MemoryRunService();
  }
}

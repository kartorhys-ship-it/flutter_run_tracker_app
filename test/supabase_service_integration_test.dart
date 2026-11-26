import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/supabase_service.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey =
    String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const _hasSupabaseConfig = _supabaseUrl != '' && _supabasePublishableKey != '';

void main() {
  test(
    'authenticated anonymous user can CRUD a run and replace/delete its private image',
    () async {
      final client = SupabaseClient(_supabaseUrl, _supabasePublishableKey);
      final repository = SupabaseService(client);
      final marker =
          'codex-integration-${DateTime.now().microsecondsSinceEpoch}';
      final createdPaths = <String>{};
      const pngBytes =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/xyoAAAAASUVORK5CYII=';

      try {
        await client.auth.signInAnonymously();

        await repository.insertRunData(
          Run(
            runWhere: marker,
            runPerson: 'temporary integration test',
            runDistance: 1,
          ),
          image: XFile.fromData(
            base64Decode(pngBytes),
            name: '$marker-first.png',
            mimeType: 'image/png',
          ),
        );

        final created = (await repository.getRunData())
            .singleWhere((run) => run.runWhere == marker);
        createdPaths.add(created.imagePath);
        expect(created.runDistance, 1);
        expect(created.imagePath, startsWith('${client.auth.currentUser!.id}/'));
        expect(created.imageUrl, contains('/object/sign/run_bk/'));
        expect(await _imageStatus(created.imageUrl), 200);

        final changed = created.copyWith(
          runWhere: '$marker-updated',
          runDistance: 2,
        );
        await repository.updateRunData(
          changed,
          image: XFile.fromData(
            base64Decode(pngBytes),
            name: '$marker-replacement.png',
            mimeType: 'image/png',
          ),
        );

        final updated = (await repository.getRunData())
            .singleWhere((run) => run.id == created.id);
        createdPaths.add(updated.imagePath);
        expect(updated.runWhere, '$marker-updated');
        expect(updated.runDistance, 2);
        expect(updated.imagePath, isNot(created.imagePath));
        await _expectImageRemoved(client, created.imagePath);
        expect(await _imageStatus(updated.imageUrl), 200);

        await repository.deleteRunData(updated);
        expect(
          (await repository.getRunData())
              .where((run) => run.id == created.id),
          isEmpty,
        );
        await _expectImageRemoved(client, updated.imagePath);
      } finally {
        final leftoverRuns = (await repository.getRunData()).where(
          (run) => run.runWhere == marker || run.runWhere == '$marker-updated',
        );
        for (final run in leftoverRuns) {
          createdPaths.add(run.imagePath);
          try {
            await repository.deleteRunData(run);
          } catch (_) {
            // Remove tracked paths below even if row deletion already succeeded.
          }
        }

        final userId = client.auth.currentUser?.id;
        if (userId != null) {
          final ownedPaths = createdPaths
              .where((path) => path.startsWith('$userId/'))
              .toList();
          if (ownedPaths.isNotEmpty) {
            try {
              await client.storage.from('run_bk').remove(ownedPaths);
            } catch (_) {
              // Cleanup is best-effort; the integration project is disposable.
            }
          }
        }
        await client.dispose();
      }
    },
    skip: _hasSupabaseConfig
        ? false
        : 'Pass a disposable Supabase config with --dart-define-from-file.',
  );
}

Future<void> _expectImageRemoved(SupabaseClient client, String path) async {
  final separator = path.lastIndexOf('/');
  final folder = path.substring(0, separator);
  final name = path.substring(separator + 1);
  // Previously signed URLs can still serve a cached response after deletion.
  final objects = await client.storage.from('run_bk').list(path: folder);
  expect(objects.map((object) => object.name), isNot(contains(name)));
}

Future<int> _imageStatus(String signedUrl) async {
  final httpClient = HttpClient();
  try {
    final uri = Uri.parse(signedUrl);
    final request = await httpClient.getUrl(uri);
    request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    final response = await request.close();
    await response.drain<void>();
    return response.statusCode;
  } finally {
    httpClient.close(force: true);
  }
}

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/run.dart';

abstract interface class RunService {
  bool get isDemoMode;

  Future<List<Run>> getRunData();

  Future<void> insertRunData(Run run, {XFile? image});

  Future<void> updateRunData(Run run, {XFile? image});

  Future<void> deleteRunData(Run run);
}

/// Signals that the row change succeeded but a previous Storage object remains.
class RunImageCleanupWarning implements Exception {
  const RunImageCleanupWarning({
    required this.recordWasDeleted,
    required this.objectPath,
  });

  final bool recordWasDeleted;
  final String objectPath;
}

/// Keeps the screens usable before the user connects a Supabase project.
/// Demo entries live in memory and reset when the app restarts.
class MemoryRunService implements RunService {
  final List<Run> _runs = [];

  @override
  bool get isDemoMode => true;

  @override
  Future<List<Run>> getRunData() async => List.unmodifiable(_runs);

  @override
  Future<void> insertRunData(Run run, {XFile? image}) async {
    final bytes = image == null ? run.imageBytes : await image.readAsBytes();
    _runs.insert(
      0,
      run.copyWith(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        imageBytes: bytes,
      ),
    );
  }

  @override
  Future<void> updateRunData(Run run, {XFile? image}) async {
    final index = _runs.indexWhere((item) => item.id == run.id);
    if (index == -1) throw StateError('Run no longer exists');

    final bytes = image == null ? run.imageBytes : await image.readAsBytes();
    _runs[index] = run.copyWith(imageBytes: bytes);
  }

  @override
  Future<void> deleteRunData(Run run) async {
    final previousLength = _runs.length;
    _runs.removeWhere((item) => item.id == run.id);
    if (_runs.length == previousLength) throw StateError('Run no longer exists');
  }
}

/// Supabase implementation aligned with the teacher's `run_tb` / `run_bk` schema.
class SupabaseService implements RunService {
  SupabaseService(this._client);

  static const _table = 'run_tb';
  static const _bucket = 'run_bk';
  static const _signedUrlLifetimeSeconds = 3600;

  final SupabaseClient _client;

  @override
  bool get isDemoMode => false;

  @override
  Future<List<Run>> getRunData() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    final runs = (rows as List<dynamic>)
        .map((row) => Run.fromJson(row as Map<String, dynamic>))
        .toList();

    return Future.wait(runs.map(_attachSignedImageUrl));
  }

  Future<Run> _attachSignedImageUrl(Run run) async {
    if (run.imagePath.isEmpty) return run;

    try {
      final signedUrl = await _client.storage
          .from(_bucket)
          .createSignedUrl(run.imagePath, _signedUrlLifetimeSeconds);
      return run.copyWith(imageUrl: signedUrl);
    } catch (error) {
      debugPrint(
        'Could not create a signed URL for run image ${run.imagePath}: $error',
      );
      return run;
    }
  }

  @override
  Future<void> insertRunData(Run run, {XFile? image}) async {
    final uploadedPath = image == null ? null : await _uploadImage(image);
    final path = uploadedPath ?? run.imagePath;

    try {
      await _client.from(_table).insert(
            run.copyWith(imagePath: path, imageUrl: '').toJson(),
          );
    } catch (error) {
      if (uploadedPath != null) await _rollbackUpload(uploadedPath);
      rethrow;
    }
  }

  @override
  Future<void> updateRunData(Run run, {XFile? image}) async {
    final id = _requiredId(run);
    final previousPath = run.imagePath;
    final uploadedPath = image == null ? null : await _uploadImage(image);
    final nextPath = uploadedPath ?? previousPath;

    try {
      final updatedRows = await _client
          .from(_table)
          .update(run.copyWith(imagePath: nextPath, imageUrl: '').toJson())
          .eq('id', id)
          .select('id');
      if (updatedRows.isEmpty) throw StateError('Run no longer exists');
    } catch (error) {
      if (uploadedPath != null) await _rollbackUpload(uploadedPath);
      rethrow;
    }

    if (uploadedPath != null && previousPath.isNotEmpty) {
      try {
        await _deleteImage(previousPath);
      } catch (error) {
        debugPrint('Could not remove replaced run image $previousPath: $error');
        throw RunImageCleanupWarning(
          recordWasDeleted: false,
          objectPath: previousPath,
        );
      }
    }
  }

  @override
  Future<void> deleteRunData(Run run) async {
    final id = _requiredId(run);
    final deletedRows = await _client
        .from(_table)
        .delete()
        .eq('id', id)
        .select('id');
    if (deletedRows.isEmpty) throw StateError('Run no longer exists');

    if (run.imagePath.isEmpty) return;
    try {
      await _deleteImage(run.imagePath);
    } catch (error) {
      debugPrint('Could not remove deleted run image ${run.imagePath}: $error');
      throw RunImageCleanupWarning(
        recordWasDeleted: true,
        objectPath: run.imagePath,
      );
    }
  }

  String _requiredId(Run run) {
    final id = run.id;
    if (id == null || id.isEmpty) {
      throw const FormatException('รายการนี้ไม่มีรหัสสำหรับแก้ไขหรือลบ');
    }
    return id;
  }

  Future<String> _uploadImage(XFile image) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw StateError('Supabase anonymous session is missing');

    final safeName = image.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final objectPath =
        '$userId/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    final bytes = await image.readAsBytes();

    await _client.storage.from(_bucket).uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(
            contentType: image.mimeType ?? 'application/octet-stream',
          ),
        );

    return objectPath;
  }

  Future<void> _rollbackUpload(String objectPath) async {
    try {
      await _deleteImage(objectPath);
    } catch (error) {
      debugPrint('Could not roll back run image $objectPath: $error');
    }
  }

  Future<void> _deleteImage(String objectPath) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || objectPath.split('/').first != userId) {
      throw StateError('Run image does not belong to the current user');
    }
    await _client.storage.from(_bucket).remove([objectPath]);
  }
}

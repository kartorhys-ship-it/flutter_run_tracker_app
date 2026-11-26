import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_run_tracker_app/services/run_service_factory.dart';
import 'package:flutter_run_tracker_app/services/supabase_service.dart';

void main() {
  test('RT-12 selects memory mode when Supabase config is missing', () async {
    final repository = await createRunService(
      supabaseUrl: ' ',
      publishableKey: '',
    );

    expect(repository, isA<MemoryRunService>());
    expect(repository.isDemoMode, isTrue);
  });
}

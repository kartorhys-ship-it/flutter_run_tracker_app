import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/supabase_service.dart';
import 'package:flutter_run_tracker_app/views/add_run_ui.dart';
import 'package:flutter_run_tracker_app/views/show_all_run_ui.dart';
import 'package:flutter_run_tracker_app/views/splash_screen_ui.dart';
import 'package:flutter_run_tracker_app/widgets/run_image.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  group('Run model', () {
    test('maps the Supabase columns and converts numeric values safely', () {
      final run = Run.fromJson({
        'id': 42,
        'runWhere': 'สวนสาธารณะ',
        'runPerson': 'วิ่งคนเดียว',
        'runDistance': 5.0,
        'runImageUrl': '',
      });

      expect(run.id, '42');
      expect(run.runWhere, 'สวนสาธารณะ');
      expect(run.runPerson, 'วิ่งคนเดียว');
      expect(run.runDistance, 5);
      expect(run.toJson(), {
        'runWhere': 'สวนสาธารณะ',
        'runPerson': 'วิ่งคนเดียว',
        'runDistance': 5,
        'runImageUrl': '',
      });
    });

    test('uses safe defaults for nullable database fields', () {
      final run = Run.fromJson({});

      expect(run.runWhere, '');
      expect(run.runPerson, '');
      expect(run.runDistance, 0);
      expect(run.runImageUrl, '');
    });

    test('keeps the private object path separate from a signed display URL', () {
      const path = 'user-id/runs/123_finish.png';
      const signedUrl = 'https://storage.example.invalid/signed?token=secret';
      final run = Run.fromJson({'runImageUrl': path});
      final displayed = run.copyWith(imageUrl: signedUrl);

      expect(run.imagePath, path);
      expect(displayed.imageUrl, signedUrl);
      expect(displayed.toJson()['runImageUrl'], path);
      expect(displayed.toJson().containsKey('imageUrl'), isFalse);
    });
  });

  group('MemoryRunService', () {
    test('adds, lists, updates, and deletes a run', () async {
      final repository = MemoryRunService();
      final run = Run(
        runWhere: 'สวนสาธารณะ',
        runPerson: 'วิ่งคนเดียว',
        runDistance: 3,
      );

      await repository.insertRunData(run);
      final added = await repository.getRunData();
      expect(added, hasLength(1));
      expect(added.single.id, isNotEmpty);
      expect(added.single.runImageUrl, '');

      final updated = added.single.copyWith(runWhere: 'สนามกีฬา');
      await repository.updateRunData(updated);
      expect((await repository.getRunData()).single.runWhere, 'สนามกีฬา');

      await repository.deleteRunData(updated);
      expect(await repository.getRunData(), isEmpty);
    });
  });

  group('RunImage', () {
    testWidgets('shows the logo when there is no image', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: RunImage(width: 64, height: 64)),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<AssetImage>());
      expect(
          (image.image as AssetImage).assetName, 'assets/images/logo_v2.png');
    });

    testWidgets('uses a local memory image when bytes are supplied',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RunImage(
              width: 64,
              height: 64,
              imageBytes: Uint8List.fromList([1, 2, 3]),
            ),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<MemoryImage>());
    });

    testWidgets('uses the saved URL when an existing image is available',
        (tester) async {
      const url = 'https://example.invalid/run.png';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RunImage(width: 64, height: 64, imageUrl: url),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<NetworkImage>());
      expect((image.image as NetworkImage).url, url);
    });
  });

  group('Run tracker screens', () {
    testWidgets('RT-01 splash opens the all-runs screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: SplashScreenUI(repository: MemoryRunService())),
      );

      expect(find.text('RUN TRACKER'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Run Tracker'), findsOneWidget);
      expect(find.text('ยังไม่มีบันทึกการวิ่ง'), findsOneWidget);
    });

    testWidgets('RT-12 labels in-memory demo data as temporary',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: MemoryRunService())),
      );
      await tester.pumpAndSettle();

      expect(find.text('โหมดตัวอย่าง · ข้อมูลจะหายเมื่อปิดแอป'), findsOneWidget);
    });

    testWidgets('RT-13 compact viewport keeps the list and add action usable',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: MemoryRunService())),
      );
      await tester.pumpAndSettle();

      expect(find.text('ยังไม่มีบันทึกการวิ่ง'), findsOneWidget);
      expect(find.byTooltip('เพิ่มข้อมูลการวิ่ง'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RT-02 shows an empty state and a direct add action',
        (tester) async {
      final repository = _TestRunRepository();
      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.text('ยังไม่มีบันทึกการวิ่ง'), findsOneWidget);
      expect(find.text('เริ่มบันทึกการวิ่งครั้งแรกของคุณได้เลย'), findsOneWidget);
      expect(find.byTooltip('เพิ่มข้อมูลการวิ่ง'), findsOneWidget);

      await tester.tap(find.byTooltip('เพิ่มข้อมูลการวิ่ง'));
      await tester.pumpAndSettle();
      expect(find.text('Run Tracker (เพิ่ม)'), findsOneWidget);
    });

    testWidgets('validates required fields and accepts a positive distance',
        (tester) async {
      final repository = _TestRunRepository();
      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: repository)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('เพิ่มข้อมูลการวิ่ง'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('บันทึกข้อมูล'));
      await tester.tap(find.text('บันทึกข้อมูล'));
      await tester.pumpAndSettle();

      expect(find.text('กรุณากรอกสถานที่วิ่ง'), findsOneWidget);
      expect(find.text('กรุณากรอกผู้ร่วมวิ่ง'), findsOneWidget);
      expect(
          find.text('กรุณากรอกระยะทางเป็นจำนวนเต็มมากกว่า 0'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'สวนสาธารณะ');
      await tester.enterText(fields.at(1), 'วิ่งคนเดียว');
      await tester.enterText(fields.at(2), '0');
      await tester.ensureVisible(find.text('บันทึกข้อมูล'));
      await tester.tap(find.text('บันทึกข้อมูล'));
      await tester.pumpAndSettle();
      expect(
          find.text('กรุณากรอกระยะทางเป็นจำนวนเต็มมากกว่า 0'), findsOneWidget);

      await tester.enterText(fields.at(2), '5');
      await tester.tap(find.text('บันทึกข้อมูล'));
      await tester.pumpAndSettle();

      expect(repository.runs, hasLength(1));
      expect(find.text('วิ่งที่ไหน: สวนสาธารณะ'), findsOneWidget);
      expect(find.text('วิ่งไปเท่าไหร่: 5 กม.'), findsOneWidget);
    });

    testWidgets('add form offers camera and gallery choices', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: AddRunUI(repository: _TestRunRepository())),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add_a_photo_outlined));
      await tester.pumpAndSettle();

      expect(find.text('ถ่ายรูปด้วยกล้อง'), findsOneWidget);
      expect(find.text('เลือกรูปจากอุปกรณ์'), findsOneWidget);
    });

    testWidgets(
        'edit form shows the logo for a run without a photo and offers both sources',
        (tester) async {
      final repository = _TestRunRepository([
        Run(
          id: '1',
          runWhere: 'สวนสาธารณะ',
          runPerson: 'วิ่งคนเดียว',
          runDistance: 2,
        ),
      ]);
      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: repository)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('วิ่งที่ไหน: สวนสาธารณะ'));
      await tester.pumpAndSettle();

      final logo = tester.widget<Image>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/logo_v2.png',
        ),
      );
      expect((logo.image as AssetImage).assetName, 'assets/images/logo_v2.png');

      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      expect(find.text('ถ่ายรูปด้วยกล้อง'), findsOneWidget);
      expect(find.text('เลือกรูปจากอุปกรณ์'), findsOneWidget);
    });

    testWidgets('edits a run and requires confirmation before deleting it',
        (tester) async {
      final repository = _TestRunRepository([
        Run(
          id: '1',
          runWhere: 'สวนเดิม',
          runPerson: 'เพื่อน',
          runDistance: 2,
        ),
      ]);
      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: repository)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('วิ่งที่ไหน: สวนเดิม'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'สวนใหม่');
      await tester.ensureVisible(find.text('บันทึกแก้ไขข้อมูล'));
      await tester.tap(find.text('บันทึกแก้ไขข้อมูล'));
      await tester.pumpAndSettle();
      expect(find.text('วิ่งที่ไหน: สวนใหม่'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('วิ่งที่ไหน: สวนใหม่'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('ลบข้อมูล'));
      await tester.tap(find.text('ลบข้อมูล'));
      await tester.pumpAndSettle();
      expect(
          find.text('คุณต้องการลบบันทึกการวิ่งนี้ใช่หรือไม่?'), findsOneWidget);

      await tester.tap(find.text('ยกเลิก'));
      await tester.pumpAndSettle();
      expect(repository.runs, hasLength(1));

      await tester.tap(find.text('ลบข้อมูล'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ลบข้อมูล').last);
      await tester.pumpAndSettle();
      expect(repository.runs, isEmpty);
      expect(find.text('วิ่งที่ไหน: สวนใหม่'), findsNothing);
    });

    testWidgets('shows a retry action when loading fails', (tester) async {
      final repository = _TestRunRepository()..failNextLoad = true;
      await tester.pumpWidget(
        MaterialApp(home: ShowAllRunUI(repository: repository)),
      );
      await tester.pumpAndSettle();

      expect(find.text('โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'),
          findsOneWidget);
      await tester.tap(find.text('ลองอีกครั้ง'));
      await tester.pumpAndSettle();
      expect(
          find.text('โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'), findsNothing);
    });

    testWidgets('keeps the add form open and shows a message when saving fails',
        (tester) async {
      final repository = _TestRunRepository()..failInsert = true;
      await tester.pumpWidget(
        MaterialApp(home: AddRunUI(repository: repository)),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'สวนสาธารณะ');
      await tester.enterText(fields.at(1), 'วิ่งคนเดียว');
      await tester.enterText(fields.at(2), '3');
      await tester.ensureVisible(find.text('บันทึกข้อมูล'));
      await tester.tap(find.text('บันทึกข้อมูล'));
      await tester.pumpAndSettle();

      expect(
        find.text('บันทึกข้อมูลไม่สำเร็จ กรุณาตรวจสอบการเชื่อมต่อแล้วลองใหม่'),
        findsOneWidget,
      );
      expect(find.byType(AddRunUI), findsOneWidget);
    });
  });
}

class _TestRunRepository implements RunService {
  _TestRunRepository([List<Run>? initialRuns]) : runs = [...?initialRuns];

  final List<Run> runs;
  int _nextId = 100;
  bool failNextLoad = false;
  bool failInsert = false;

  @override
  bool get isDemoMode => true;

  @override
  Future<List<Run>> getRunData() async {
    if (failNextLoad) {
      failNextLoad = false;
      throw StateError('load failed');
    }
    return List.unmodifiable(runs);
  }

  @override
  Future<void> insertRunData(Run run, {XFile? image}) async {
    if (failInsert) throw StateError('insert failed');
    runs.insert(0, run.copyWith(id: '${_nextId++}'));
  }

  @override
  Future<void> updateRunData(Run run, {XFile? image}) async {
    final index = runs.indexWhere((item) => item.id == run.id);
    if (index == -1) throw StateError('run not found');
    runs[index] = run;
  }

  @override
  Future<void> deleteRunData(Run run) async {
    runs.removeWhere((item) => item.id == run.id);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/run.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/run_image.dart';

class AddRunUI extends StatefulWidget {
  const AddRunUI({required this.repository, super.key});

  final RunService repository;

  @override
  State<AddRunUI> createState() => _AddRunUIState();
}

class _AddRunUIState extends State<AddRunUI> {
  final _formKey = GlobalKey<FormState>();
  final _runWhereCtrl = TextEditingController();
  final _runPersonCtrl = TextEditingController();
  final _runDistanceCtrl = TextEditingController();

  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _isSaving = false;

  @override
  void dispose() {
    _runWhereCtrl.dispose();
    _runPersonCtrl.dispose();
    _runDistanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _showImageOptions() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('ถ่ายรูปด้วยกล้อง'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('เลือกรูปจากอุปกรณ์'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) await _pickImage(source);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImage = image;
        _imageBytes = bytes;
      });
    } catch (error, stackTrace) {
      debugPrint('Could not select a run image: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage('เลือกรูปภาพไม่สำเร็จ กรุณาลองใหม่');
    }
  }

  Future<void> _saveRun() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final run = Run(
        runWhere: _runWhereCtrl.text.trim(),
        runPerson: _runPersonCtrl.text.trim(),
        runDistance: int.parse(_runDistanceCtrl.text.trim()),
        imageBytes: _imageBytes,
      );
      await widget.repository.insertRunData(run, image: _pickedImage);
      if (!mounted) return;
      Navigator.of(context).pop('added');
    } catch (error, stackTrace) {
      debugPrint('Could not save a run: $error');
      debugPrintStack(stackTrace: stackTrace);
      _showMessage('บันทึกข้อมูลไม่สำเร็จ กรุณาตรวจสอบการเชื่อมต่อแล้วลองใหม่');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Run Tracker (เพิ่ม)'),
        leading: IconButton(
          tooltip: 'กลับ',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 34, 24, 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: InkWell(
                        onTap: _showImageOptions,
                        child: SizedBox(
                          width: 112,
                          height: 112,
                          child: _imageBytes == null
                              ? const Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 64,
                                  color: Colors.grey,
                                )
                              : RunImage(
                                  imageBytes: _imageBytes,
                                  width: 112,
                                  height: 112,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    _label('วิ่งที่ไหน'),
                    _textField(
                      controller: _runWhereCtrl,
                      hintText: 'เช่น สวนสาธารณะ, สนามกีฬา หรืออื่น ๆ',
                      validator: (value) => _required(value, 'สถานที่วิ่ง'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    _label('วิ่งกับใคร'),
                    _textField(
                      controller: _runPersonCtrl,
                      hintText: 'เช่น เพื่อน ครอบครัว หรือวิ่งคนเดียว',
                      validator: (value) => _required(value, 'ผู้ร่วมวิ่ง'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    _label('ระยะทาง (กม.)'),
                    _textField(
                      controller: _runDistanceCtrl,
                      hintText: 'เช่น 1, 5 หรือ 10',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: _validateDistance,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 30),
                    _actionButton(
                      label: 'บันทึกข้อมูล',
                      color: AppColors.success,
                      onPressed: _isSaving ? null : _saveRun,
                      isLoading: _isSaving,
                    ),
                    const SizedBox(height: 16),
                    _actionButton(
                      label: 'ยกเลิก',
                      color: AppColors.danger,
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop('cancelled'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
          ),
        ),
      );

  Widget _textField({
    required TextEditingController controller,
    required String hintText,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextInputAction? textInputAction,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      validator: validator,
      decoration: InputDecoration(hintText: hintText),
    );
  }

  String? _required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'กรุณากรอก$fieldName';
    }
    return null;
  }

  String? _validateDistance(String? value) {
    final distance = int.tryParse(value?.trim() ?? '');
    if (distance == null || distance <= 0) {
      return 'กรุณากรอกระยะทางเป็นจำนวนเต็มมากกว่า 0';
    }
    return null;
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

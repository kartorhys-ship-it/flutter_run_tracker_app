import 'package:flutter/material.dart';

import '../models/run.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/run_image.dart';
import 'add_run_ui.dart';
import 'update_delete_run_ui.dart';

class ShowAllRunUI extends StatefulWidget {
  const ShowAllRunUI({required this.repository, super.key});

  final RunService repository;

  @override
  State<ShowAllRunUI> createState() => _ShowAllRunUIState();
}

class _ShowAllRunUIState extends State<ShowAllRunUI> {
  List<Run> _runs = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadRuns();
  }

  Future<void> _loadRuns() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final runs = await widget.repository.getRunData();
      if (!mounted) return;
      setState(() {
        _runs = runs;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Could not load runs: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _loadError = 'โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';
        _isLoading = false;
      });
    }
  }

  Future<void> _openAddForm() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => AddRunUI(repository: widget.repository),
      ),
    );
    if (!mounted || result == null) return;
    await _loadRuns();
    _showResultMessage(result);
  }

  Future<void> _openEditForm(Run run) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => UpdateDeleteRunUI(
          repository: widget.repository,
          run: run,
        ),
      ),
    );
    if (!mounted || result == null) return;
    await _loadRuns();
    _showResultMessage(result);
  }

  void _showResultMessage(String result) {
    final action = switch (result) {
      'added' => 'บันทึกข้อมูลเรียบร้อยแล้ว',
      'updated' => 'แก้ไขข้อมูลเรียบร้อยแล้ว',
      'deleted' => 'ลบข้อมูลเรียบร้อยแล้ว',
      'updated_with_cleanup_warning' =>
        'แก้ไขข้อมูลแล้ว แต่ลบรูปเดิมใน Storage ไม่สำเร็จ',
      'deleted_with_cleanup_warning' =>
        'ลบข้อมูลแล้ว แต่ลบรูปใน Storage ไม่สำเร็จ',
      _ => 'เสร็จเรียบร้อยแล้ว',
    };
    final message = widget.repository.isDemoMode
        ? '$action (โหมดตัวอย่าง: ข้อมูลจะหายเมื่อปิดแอป)'
        : action;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Run Tracker')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddForm,
        tooltip: 'เพิ่มข้อมูลการวิ่ง',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const SizedBox(height: 24),
                Image.asset(
                  'assets/images/logo_v2.png',
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                const Text(
                  'วิ่งกันเถอะ',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.repository.isDemoMode) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'โหมดตัวอย่าง · ข้อมูลจะหายเมื่อปิดแอป',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Expanded(child: _buildRunList()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRunList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadRuns,
              icon: const Icon(Icons.refresh),
              label: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    if (_runs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.directions_run_rounded,
                size: 48,
                color: AppColors.navy.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 12),
              const Text(
                'ยังไม่มีบันทึกการวิ่ง',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                'เริ่มบันทึกการวิ่งครั้งแรกของคุณได้เลย',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRuns,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        itemCount: _runs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _buildRunCard(_runs[index], index),
      ),
    );
  }

  Widget _buildRunCard(Run run, int index) {
    return Card(
      color: index.isEven ? AppColors.paleGreen : AppColors.paleGray,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () => _openEditForm(run),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: RunImage(
            imageUrl: run.imageUrl,
            imageBytes: run.imageBytes,
            width: 46,
            height: 46,
          ),
        ),
        title: Text(
          'วิ่งที่ไหน: ${run.runWhere}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'วิ่งไปเท่าไหร่: ${run.runDistance} กม.',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const CircleAvatar(
          radius: 12,
          backgroundColor: AppColors.danger,
          child: Icon(Icons.info_outline, size: 16, color: Colors.white),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';

import '../models/announcement.dart';
import '../services/announce_service.dart';

class AnnounceFormScreen extends StatefulWidget {
  final Announcement? existing;

  const AnnounceFormScreen({super.key, this.existing});

  @override
  State<AnnounceFormScreen> createState() => _AnnounceFormScreenState();
}

class _AnnounceFormScreenState extends State<AnnounceFormScreen> {
  final _service = AnnounceService();
  late final TextEditingController _titleController;
  late final TextEditingController _contentsController;
  final List<File> _pickedFiles = [];

  bool _saving = false;
  String? _error;
  int _statusId = 1;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.existing?.announceTitle ?? '');
    _contentsController =
        TextEditingController(text: widget.existing?.announceContents ?? '');
    _statusId = widget.existing?.announceStatusId ?? 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) {
      setState(() => _pickedFiles.add(File(picked.path)));
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final contents = _contentsController.text.trim();

    if (title.isEmpty || contents.isEmpty) {
      setState(() => _error = 'Title and contents are required.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      if (_isEdit) {
        await _service.update(
          widget.existing!.announceId,
          title: title,
          contents: contents,
          statusId: _statusId,
        );
      } else {
        await _service.create(
          title: title,
          contents: contents,
          attachments: _pickedFiles,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          _isEdit ? 'แก้ไขข่าวสาร' : 'เพิ่มข่าวสาร',
          style: const TextStyle(
            color: CupertinoColors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saving ? null : _save,
          child: _saving
              ? const CupertinoActivityIndicator()
              : const Text(
                  'บันทึก',
                  style: TextStyle(
                    color: CupertinoColors.activeBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title Label
            const Text(
              'ชื่อเรื่องประกาศ',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black, // Changed to black
              ),
            ),
            const SizedBox(height: 6),

            // Title TextField
            CupertinoTextField(
              controller: _titleController,
              placeholder: 'Announcement title',
              placeholderStyle: const TextStyle(
                color: CupertinoColors.systemGrey3,
                fontSize: 16,
              ),
              style: const TextStyle(
                color: CupertinoColors.black, // Text color
                fontSize: 16,
              ),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CupertinoColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: CupertinoColors.systemGrey4,
                  width: 1,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Contents Label
            const Text(
              'เนื้อหา',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black, // Changed to black
              ),
            ),
            const SizedBox(height: 6),

            // Contents TextField
            CupertinoTextField(
              controller: _contentsController,
              placeholder: 'Write the announcement...',
              placeholderStyle: const TextStyle(
                color: CupertinoColors.systemGrey3,
                fontSize: 16,
              ),
              style: const TextStyle(
                color: CupertinoColors.black, // Text color
                fontSize: 16,
                height: 1.4,
              ),
              padding: const EdgeInsets.all(14),
              minLines: 6,
              maxLines: 12,
              decoration: BoxDecoration(
                color: CupertinoColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: CupertinoColors.systemGrey4,
                  width: 1,
                ),
              ),
            ),

            if (_isEdit) ...[
              const SizedBox(height: 16),
              const Text(
                'สถานะ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: CupertinoColors.black, // Changed to black
                ),
              ),
              const SizedBox(height: 6),
              CupertinoSlidingSegmentedControl<int>(
                groupValue: _statusId,
                children: const {
                  1: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: CupertinoColors.activeBlue,
                      ),
                    ),
                  ),
                  0: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      'Cancelled',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: CupertinoColors.activeBlue,
                      ),
                    ),
                  ),
                },
                onValueChanged: (value) =>
                    setState(() => _statusId = value ?? 1),
              ),
            ],

            if (!_isEdit) ...[
              const SizedBox(height: 16),
              const Text(
                'ไฟล์แนบประกาศ (optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: CupertinoColors.black, // Changed to black
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._pickedFiles.asMap().entries.map((entry) {
                    final index = entry.key;
                    final file = entry.value;
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            file,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _pickedFiles.removeAt(index)),
                            child: Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: CupertinoColors.destructiveRed,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.xmark,
                                size: 14,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGrey5,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: CupertinoColors.systemGrey4,
                          width: 1,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: const Icon(
                        CupertinoIcons.add,
                        color: CupertinoColors.secondaryLabel,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CupertinoColors.destructiveRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: CupertinoColors.destructiveRed,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

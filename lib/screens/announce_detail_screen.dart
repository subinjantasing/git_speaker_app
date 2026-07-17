import 'package:flutter/cupertino.dart';

import '../config/app_config.dart';
import '../models/announcement.dart';
import '../services/announce_service.dart';
import '../services/session_manager.dart';
import 'announce_form_screen.dart';

class AnnounceDetailScreen extends StatefulWidget {
  final int announceId;

  const AnnounceDetailScreen({super.key, required this.announceId});

  @override
  State<AnnounceDetailScreen> createState() => _AnnounceDetailScreenState();
}

class _AnnounceDetailScreenState extends State<AnnounceDetailScreen> {
  final _service = AnnounceService();

  Announcement? _announcement;
  bool _loading = true;
  String? _error;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final item = await _service.detail(widget.announceId);
      if (!mounted) return;
      setState(() => _announcement = item);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool get _isOwner {
    final phone = SessionManager.instance.staff?['phone'];
    return phone != null &&
        _announcement != null &&
        phone == _announcement!.phone;
  }

  void _showError(String message) {
    if (!mounted) return;
    showCupertinoDialog(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Cancel announcement?'),
        content: const Text(
            'This marks the announcement as cancelled. It won\'t be deleted permanently.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Keep it'),
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Cancel it'),
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _service.delete(widget.announceId);
      _changed = true;
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _openEdit() async {
    if (_announcement == null) return;
    final updated = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(
        builder: (_) => AnnounceFormScreen(existing: _announcement),
      ),
    );
    if (updated == true) {
      _changed = true;
      _load();
    }
  }

  void _showActions() {
    showCupertinoModalPopup(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(sheetContext);
              _openEdit();
            },
            child: const Text('Edit'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(sheetContext);
              _confirmDelete();
            },
            child: const Text('Cancel announcement'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(sheetContext),
          child: const Text('Close'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        Navigator.pop(context, _changed);
      },
      child: CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(
          middle: const Text(
            'ข่าวสารข้าวออการ์นิค',
            style: TextStyle(
              color: CupertinoColors.black, // Set text to black
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: _isOwner
              ? CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _showActions,
                  child: const Icon(CupertinoIcons.ellipsis_circle),
                )
              : null,
        ),
        child: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CupertinoActivityIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: CupertinoColors.destructiveRed),
              ),
              const SizedBox(height: 12),
              CupertinoButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final item = _announcement!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Title
        Text(
          item.announceTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: CupertinoColors.black, // กำหนดสีดำ
          ),
        ),
        const SizedBox(height: 6),

        // Author and Date
        Text(
          '${item.authorName} · ${item.announceCratedDate}',
          style: const TextStyle(
            color: CupertinoColors.secondaryLabel,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),

        // Status Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: item.isActive
                ? CupertinoColors.activeGreen.withValues(alpha: 0.15)
                : CupertinoColors.systemGrey.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            item.announceStatusDescription ?? '',
            style: TextStyle(
              fontSize: 12,
              color: item.isActive
                  ? CupertinoColors.activeGreen
                  : CupertinoColors.systemGrey,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Content Container - Fixed for better readability
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6, // เปลี่ยนเป็นสีเทาอ่อน
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: CupertinoColors.systemGrey4,
              width: 1,
            ),
          ),
          child: Text(
            item.announceContents ?? '',
            style: const TextStyle(
              fontSize: 16, // เพิ่มขนาด
              height: 1.6, // เพิ่มระยะห่างบรรทัด
              color: CupertinoColors.black, // กำหนดสีดำ
              fontWeight: FontWeight.w400,
            ),
          ),
        ),

        if (item.attachments.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Attachments',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: CupertinoColors.black,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: item.attachments.map((path) {
              final url = '${AppConfig.baseUrl}/$path';
              final lower = path.toLowerCase();
              final isImage = lower.endsWith('.jpg') ||
                  lower.endsWith('.jpeg') ||
                  lower.endsWith('.png') ||
                  lower.endsWith('.gif');
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: isImage
                    ? Image.network(
                        url,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 100,
                            height: 100,
                            color: CupertinoColors.systemGrey5,
                            child: const Icon(
                              CupertinoIcons.photo,
                              size: 32,
                              color: CupertinoColors.systemGrey,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 100,
                        height: 100,
                        color: CupertinoColors.systemGrey5,
                        child: const Icon(
                          CupertinoIcons.doc,
                          size: 32,
                          color: CupertinoColors.systemGrey,
                        ),
                      ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

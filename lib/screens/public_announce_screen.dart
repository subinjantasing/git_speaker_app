import 'package:flutter/cupertino.dart';
import 'package:speaker_app/config/app_config.dart';

import '../models/announcement.dart';
import '../services/announce_service.dart';
import 'announce_detail_screen.dart';
import 'login_screen.dart';
import 'help_screen.dart'; // Add this import

/// The app's public home page — visible to anyone, no login required.
/// Shows only active (announceStatusId = 1) announcements. Logging in
/// (via the button in the top-right corner) is only needed to create or
/// manage announcements.
class PublicAnnounceScreen extends StatefulWidget {
  const PublicAnnounceScreen({super.key});

  @override
  State<PublicAnnounceScreen> createState() => _PublicAnnounceScreenState();
}

class _PublicAnnounceScreenState extends State<PublicAnnounceScreen> {
  final _service = AnnounceService();
  final _searchController = TextEditingController();

  List<Announcement> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _service.list(
        status: 1, // active announcements only
        keyword: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openLogin() {
    Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openHelp() {
    Navigator.of(context).push(
      CupertinoPageRoute(builder: (_) => const HelpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text(
          AppConfig.labelTitle,
          style: TextStyle(
            color: CupertinoColors.black, // Set text to black
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Help Button
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _openHelp,
              child: const Icon(
                CupertinoIcons.question_circle,
                color: CupertinoColors.activeBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 8),
            // Login Button
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _openLogin,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: CupertinoColors.inactiveGray,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.lock_fill,
                      color: CupertinoColors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: CupertinoSearchTextField(
                controller: _searchController,
                onSubmitted: (_) => _load(),
              ),
            ),
            Expanded(child: _buildBody()),
            const SizedBox(
              height: 10,
            ),
            const Text(
              AppConfig.labelFooter,
              style: TextStyle(color: CupertinoColors.secondaryLabel),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CupertinoActivityIndicator(),
      );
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
    if (_items.isEmpty) {
      return const Center(
        child: Text(
          'No announcements right now',
          style: TextStyle(color: CupertinoColors.secondaryLabel),
        ),
      );
    }
    return CustomScrollView(
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: _load),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = _items[index];
                return _PublicAnnounceCard(
                  announcement: item,
                  onTap: () {
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                        builder: (_) =>
                            AnnounceDetailScreen(announceId: item.announceId),
                      ),
                    );
                  },
                );
              },
              childCount: _items.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}

class _PublicAnnounceCard extends StatelessWidget {
  final Announcement announcement;
  final VoidCallback onTap;

  const _PublicAnnounceCard({required this.announcement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    announcement.announceTitle,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((announcement.announceContents ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      announcement.announceContents!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: CupertinoColors.label,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${announcement.authorName} · ${announcement.announceCratedDate}',
                    style: const TextStyle(
                        fontSize: 12, color: CupertinoColors.secondaryLabel),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(CupertinoIcons.chevron_forward,
                size: 16, color: CupertinoColors.systemGrey3),
          ],
        ),
      ),
    );
  }
}

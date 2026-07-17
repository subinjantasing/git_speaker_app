import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Divider;
import 'package:image_picker/image_picker.dart';

import '../config/app_config.dart';
import '../models/staff.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import 'profile_edit_screen.dart';
import 'public_announce_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileService = ProfileService();
  final _authService = AuthService();

  Staff? _staff;
  bool _loading = true;
  bool _uploading = false;
  bool _loggingOut = false;
  String? _error;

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
      final staff = await _profileService.getProfile();
      if (!mounted) return;
      setState(() => _staff = staff);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changePhoto() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      await _profileService.uploadProfileImage(File(picked.path));
      await _load();
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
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

  Future<void> _logout() async {
    if (_loggingOut) return;

    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('ออกจากโปรแกรม ?'),
        content: const Text(
          'คุณต้องการออกจากระบบใช่หรือไม่?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Exit'),
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _loggingOut = true);
    try {
      await _authService.logout();
    } catch (_) {
      // AuthService.logout() always clears the local session in its
      // `finally` block regardless of whether the server call succeeded,
      // so we still log the user out locally even if the network request
      // failed or timed out — no point stranding them on this screen.
    }

    if (!mounted) return;
    // rootNavigator: true is required here: ProfileScreen lives inside a
    // CupertinoTabView, which creates its own nested Navigator per tab.
    // Without rootNavigator, this would only replace the Profile tab's
    // stack, leaving the tab bar (and the other tab's state) behind.
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      CupertinoPageRoute(builder: (_) => const PublicAnnounceScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text(
          AppConfig.labelAdminProfile,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: CupertinoColors.black,
          ),
        ),
      ),
      child: SafeArea(
        child: _loading
            ? const Center(child: CupertinoActivityIndicator())
            : _error != null
                ? Center(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: CupertinoColors.destructiveRed,
                        fontSize: 16,
                      ),
                    ),
                  )
                : _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    final staff = _staff!;
    final imageUrl = staff.imageFilePath != null
        ? '${AppConfig.baseUrl}/${staff.imageFilePath}'
        : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile Header Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: CupertinoColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Profile Image
              Center(
                child: GestureDetector(
                  onTap: _uploading ? null : _changePhoto,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CupertinoColors.systemGrey5,
                          image: imageUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(imageUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: imageUrl == null
                            ? const Icon(
                                CupertinoIcons.person_fill,
                                size: 44,
                                color: CupertinoColors.systemGrey,
                              )
                            : null,
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: CupertinoColors.activeBlue,
                          shape: BoxShape.circle,
                        ),
                        child: _uploading
                            ? const CupertinoActivityIndicator(
                                color: CupertinoColors.white, radius: 8)
                            : const Icon(
                                CupertinoIcons.camera_fill,
                                size: 14,
                                color: CupertinoColors.white,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Full Name
              Text(
                staff.fullName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: CupertinoColors.black,
                ),
              ),
              const SizedBox(height: 4),

              // Phone
              Text(
                staff.phone,
                style: const TextStyle(
                  color: CupertinoColors.secondaryLabel,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Menu Section
        Container(
          decoration: BoxDecoration(
            color: CupertinoColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Edit Profile
              CupertinoButton(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                onPressed: () async {
                  final updated = await Navigator.of(context).push<bool>(
                    CupertinoPageRoute(
                      builder: (_) => ProfileEditScreen(staff: staff),
                    ),
                  );
                  if (updated == true) _load();
                },
                child: const Row(
                  children: [
                    Icon(
                      CupertinoIcons.pencil,
                      color: CupertinoColors.activeBlue,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'แก้ไขโปรไฟล์',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: CupertinoColors.black,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_forward,
                      color: CupertinoColors.systemGrey3,
                      size: 18,
                    ),
                  ],
                ),
              ),

              // Divider
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
              ),

              // Logout
              CupertinoButton(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                onPressed: _logout,
                child: Row(
                  children: [
                    _loggingOut
                        ? const CupertinoActivityIndicator()
                        : const Icon(
                            CupertinoIcons.square_arrow_right,
                            color: CupertinoColors.destructiveRed,
                            size: 24,
                          ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'ออกจากโปรแกรม',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: CupertinoColors.destructiveRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          AppConfig.labelFooter,
          style: TextStyle(
            color: CupertinoColors.secondaryLabel,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  // Widget _buildBody() {
  //   final staff = _staff!;
  //   final imageUrl = staff.imageFilePath != null
  //       ? '${AppConfig.baseUrl}/${staff.imageFilePath}'
  //       : null;

  //   return ListView(
  //     padding: const EdgeInsets.all(16),
  //     children: [
  //       // Profile Image
  //       Center(
  //         child: GestureDetector(
  //           onTap: _uploading ? null : _changePhoto,
  //           child: Stack(
  //             alignment: Alignment.bottomRight,
  //             children: [
  //               Container(
  //                 width: 96,
  //                 height: 96,
  //                 decoration: BoxDecoration(
  //                   shape: BoxShape.circle,
  //                   color: CupertinoColors.systemGrey5,
  //                   image: imageUrl != null
  //                       ? DecorationImage(
  //                           image: NetworkImage(imageUrl),
  //                           fit: BoxFit.cover,
  //                         )
  //                       : null,
  //                 ),
  //                 child: imageUrl == null
  //                     ? const Icon(
  //                         CupertinoIcons.person_fill,
  //                         size: 44,
  //                         color: CupertinoColors.systemGrey,
  //                       )
  //                     : null,
  //               ),
  //               Container(
  //                 padding: const EdgeInsets.all(6),
  //                 decoration: const BoxDecoration(
  //                   color: CupertinoColors.activeBlue,
  //                   shape: BoxShape.circle,
  //                 ),
  //                 child: _uploading
  //                     ? const CupertinoActivityIndicator(
  //                         color: CupertinoColors.white, radius: 8)
  //                     : const Icon(
  //                         CupertinoIcons.camera_fill,
  //                         size: 14,
  //                         color: CupertinoColors.white,
  //                       ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 12),

  //       // Full Name
  //       Center(
  //         child: Text(
  //           staff.fullName,
  //           style: const TextStyle(
  //             fontSize: 20,
  //             fontWeight: FontWeight.bold,
  //             color: CupertinoColors.black,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 4),

  //       // Phone
  //       Center(
  //         child: Text(
  //           staff.phone,
  //           style: const TextStyle(
  //             color: CupertinoColors.secondaryLabel,
  //             fontSize: 16,
  //           ),
  //         ),
  //       ),
  //       const SizedBox(height: 24),

  //       // Menu List
  //       CupertinoListSection.insetGrouped(
  //         children: [
  //           CupertinoListTile(
  //             title: const Text(
  //               'แก้ไขโปรไฟล์',
  //               style: TextStyle(
  //                 fontSize: 16,
  //                 fontWeight: FontWeight.w500,
  //                 color: CupertinoColors.black, // กำหนดสีดำ
  //               ),
  //             ),
  //             leading: const Icon(
  //               CupertinoIcons.pencil,
  //               color: CupertinoColors.activeBlue,
  //               size: 22,
  //             ),
  //             trailing: const CupertinoListTileChevron(),
  //             onTap: () async {
  //               final updated = await Navigator.of(context).push<bool>(
  //                 CupertinoPageRoute(
  //                   builder: (_) => ProfileEditScreen(staff: staff),
  //                 ),
  //               );
  //               if (updated == true) _load();
  //             },
  //           ),
  //           CupertinoListTile(
  //             title: const Text(
  //               'ออกจากโปรแกรม',
  //               style: TextStyle(
  //                 fontSize: 16,
  //                 fontWeight: FontWeight.w500,
  //                 color: CupertinoColors.destructiveRed, // สีแดง
  //               ),
  //             ),
  //             leading: _loggingOut
  //                 ? const CupertinoActivityIndicator()
  //                 : const Icon(
  //                     CupertinoIcons.square_arrow_right,
  //                     color: CupertinoColors.destructiveRed,
  //                     size: 22,
  //                   ),
  //             onTap: _logout,
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 24),

  //       const Text(
  //         AppConfig.labelFooter,
  //         style: TextStyle(
  //           color: CupertinoColors.secondaryLabel,
  //           fontSize: 12,
  //         ),
  //         textAlign: TextAlign.center,
  //       ),
  //     ],
  //   );
  // }
}

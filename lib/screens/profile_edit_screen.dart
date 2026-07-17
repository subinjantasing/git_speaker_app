import 'package:flutter/cupertino.dart';

import '../models/staff.dart';
import '../services/profile_service.dart';

class ProfileEditScreen extends StatefulWidget {
  final Staff staff;

  const ProfileEditScreen({super.key, required this.staff});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _service = ProfileService();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  final _passwordController = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.staff.firstName);
    _lastNameController = TextEditingController(text: widget.staff.lastName);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.updateProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        password:
            _passwordController.text.isEmpty ? null : _passwordController.text,
      );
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
        middle: const Text(
          'แก้ไขโปรไฟล์',
          style: TextStyle(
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
            // First Name Label
            const Text(
              'ชื่อ',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black, // Changed to black
              ),
            ),
            const SizedBox(height: 6),

            // First Name TextField
            CupertinoTextField(
              controller: _firstNameController,
              placeholder: 'Enter your first name',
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

            // Last Name Label
            const Text(
              'สกุล',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black, // Changed to black
              ),
            ),
            const SizedBox(height: 6),

            // Last Name TextField
            CupertinoTextField(
              controller: _lastNameController,
              placeholder: 'Enter your last name',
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

            // Password Label
            const Text(
              'รหัสผ่านใหม่ (optional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: CupertinoColors.black, // Changed to black
              ),
            ),
            const SizedBox(height: 6),

            // Password TextField
            CupertinoTextField(
              controller: _passwordController,
              obscureText: true,
              placeholder: 'Leave blank to keep current password',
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

            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CupertinoColors.destructiveRed.withOpacity(0.1),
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

import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart'; // Add this dependency

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _showHelpDetail(BuildContext context, String title, String content) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('ตกลง'),
          ),
        ],
      ),
    );
  }

  Future<void> _openEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'subin.jantasig@gmail.com',
      query: 'subject=Help Request',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  Future<void> _openWebsite() async {
    final Uri url = Uri.parse('https://kwannamom.com');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text(
          'ช่วยเหลือ',
          style: TextStyle(
            color: CupertinoColors.black, // Set text to black
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        previousPageTitle: 'ย้อนกลับ',
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHelpItem(
              icon: CupertinoIcons.book,
              title: 'วิธีการใช้งาน',
              description: 'เรียนรู้วิธีใช้แอพพลิเคชั่น',
              onTap: () => _showHelpDetail(
                context,
                'วิธีการใช้งาน',
                '1. ดูข่าวสาร: เลื่อนดูประกาศต่างๆ บนหน้าแรก\n'
                    '2. ค้นหา: ใช้ช่องค้นหาที่ด้านบน\n'
                    '3. รายละเอียด: แตะที่ประกาศเพื่อดูรายละเอียด\n'
                    '4. เข้าสู่ระบบ: แตะปุ่ม Login เพื่อจัดการประกาศ',
              ),
            ),
            _buildHelpItem(
              icon: CupertinoIcons.question_circle,
              title: 'คำถามที่พบบ่อย',
              description: 'คำถามและคำตอบที่พบบ่อย',
              onTap: () => _showHelpDetail(
                context,
                'คำถามที่พบบ่อย',
                'Q: ฉันจะสร้างประกาศได้อย่างไร?\n'
                    'A: คุณต้องเข้าสู่ระบบก่อน แล้วจึงสร้างประกาศได้\n\n'
                    'Q: ประกาศหายไปไหน?\n'
                    'A: เฉพาะประกาศที่เผยแพร่แล้วเท่านั้นที่แสดง\n\n'
                    'Q: ลืมรหัสผ่าน?\n'
                    'A: ติดต่อผู้ดูแลระบบเพื่อรีเซ็ตรหัสผ่าน',
              ),
            ),
            _buildHelpItem(
              icon: CupertinoIcons.envelope,
              title: 'ติดต่อเรา',
              description: 'ช่องทางการติดต่อทีมงาน',
              onTap: () => showCupertinoModalPopup(
                context: context,
                builder: (context) => CupertinoActionSheet(
                  title: const Text('ติดต่อเรา'),
                  message: const Text('เลือกช่องทางที่ต้องการติดต่อ'),
                  actions: [
                    CupertinoActionSheetAction(
                      onPressed: () {
                        Navigator.pop(context);
                        _openEmail();
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.envelope, size: 20),
                          SizedBox(width: 8),
                          Text('ส่งอีเมล'),
                        ],
                      ),
                    ),
                    CupertinoActionSheetAction(
                      onPressed: () {
                        Navigator.pop(context);
                        _openWebsite();
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.globe, size: 20),
                          SizedBox(width: 8),
                          Text('เยี่ยมชมเว็บไซต์'),
                        ],
                      ),
                    ),
                  ],
                  cancelButton: CupertinoActionSheetAction(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('ยกเลิก'),
                  ),
                ),
              ),
            ),
            _buildHelpItem(
              icon: CupertinoIcons.info,
              title: 'เกี่ยวกับแอพ',
              description: 'เวอร์ชัน 1.0.0',
              onTap: () => showCupertinoDialog(
                context: context,
                builder: (context) => CupertinoAlertDialog(
                  title: const Text('เกี่ยวกับแอพ'),
                  content: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('แอพพลิเคชั่นข่าวสาร'),
                      SizedBox(height: 8),
                      Text(
                        'เวอร์ชัน 1.0.0',
                        style: TextStyle(
                          color: CupertinoColors.systemGrey,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '© 2024 All rights reserved',
                        style: TextStyle(
                          color: CupertinoColors.systemGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('ตกลง'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CupertinoColors.systemGrey4),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.all(16),
        onPressed: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: CupertinoColors.activeBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: CupertinoColors.activeBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_right,
              color: CupertinoColors.systemGrey,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

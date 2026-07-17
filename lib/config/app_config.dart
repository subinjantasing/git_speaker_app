/// Backend connection settings.
///
/// The PHP backend (speaker_web) lives in your Laragon www folder and is
/// served at the project root, e.g. http://localhost/speaker_web.
///
/// Pick the right value for where you're running the app:
///   - Android emulator  -> http://10.0.2.2/speaker_web
///     (10.0.2.2 is the emulator's alias for your host machine's localhost)
///   - iOS simulator     -> http://localhost/speaker_web
///   - Physical device   -> http://<your-computer's-LAN-IP>/speaker_web
///     (phone and computer must be on the same Wi-Fi network)
class AppConfig {
  AppConfig._();

  static const String baseUrl = 'http://192.168.1.143/speaker_web';
  static const String labelFooter =
      "Copyright © Kwannamom.com @2026,\nAll right reserved.";
  static const String labelLogin = "Authentication By Admin.";
  static const String labelTitle = "ข่าวสารข้าวออการ์นิค.";
  static const String labelCaption = "จัดการข่าวสาร.";
  static const String labelAdminProfile = "จัดการโพรไฟล์.";
  static const String lableOrganize =
      "เครือข่ายวิสาหกิจชุมชนเกษตรกรรมยั่งยืนน้ำอ้อม\n82 หมู่ 10 บ้านศิริพัฒนา ตำบลน้ำอ้อม อำเภอค้อวัง จังหวัดยโสธร 35160\nโทรศัพท์ : 045-756980, มือถือ : 0862644031, 0924626955,";
}

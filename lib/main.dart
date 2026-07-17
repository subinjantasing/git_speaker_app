import 'package:flutter/cupertino.dart';
import 'package:speaker_app/utils/app_theme.dart';

import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpeakerApp());
}

class SpeakerApp extends StatelessWidget {
  const SpeakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'ข่าวสาร',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.cupertinoTheme, // Remove 'const' here
      home: SplashScreen(),
    );
  }
}

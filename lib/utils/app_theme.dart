import 'package:flutter/cupertino.dart';

class AppTheme {
  static const String fontFamily = 'THSarabunNew';

  static const CupertinoThemeData cupertinoTheme = CupertinoThemeData(
    primaryColor: CupertinoColors.activeBlue,
    brightness: Brightness.light,
    scaffoldBackgroundColor: CupertinoColors.systemGroupedBackground,
    textTheme: CupertinoTextThemeData(
      textStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        inherit: false, // Add this to prevent inheritance issues
      ),
      navTitleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        inherit: false,
      ),
      navLargeTitleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        inherit: false,
      ),
      tabLabelTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        inherit: false,
      ),
      actionTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        inherit: false,
      ),
    ),
  );
}

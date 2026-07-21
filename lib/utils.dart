import 'package:drive_mate_poc_1/app_ctrl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const String baseUrl = 'http://10.0.2.2:8080';

Map<String, String> get authHeader => {
  'Authorization': 'Bearer ${appCtrl.token}',
};

extension QT on TextStyle {
  TextStyle get cw => copyWith(color: CupertinoColors.white);

  TextStyle get t12 => copyWith(fontSize: 12);

  TextStyle get t16 => copyWith(fontSize: 16);
  TextStyle get t18 => copyWith(fontSize: 18);

  TextStyle get t20 => copyWith(fontSize: 20);

  TextStyle get t24 => copyWith(fontSize: 24);

  TextStyle get t32 => copyWith(fontSize: 32);

  TextStyle get b => copyWith(fontWeight: .bold);
}

extension QB on BuildContext {
  go(Widget page) =>
      Navigator.push(this, MaterialPageRoute(builder: (context) => page));

  back() => Navigator.pop(this);

  snack(String m) =>
      ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(m)));
}

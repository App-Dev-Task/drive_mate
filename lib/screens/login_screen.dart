import 'dart:convert';

import 'package:drive_mate_poc_1/app_ctrl.dart';
import 'package:drive_mate_poc_1/main.dart';
import 'package:drive_mate_poc_1/screens/choose_car_screen.dart';
import 'package:drive_mate_poc_1/utils.dart';
import 'package:drive_mate_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool check = false;
  String? error1;
  String? error2;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      child: SingleChildScrollView(
        child: Column(
          spacing: 24,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18.0),
              child: Row(
                spacing: 12,
                mainAxisAlignment: .center,
                children: [
                  Icon(Icons.hub_outlined, color: brown, size: 58),
                  Text('Drive Mate', style: TextStyle().cw.b.t32),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Column(
                spacing: 12,
                children: [
                  Image.asset(
                    'assets/images/red car.png',
                    fit: .fitWidth,
                    width: .infinity,
                  ),

                  Text('로그인 정보를 입력하세요.', style: TextStyle().t16.cw),

                  SizedBox(),

                  TextField(
                    controller: email,
                    decoration: InputDecoration(
                      contentPadding: .symmetric(vertical: 16, horizontal: 24),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(Icons.person, color: Colors.grey),
                      hintText: 'Username',
                      errorText: error1,
                    ),
                  ),
                  TextField(
                    controller: password,
                    decoration: InputDecoration(
                      contentPadding: .symmetric(vertical: 16, horizontal: 24),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: Icon(Icons.lock, color: Colors.grey),
                      hintText: 'Password',
                      errorText: error2,
                    ),
                  ),

                  Row(
                    spacing: 12,
                    children: [
                      Theme(
                        data: ThemeData(useMaterial3: false),
                        child: Switch(
                          activeThumbColor: brown,
                          activeTrackColor: brown,
                          value: check,
                          onChanged: (value) {
                            setState(() {
                              check = !check;
                            });
                          },
                        ),
                      ),

                      Text('Remember', style: TextStyle().t16.cw),
                    ],
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                      ),
                      backgroundColor: red,
                      padding: .symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      if (email.text.trim().length < 4) {
                        error1 = '필수, 4자 이상, 공백 불가';
                      } else {
                        error1 = null;
                      }
                      if (password.text.trim().length < 4) {
                        error2 = '필수, 4자 이상';
                      } else {
                        error2 = null;
                      }
                      setState(() {});

                      if (error2 == null && error1 == null) {
                        post(
                          Uri.parse('$baseUrl/authenticate/signin'),
                          headers: {
                            'Content-Type': 'application/x-www-form-urlencoded',
                          },
                          body: {
                            'mberId': email.text,
                            'mberPassword': password.text,
                          },
                        ).then((value) {
                          final body = jsonDecode(value.body);
                          print(body);

                          if (value.statusCode == 200) {
                            appCtrl.token = body['DATA']['token'];
                            context.go(ChooseCarScreen());
                          }
                          if (body['MSG'] != null) context.snack(body['MSG']);
                        });
                      }
                    },
                    child: Row(
                      mainAxisAlignment: .center,
                      children: [Text('0Sign In', style: TextStyle().cw.t16.b)],
                    ),
                  ),
                ],
              ),
            ),

            Container(
              width: .infinity,
              decoration: BoxDecoration(color: Color(0xff141414)),
              padding: .symmetric(horizontal: 38, vertical: 24),
              child: Column(
                spacing: 12,
                mainAxisAlignment: .center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                      ),
                      backgroundColor: Color(0xff7D7D7D),
                      padding: .symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      context.snack('Sign Up 서비스는 준비중에 있습니다.');
                    },
                    child: Row(
                      mainAxisAlignment: .center,
                      children: [Text('Sign Up', style: TextStyle().cw.t16.b)],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                      ),
                      backgroundColor: Colors.white,
                      padding: .symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      context.snack('Password Reset 서비스는 준비중에 있습니다.');
                    },
                    child: Row(
                      mainAxisAlignment: .center,
                      children: [
                        Text(
                          'Password Reset',
                          style: TextStyle(color: Colors.black).t16.b,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

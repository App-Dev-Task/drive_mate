import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drive_mate_poc_1/app_ctrl.dart';
import 'package:drive_mate_poc_1/models/car_model.dart';
import 'package:drive_mate_poc_1/screens/base_screen.dart';
import 'package:drive_mate_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';

import '../main.dart';
import '../utils.dart';

final ValueNotifier<int> _ticker = ValueNotifier(0);

class ChooseCarScreen extends StatefulWidget {
  const ChooseCarScreen({super.key});

  @override
  State<ChooseCarScreen> createState() => _ChooseCarScreenState();
}

class _ChooseCarScreenState extends State<ChooseCarScreen> {
  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      child: ValueListenableBuilder(
        valueListenable: _ticker,
        builder: (context, value, child) {
          return FutureBuilder<List<CarModel>>(
            future: get(Uri.parse('$baseUrl/car'), headers: authHeader).then((
              value,
            ) {
              final body = jsonDecode(value.body);
              print(body);
              if (value.statusCode == 200) {
                return (body['DATA'] as List)
                    .map((e) => CarModel.fromJson(e))
                    .toList();
              }
              context.snack(body['MSG']);
              return [];
            }),
            builder: (context, snapshot) {
              if (snapshot.connectionState == .waiting) {
                return Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data;

              if (data == null || data.isEmpty) return _NoCar();

              return _YesCar(data: data);
            },
          );
        },
      ),
    );
  }
}

class _YesCar extends StatefulWidget {
  const _YesCar({super.key, required this.data});

  final List<CarModel> data;

  @override
  State<_YesCar> createState() => _YesCarState();
}

class _YesCarState extends State<_YesCar> {
  int index = 0;

  bool remember = false;

  @override
  Widget build(BuildContext context) {
    final car = widget.data[index];

    print(car.carNm);

    print(widget.data);

    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: .spaceAround,
            children: [
              Row(
                mainAxisAlignment: .center,
                spacing: 12,
                children: [
                  Icon(Icons.hub_outlined, color: brown, size: 42),
                  Text('Drive Mate', style: TextStyle().cw.b.t32),
                ],
              ),

              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        index = max(0, index - 1);
                      });
                    },
                    icon: Icon(
                      Icons.arrow_back_ios,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      spacing: 12,
                      children: [
                        Image.network(
                          '$baseUrl${car.imageUrl}',
                          height: 240,
                          width: .infinity,
                          fit: .fitWidth,
                        ),

                        Text(car.carNm, style: TextStyle().cw.b.t24),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        index = min(widget.data.length - 1, index + 1);
                      });
                    },
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              Column(
                spacing: 24,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Theme(
                        data: ThemeData(useMaterial3: false),
                        child: Switch(
                          activeThumbColor: brown,
                          activeTrackColor: brown.withAlpha(100),
                          value: remember,
                          onChanged: (value) {
                            setState(() {
                              remember = !remember;
                            });
                          },
                        ),
                      ),

                      Text('Remember', style: TextStyle().cw.t16),
                    ],
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: red,
                      padding: .symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                      ),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      appCtrl.car = car;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => BaseScreen()),
                        (route) => false,
                      );
                    },
                    child: Row(
                      mainAxisAlignment: .center,
                      children: [Text('이 차량 선택 하기', style: TextStyle().b.t16)],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundBuilder: (context, states, child) => Container(
                        padding: .symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [Colors.black, Colors.white],
                            radius: 28,
                          ),
                        ),
                        child: child,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                      ),
                      padding: .zero,
                      foregroundColor: brown,
                    ),
                    onPressed: () {
                      _BottomSheet().show(context);
                    },
                    child: Row(
                      mainAxisAlignment: .center,
                      children: [Text('차량 등록 하기', style: TextStyle().b.t16)],
                    ),
                  ),
                ],
              ),

              /*
      ”이 차량 선택 하기” 버튼
      6. “차량 등록 하기” 버튼*/
            ],
          ),

          IgnorePointer(
            child: OverflowBox(
              maxWidth: 500,
              child: Align(
                alignment: .topCenter,
                child: Image.asset('assets/images/cloud1.png'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoCar extends StatefulWidget {
  const _NoCar({super.key});

  @override
  State<_NoCar> createState() => _NoCarState();
}

class _NoCarState extends State<_NoCar> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: .none,
      children: [
        Center(
          child: Column(
            spacing: 24,
            children: [
              SizedBox(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 38.0),
                child: Row(
                  spacing: 12,
                  mainAxisAlignment: .center,
                  children: [
                    Icon(Icons.hub_outlined, color: brown, size: 58),
                    Text('Drive Mate', style: TextStyle().cw.b.t32),
                  ],
                ),
              ),

              SizedBox(height: 58),

              Image.asset(
                'assets/images/no_car.png',
                fit: .fitWidth,
                width: .infinity,
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 38.0,
                  vertical: 24,
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: .circular(12)),
                    backgroundColor: red,
                    padding: .symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    _BottomSheet().show(context);
                  },
                  child: Row(
                    mainAxisAlignment: .center,
                    children: [
                      Text('차량 등록 후 이용하기', style: TextStyle().cw.t16.b),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        OverflowBox(
          maxWidth: 500,
          child: Align(
            alignment: .topCenter,
            child: Transform.translate(
              offset: .new(0, -100),
              child: Image.asset('assets/images/cloud1.png', fit: .fitWidth),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomSheet extends StatefulWidget {
  const _BottomSheet({super.key});

  show(context) => showModalBottomSheet(
    shape: RoundedRectangleBorder(borderRadius: .circular(12)),
    isScrollControlled: true,
    context: context,
    constraints: .tightFor(height: 700),
    builder: (context) => this,
    backgroundColor: .lerp(Colors.grey, Colors.white, .8),
  );

  @override
  State<_BottomSheet> createState() => _BottomSheetState();
}

class _BottomSheetState extends State<_BottomSheet> {
  final name = TextEditingController();
  final number = TextEditingController();

  XFile? image;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      backgroundColor: Colors.white38,
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          spacing: 18,
          children: [
            Row(
              children: [
                Expanded(child: Text('차량등록하기', style: TextStyle().b.t20)),
                IconButton(
                  style: IconButton.styleFrom(
                    minimumSize: .zero,
                    tapTargetSize: .shrinkWrap,
                    padding: .zero,
                    shape: CircleBorder(side: BorderSide()),
                  ),
                  onPressed: () {},
                  icon: Icon(Icons.close, size: 24, color: Colors.black),
                ),
              ],
            ),
            SizedBox(height: 8),
            TextField(
              controller: name,
              decoration: InputDecoration(
                contentPadding: .symmetric(vertical: 16, horizontal: 24),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.directions_car),
                hintText: '차량 이름',
                border: .none,
              ),
            ),
            TextField(
              controller: number,
              decoration: InputDecoration(
                contentPadding: .symmetric(vertical: 16, horizontal: 24),
                filled: true,
                border: .none,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.onetwothree_outlined),
                hintText: '차량 번호',
              ),
            ),

            Expanded(
              child: PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    child: Text('갤러리에서 사진 추가'),
                    onTap: () async {
                      image = await ImagePicker().pickImage(source: .gallery);
                      setState(() {});
                    },
                  ),
                  PopupMenuItem(
                    onTap: () async {
                      image = await ImagePicker().pickImage(source: .camera);
                      setState(() {});
                    },
                    child: Text('카메라에서 사진 추가'),
                  ),

                  /*
                    5. 이미지 영역 클릭으로 팝업 메뉴(갤러리, 카메라)
                    6. 갤러리에서 사진 추가
                    7. 카메라에서 사진 추가*/
                ],
                child: Container(
                  height: 200,
                  width: .infinity,
                  foregroundDecoration: BoxDecoration(
                    image: image == null
                        ? null
                        : DecorationImage(image: FileImage(File(image!.path))),
                  ),
                  decoration: BoxDecoration(color: Colors.white),
                  child: Center(child: Icon(Icons.image_outlined, size: 38)),
                ),
              ),
            ),

            Text(
              '이미지를 선택 해 주세요.\n갤러리 앱 또는 카메가를 이용하실 수 있습니다.',
              style: TextStyle().t16,
              textAlign: .center,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: .circular(12)),
                  backgroundColor: red,
                  padding: .symmetric(vertical: 16),
                ),
                onPressed: () async {
                  final req = MultipartRequest(
                    'POST',
                    Uri.parse('$baseUrl/car'),
                  );

                  req.headers.addAll(authHeader);
                  req.fields.addAll({'carNm': name.text, 'carNo': number.text});

                  if (image != null) {
                    req.files.add(
                      await .fromPath(
                        'file',
                        image!.path,
                        contentType: .parse('image/*'),
                      ),
                    );
                  }
                  Response.fromStream(await req.send()).then((value) {
                    final body = jsonDecode(value.body);

                    print(body);

                    if (value.statusCode == 200) {
                      _ticker.value++;
                      context.back();
                    }

                    context.snack(body['MSG']);
                  });
                },
                child: Row(
                  mainAxisAlignment: .center,
                  children: [Text('차량 등록 후 이용하기', style: TextStyle().cw.t16.b)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

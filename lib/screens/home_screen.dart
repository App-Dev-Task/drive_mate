import 'dart:async';
import 'dart:convert';

import 'package:drive_mate_poc_1/app_ctrl.dart';
import 'package:drive_mate_poc_1/main.dart';
import 'package:drive_mate_poc_1/models/car_model.dart';
import 'package:drive_mate_poc_1/screens/choose_car_screen.dart';
import 'package:drive_mate_poc_1/utils.dart';
import 'package:drive_mate_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart';

enum Weather {
  cloud('cloud', "cloud_24dp_5F6368_FILL0_wght400_GRAD0_opsz24 (1).svg"),
  cloudy_snowing(
    'cloudy_snowing',
    "cloudy_snowing_24dp_5F6368_FILL0_wght400_GRAD0_opsz24.svg",
  ),
  rainy('rainy', "rainy_24dp_5F6368_FILL0_wght400_GRAD0_opsz24.svg"),
  rainy_snow(
    'rainy_snow',
    "rainy_snow_24dp_5F6368_FILL0_wght400_GRAD0_opsz24.svg",
  ),
  sunny('sunny', "sunny_24dp_5F6368_FILL0_wght300_GRAD200_opsz24.svg"),
  thunderstorm(
    'thunderstorm',
    "thunderstorm_24dp_5F6368_FILL0_wght400_GRAD0_opsz24.svg",
  );

  final String v;
  final String p;

  const Weather(this.v, this.p);

  SvgPicture icon({double? size, Color? color}) => SvgPicture.asset(
    'assets/weather/$p',
    color: color,
    width: size,
    height: size,
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ValueNotifier<Color> emerLigColor = ValueNotifier(Colors.white);

  final scroll = ScrollController();

  bool isUpdate = false;

  @override
  void initState() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      emerLigColor.value = timer.tick % 2 == 0 ? Colors.white : red;
    });

    scroll.addListener(() async {
      print(scroll.position.pixels);
      if (scroll.hasClients) {
        if (scroll.position.maxScrollExtent <= scroll.position.pixels) {
          if (isUpdate) return;

          isUpdate = true;

          Timer(Duration(seconds: 3), () {
            isUpdate = false;
          });

          await appCtrl.loadCar(context);
          setState(() {});
        }
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final data = appCtrl.car;

    if (data == null) {
      return BaseScaffold(
        child: Center(child: Text('조회할 수 없습니다.', style: TextStyle().cw)),
      );
    }

    return BaseScaffold(
      backgroundColor: Colors.grey,
      child: SingleChildScrollView(
        controller: scroll,
        physics: AlwaysScrollableScrollPhysics(),
        child: Stack(
          clipBehavior: .none,
          children: [
            Column(
              children: [
                SizedBox(
                  height: 420,
                  child: Stack(
                    children: [
                      Align(
                        alignment: .bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.all(18.0),
                          child: Image.network(
                            baseUrl + data.imageUrl,
                            fit: .fill,
                            width: .infinity,
                            height: 260,
                          ),
                        ),
                      ),

                      Positioned(
                        top: 0,
                        child: OverflowBox(
                          maxWidth: 600,
                          fit: .deferToChild,
                          child: RepeatingAnimationBuilder(
                            repeatMode: .reverse,
                            duration: Durations.extralong1,
                            animatable: CurveTween(
                              curve: Curves.easeInOutCubic,
                            ),
                            child: RepaintBoundary(
                              child: Image.asset(
                                'assets/images/cloud2.png',
                                fit: .fitWidth,
                              ),
                            ),
                            builder: (context, value, child) =>
                                Transform.translate(
                                  offset: .new(0, -200 + 10 * value),
                                  child: child,
                                ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        child: OverflowBox(
                          maxWidth: 600,
                          fit: .deferToChild,
                          child: RepeatingAnimationBuilder(
                            repeatMode: .reverse,
                            duration: Durations.extralong2,
                            animatable: CurveTween(
                              curve: Curves.easeInOutCubic,
                            ),
                            child: RepaintBoundary(
                              child: Image.asset('assets/images/cloud2.png'),
                            ),
                            builder: (context, value, child) => Transform.flip(
                              flipX: true,
                              child: Transform.translate(
                                offset: .new(0, -200 + 10 * value),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),

                      Align(
                        alignment: .topCenter,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                TextButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.black,
                                  ),
                                  onPressed: () {
                                    context.go(ChooseCarScreen());
                                  },
                                  label: Icon(
                                    Icons.arrow_forward_ios,
                                    size: 18,
                                  ),
                                  icon: Text(
                                    data.carNm,
                                    style: TextStyle().b.t32,
                                  ),
                                ),

                                Spacer(),

                                IconButton(
                                  onPressed: () {},
                                  icon: Badge(
                                    label: Text('N', style: TextStyle().cw),
                                    child: Icon(Icons.notifications_none),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {},
                                  icon: Icon(Icons.settings),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: .spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment: .spaceBetween,
                                    children: [
                                      Row(
                                        spacing: 8,
                                        children: [
                                          data.weather.icon(
                                            size: 18,
                                            color: Colors.black,
                                          ),
                                          Text(data.temperature),
                                        ],
                                      ),
                                      Builder(
                                        builder: (context) {
                                          final Color color =
                                              switch (data.drvngPosblDstnc) {
                                                < 50 => red,
                                                < 100 => Colors.blue,
                                                _ => Colors.grey,
                                              };

                                          return Row(
                                            spacing: 8,
                                            children: [
                                              Icon(
                                                Icons
                                                    .local_gas_station_outlined,
                                                color: Colors.black,
                                              ),
                                              Text(
                                                '${data.drvngPosblDstnc} km',
                                                style: TextStyle(color: color),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),

                                  Row(
                                    spacing: 8,
                                    children: [
                                      Icon(Icons.location_searching),
                                      Text(data.location),
                                    ],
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

                Container(
                  padding: .symmetric(vertical: 68, horizontal: 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.white],
                      begin: .topCenter,
                      end: .bottomCenter,
                      stops: [0, .15],
                    ),
                  ),
                  child: Column(
                    spacing: 12,
                    crossAxisAlignment: .start,
                    children: [
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Column(
                            spacing: 8,
                            children: [
                              IconButton(
                                style: IconButton.styleFrom(
                                  foregroundColor: data.strtgYn
                                      ? red
                                      : Colors.black,
                                  backgroundColor: data.strtgYn
                                      ? Colors.black
                                      : Colors.transparent,

                                  shape: RoundedRectangleBorder(
                                    borderRadius: .circular(8),
                                    side: .new(),
                                  ),
                                  padding: .all(16),
                                ),
                                onPressed: () {
                                  put(
                                    Uri.parse(
                                      '$baseUrl/car/${data.carId}/strtg',
                                    ),
                                    headers: {
                                      'Content-Type': 'application/json',
                                      ...authHeader,
                                    },
                                    body: jsonEncode({
                                      "strtgYn": data.strtgYn ? 'N' : 'Y',
                                    }),
                                  ).then((value) {
                                    final body = jsonDecode(value.body);

                                    if (value.statusCode == 200) {
                                      print(body);
                                      appCtrl.car = CarModel.fromJson(
                                        body['DATA'],
                                      );
                                      setState(() {});
                                    }
                                    context.snack(body['MSG']);
                                  });
                                },
                                icon: Icon(Icons.power_settings_new, size: 42),
                              ),

                              Text('시동', style: TextStyle().t16),
                            ],
                          ),
                          Column(
                            spacing: 8,
                            children: [
                              IconButton(
                                style: IconButton.styleFrom(
                                  foregroundColor: data.doorYn
                                      ? red
                                      : Colors.black,
                                  backgroundColor: data.doorYn
                                      ? Colors.black
                                      : Colors.transparent,

                                  shape: RoundedRectangleBorder(
                                    borderRadius: .circular(8),
                                    side: .new(),
                                  ),
                                  padding: .all(16),
                                ),
                                onPressed: () {
                                  put(
                                    Uri.parse(
                                      '$baseUrl/car/${data.carId}/door',
                                    ),
                                    headers: {
                                      'Content-Type': 'application/json',
                                      ...authHeader,
                                    },
                                    body: jsonEncode({
                                      "doorYn": data.doorYn ? 'N' : 'Y',
                                    }),
                                  ).then((value) {
                                    final body = jsonDecode(value.body);

                                    if (value.statusCode == 200) {
                                      print(body);
                                      appCtrl.car = CarModel.fromJson(
                                        body['DATA'],
                                      );
                                      setState(() {});
                                    }
                                    context.snack(body['MSG']);
                                  });
                                },
                                icon: Icon(Icons.lock_outline, size: 42),
                              ),

                              Text('도어', style: TextStyle().t16),
                            ],
                          ),
                          Column(
                            spacing: 8,
                            children: [
                              IconButton(
                                style: IconButton.styleFrom(
                                  foregroundColor: data.wndwYn
                                      ? red
                                      : Colors.black,
                                  backgroundColor: data.wndwYn
                                      ? Colors.black
                                      : Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: .circular(8),
                                    side: .new(),
                                  ),
                                  padding: .all(16),
                                ),
                                onPressed: () {
                                  put(
                                    Uri.parse(
                                      '$baseUrl/car/${data.carId}/wndw',
                                    ),
                                    headers: {
                                      'Content-Type': 'application/json',
                                      ...authHeader,
                                    },
                                    body: jsonEncode({
                                      "wndwYn": data.wndwYn ? 'N' : 'Y',
                                    }),
                                  ).then((value) {
                                    final body = jsonDecode(value.body);

                                    if (value.statusCode == 200) {
                                      print(body);
                                      appCtrl.car = CarModel.fromJson(
                                        body['DATA'],
                                      );
                                      setState(() {});
                                    }
                                    context.snack(body['MSG']);
                                  });
                                },
                                icon: Icon(Icons.window_outlined, size: 42),
                              ),

                              Text('창문', style: TextStyle().t16),
                            ],
                          ),
                          Column(
                            spacing: 8,
                            children: [
                              ValueListenableBuilder(
                                valueListenable: emerLigColor,
                                builder: (context, value, child) {
                                  return IconButton(
                                    style: IconButton.styleFrom(
                                      foregroundColor: data.emgncLmpYn
                                          ? value
                                          : Colors.black,
                                      backgroundColor: data.emgncLmpYn
                                          ? Colors.black
                                          : Colors.transparent,

                                      shape: RoundedRectangleBorder(
                                        borderRadius: .circular(8),
                                        side: .new(),
                                      ),
                                      padding: .all(16),
                                    ),
                                    onPressed: () {
                                      put(
                                        Uri.parse(
                                          '$baseUrl/car/${data.carId}/emgncLmp',
                                        ),
                                        headers: {
                                          'Content-Type': 'application/json',
                                          ...authHeader,
                                        },
                                        body: jsonEncode({
                                          "emgncLmpYn": data.emgncLmpYn
                                              ? 'N'
                                              : 'Y',
                                        }),
                                      ).then((value) {
                                        final body = jsonDecode(value.body);

                                        if (value.statusCode == 200) {
                                          print(body);
                                          appCtrl.car = CarModel.fromJson(
                                            body['DATA'],
                                          );

                                          setState(() {});
                                        }
                                        context.snack(body['MSG']);
                                      });
                                    },
                                    icon: Icon(Icons.warning_amber, size: 42),
                                  );
                                },
                              ),
                              Text('비상등', style: TextStyle().t16),
                            ],
                          ),
                        ],
                      ),

                      Text(
                        '${appCtrl.name}님, 안녕하세요?',
                        style: TextStyle().b.t18,
                      ),

                      Card(
                        color: Colors.black,
                        child: Padding(
                          padding: const EdgeInsets.all(18.0),
                          child: Column(
                            spacing: 8,
                            children: [
                              GestureDetector(
                                behavior: .opaque,
                                onTap: () {},
                                child: Row(
                                  spacing: 12,
                                  children: [
                                    Icon(
                                      Icons.directions_car_filled_outlined,
                                      color: brown,
                                      size: 32,
                                    ),

                                    Text(
                                      'Vehicle control',
                                      style: TextStyle().cw.t16,
                                    ),

                                    Spacer(),

                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),

                              Divider(color: Colors.white),
                              GestureDetector(
                                behavior: .opaque,
                                onTap: () {},
                                child: Row(
                                  spacing: 12,
                                  children: [
                                    Icon(Icons.air, color: brown, size: 32),

                                    Text('Climate', style: TextStyle().cw.t16),

                                    Spacer(),

                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),

                              Divider(color: Colors.white),
                              GestureDetector(
                                behavior: .opaque,
                                onTap: () {},
                                child: Row(
                                  spacing: 12,
                                  children: [
                                    Icon(
                                      Icons.my_location_outlined,
                                      color: brown,
                                      size: 32,
                                    ),

                                    Text('Location', style: TextStyle().cw.t16),

                                    Spacer(),

                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),

                              Divider(color: Colors.white),
                              GestureDetector(
                                behavior: .opaque,
                                onTap: () {},
                                child: Row(
                                  spacing: 12,
                                  children: [
                                    Icon(
                                      Icons.key_outlined,
                                      color: brown,
                                      size: 32,
                                    ),

                                    Text(
                                      'Valet Mode',
                                      style: TextStyle().cw.t16,
                                    ),

                                    Spacer(),

                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              right: 0,
              bottom: 120,
              child: Container(
                decoration: BoxDecoration(
                  shape: .circle,
                  color: Colors.black,
                  boxShadow: [BoxShadow(color: Colors.white, blurRadius: 12)],
                ),
                padding: .all(12),
                child: Icon(
                  Icons.power_settings_new,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

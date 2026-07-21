import 'package:drive_mate_poc_1/app_ctrl.dart';
import 'package:drive_mate_poc_1/main.dart';
import 'package:drive_mate_poc_1/utils.dart';
import 'package:drive_mate_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen>
    with TickerProviderStateMixin {
  late final TabController tab;

  @override
  void initState() {
    tab = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final car = appCtrl.car;

    if (car == null) return SizedBox();

    return BaseScaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 0,
        bottom: TabBar(
          onTap: (value) async {
            setState(() {});
            print(value);
            await appCtrl.loadCar(context);
            setState(() {});
          },
          labelColor: brown,
          indicatorColor: brown,
          indicatorSize: .tab,
          controller: tab,
          tabs: [
            Tab(text: '차량'),
            Tab(text: '공조'),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: [
          Column(
            spacing: 24,
            crossAxisAlignment: .start,
            children: [
              Text('차량 상태', style: TextStyle().b.t18),
              Column(
                spacing: 12,
                children: [
                  ListTile(
                    focusColor: brown,
                    title: Text('도어', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.lock,
                      color: car.doorYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.doorYn ? '열림' : '잠김',
                      style: TextStyle(
                        color: car.doorYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('창문', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.window_outlined,
                      color: car.wndwYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.wndwYn ? '열림' : '닫힘',
                      style: TextStyle(
                        color: car.wndwYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('테일게이트', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.arrow_forward_ios,
                      color: car.tailgateYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.tailgateYn ? '열림' : '닫힘',
                      style: TextStyle(
                        color: car.tailgateYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('후드', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.arrow_back_ios,
                      color: car.hoodYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.hoodYn ? '열림' : '닫힘',
                      style: TextStyle(
                        color: car.hoodYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                ],
              ),
            ],
          ),

          ///dddd
          Column(
            spacing: 24,
            crossAxisAlignment: .start,
            children: [
              Text('공조 상태', style: TextStyle().b.t18),
              Column(
                spacing: 12,
                children: [
                  ListTile(
                    focusColor: brown,
                    title: Text('냉/난방', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.severe_cold,
                      color: car.cdysmYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.cdysmYn ? '켜짐' : '꺼짐',
                      style: TextStyle(
                        color: car.cdysmYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('핸들 열선', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.thermostat_auto,
                      color: car.handleYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.handleYn ? '켜짐' : '꺼짐',
                      style: TextStyle(
                        color: car.handleYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('앞유리 성에 제거', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.hot_tub,
                      color: car.frontmirrorYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.frontmirrorYn ? '켜짐' : '꺼짐',
                      style: TextStyle(
                        color: car.frontmirrorYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('뒷유리 열선', style: TextStyle().b.t16),
                    leading: Transform.flip(
                      flipY: true,
                      child: Icon(
                        Icons.hot_tub,
                        color: car.backmirrorHeatYn ? brown : Colors.black,
                      ),
                    ),
                    trailing: Text(
                      car.backmirrorHeatYn ? '켜짐' : '꺼짐',
                      style: TextStyle(
                        color: car.backmirrorHeatYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                  ListTile(
                    focusColor: brown,
                    title: Text('사이드 미러 열선', style: TextStyle().b.t16),
                    leading: Icon(
                      Icons.whatshot,
                      color: car.sidemirrorHeatYn ? brown : Colors.black,
                    ),
                    trailing: Text(
                      car.sidemirrorHeatYn ? '켜짐' : '꺼짐',
                      style: TextStyle(
                        color: car.sidemirrorHeatYn ? brown : Colors.black,
                      ).t18,
                    ),
                    shape: Border(bottom: BorderSide()),
                  ),
                ],
              ),
            ],
          ),
        ][tab.index],
      ),
    );
  }
}

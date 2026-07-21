import 'package:drive_mate_poc_1/app_ctrl.dart';
import 'package:drive_mate_poc_1/main.dart';
import 'package:drive_mate_poc_1/screens/control_screen.dart';
import 'package:drive_mate_poc_1/screens/home_screen.dart';
import 'package:drive_mate_poc_1/screens/share_screen.dart';
import 'package:drive_mate_poc_1/screens/status_screen.dart';
import 'package:drive_mate_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';

class BaseScreen extends StatelessWidget {
  const BaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appCtrl.page,
      builder: (context, value, child) {
        final pages = [
          HomeScreen(),
          ControlScreen(),
          StatusScreen(),
          ShareScreen(),
        ];
        return BaseScaffold(
          bottomNavigationBar: BottomNavigationBar(
            iconSize: 32,
            type: .fixed,
            backgroundColor: Colors.white,
            onTap: (value) {
              appCtrl.page.value = value;
            },
            selectedItemColor: brown,
            currentIndex: appCtrl.page.value,
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.control_camera),
                label: 'Control',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.directions_car_filled_outlined),
                label: 'Status',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.share_outlined),
                label: 'Share',
              ),
            ],
          ),
          child: pages[value],
        );
      },
    );
  }
}

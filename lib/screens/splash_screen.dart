import 'package:drive_mate_poc_1/main.dart';
import 'package:drive_mate_poc_1/screens/login_screen.dart';
import 'package:drive_mate_poc_1/utils.dart';
import 'package:drive_mate_poc_1/widgets/base_scaffold.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    controller =
        AnimationController(vsync: this, duration: Duration(milliseconds: 2000))
          ..addListener(() {
            if (controller.isCompleted) {
              context.go(LoginScreen());
            }
          });

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      await Future.delayed(Duration(milliseconds: 200));
      controller.forward();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      child: Center(
        child: Column(
          spacing: 12,
          mainAxisAlignment: .center,
          children: [
            ScaleTransition(
              scale: CurvedAnimation(
                parent: controller,
                curve: Interval(.0, .2),
              ),
              child: Icon(Icons.hub_outlined, color: brown, size: 100),
            ),
            SlideTransition(
              position: Tween<Offset>(begin: .new(2, .0), end: .zero).animate(
                CurvedAnimation(parent: controller, curve: Interval(.2, .6)),
              ),
              child: Text('Drive Mate', style: TextStyle().t32.cw.b),
            ),

            SlideTransition(
              position: Tween<Offset>(begin: .new(-2, .0), end: .zero).animate(
                CurvedAnimation(parent: controller, curve: Interval(.4, .8)),
              ),
              child: Text('연결하고, 운전하고, 즐기세요', style: TextStyle().t20.cw.b),
            ),

            SizedBox(height: 24),

            ScaleTransition(
              scale: CurvedAnimation(
                parent: controller,
                curve: Interval(.8, 1.0),
              ),
              child: SlideTransition(
                position: Tween<Offset>(begin: .new(0, .2), end: .zero).animate(
                  CurvedAnimation(parent: controller, curve: Interval(.8, 1.0)),
                ),
                child: Image.asset(
                  'assets/images/car.png',
                  fit: .fitWidth,
                  width: .infinity,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:drive_mate_poc_1/models/car_model.dart';
import 'package:drive_mate_poc_1/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart';

final appCtrl = AppCtrl();

class AppCtrl {
  final ValueNotifier<int> page = ValueNotifier(0);

  String token = '';
  String name = '';

  CarModel? car;

  Future<Null> loadCar(BuildContext context) =>
      get(
        Uri.parse(
          '$baseUrl/car/${car!.carId}',
        ).replace(queryParameters: {'detailYn': 'Y'}),
        headers: authHeader,
      ).then((value) {
        final body = jsonDecode(value.body);
        print(body);
        if (value.statusCode == 200) {
          appCtrl.car = CarModel.fromJson(body['DATA']);
        }
        context.snack(body['MSG']);
      });
}

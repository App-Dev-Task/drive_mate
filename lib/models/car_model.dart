import 'package:drive_mate_poc_1/screens/home_screen.dart';

class CarModel {
  final String carId;
  final String carNm;
  final String carNo;
  final String imageUrl;
  final bool strtgYn;
  final bool doorYn;
  final bool wndwYn;
  final bool emgncLmpYn;
  final bool tailgateYn;
  final bool hoodYn;
  final bool cdysmYn;
  final bool handleYn;
  final bool frontmirrorYn;
  final bool backmirrorHeatYn;
  final bool sidemirrorHeatYn;
  final String temperature;
  final Weather weather;
  final String location;
  final int drvngPosblDstnc;

  CarModel({
    required this.carId,
    required this.carNm,
    required this.carNo,
    required this.imageUrl,
    required this.strtgYn,
    required this.doorYn,
    required this.wndwYn,
    required this.emgncLmpYn,
    required this.tailgateYn,
    required this.hoodYn,
    required this.cdysmYn,
    required this.handleYn,
    required this.frontmirrorYn,
    required this.backmirrorHeatYn,
    required this.sidemirrorHeatYn,
    required this.temperature,
    required this.weather,
    required this.location,
    required this.drvngPosblDstnc,
  });

  factory CarModel.fromJson(Map json) => CarModel(
    carId: json['carId'],
    carNm: json['carNm'],
    carNo: json['carNo'],
    imageUrl: json['imageUrl'],
    strtgYn: json['strtgYn'] == 'Y',
    doorYn: json['doorYn'] == 'Y',
    wndwYn: json['wndwYn'] == 'Y',
    emgncLmpYn: json['emgncLmpYn'] == 'Y',
    tailgateYn: json['tailgateYn'] == 'Y',
    hoodYn: json['hoodYn'] == 'Y',
    cdysmYn: json['cdysmYn'] == 'Y',
    handleYn: json['handleYn'] == 'Y',
    frontmirrorYn: json['frontmirrorYn'] == 'Y',
    backmirrorHeatYn: json['backmirrorHeatYn'] == 'Y',
    sidemirrorHeatYn: json['sidemirrorHeatYn'] == 'Y',
    temperature: json['temperature'],
    weather: Weather.values
        .where((element) => element.v == json['weather'])
        .first,
    location: json['location'],
    drvngPosblDstnc: json['drvngPosblDstnc'],
  );
}

/*
{
"carId": "20BB63BE09CF4B11B71393B1DA04F0BF",
"carNm": "dddd",
"carNo": "dddd",
"imageUrl": "/media/cars/20BB63BE09CF4B11B71393B1DA04F0BF.jpg",
"strtgYn": "N",
"doorYn": "N",
"wndwYn": "N",
"emgncLmpYn": "N",
"tailgateYn": "N",
"hoodYn": "N",
"cdysmYn": "N",
"handleYn": "N",
"frontmirrorYn": "N",
"backmirrorHeatYn": "N",
"sidemirrorHeatYn": "N",
"temperature": "12 °C",
"weather": "rainy_snow",
"location": "경상북도 경주시",
"drvngPosblDstnc": 87
},*/

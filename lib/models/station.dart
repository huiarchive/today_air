import 'package:flutter/material.dart';
import '../main.dart';

class AirStation {
  final String sido, stationName, dataTime;
  final double? pm10, pm25, o3, no2, co, so2, khaiValue;
  final String khaiGrade, pm10Grade, pm25Grade;

  AirStation({
    required this.sido, required this.stationName, required this.dataTime,
    required this.pm10, required this.pm25, required this.o3, required this.no2,
    required this.co, required this.so2, required this.khaiValue,
    required this.khaiGrade, required this.pm10Grade, required this.pm25Grade,
  });

  static double? _num(dynamic v) {
    final s = (v ?? '').toString().trim();
    if (s.isEmpty || s == '-') return null;
    return double.tryParse(s);
  }

  static String _grade(dynamic v) => (v ?? '').toString().trim();

  factory AirStation.fromJson(Map<String, dynamic> j) => AirStation(
        sido: j['sidoName'] ?? '',
        stationName: j['stationName'] ?? '',
        dataTime: j['dataTime'] ?? '',
        pm10: _num(j['pm10Value']),
        pm25: _num(j['pm25Value']),
        o3: _num(j['o3Value']),
        no2: _num(j['no2Value']),
        co: _num(j['coValue']),
        so2: _num(j['so2Value']),
        khaiValue: _num(j['khaiValue']),
        khaiGrade: _grade(j['khaiGrade']),
        pm10Grade: _grade(j['pm10Grade']),
        pm25Grade: _grade(j['pm25Grade']),
      );

  String get id => '${sido}_$stationName';

  static String gradeText(String g) => switch (g) {
        '1' => '좋음', '2' => '보통', '3' => '나쁨', '4' => '매우나쁨', _ => '측정중',
      };

  static Color gradeColor(String g) => switch (g) {
        '1' => AppColors.good, '2' => AppColors.normal, '3' => AppColors.bad,
        '4' => AppColors.veryBad, _ => AppColors.grey,
      };

  static String recommendText(String g) => switch (g) {
        '1' => '공기가 맑아요! 마음껏 야외활동을 즐기세요 🌤',
        '2' => '보통 수준이에요. 평소처럼 외출해도 좋아요 🙂',
        '3' => '나쁨 단계예요. 외출 시 마스크(KF94) 착용을 권장해요 😷',
        '4' => '매우 나쁨! 가급적 실내에 머무르고 외출을 자제하세요 🚫',
        _ => '측정소 정보를 확인하는 중이에요',
      };

    static IconData gradeIcon(String g) => switch (g) {
        '1' => Icons.wb_sunny,
        '2' => Icons.cloud_queue,
        '3' => Icons.blur_on,
        '4' => Icons.masks,
        _ => Icons.sensors,
      };
    
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/station.dart';

class AirApi {
  static const _key = String.fromEnvironment('AIR_API_KEY');
  static const _base =
      'https://apis.data.go.kr/B552584/ArpltnInforInqireSvc/getCtprvnRltmMesureDnsty';

  static const sidoList = [
    '서울', '부산', '대구', '인천', '광주', '대전', '울산', '세종',
    '경기', '강원', '충북', '충남', '전북', '전남', '경북', '경남', '제주',
  ];

  static Future<List<AirStation>> fetch(String sidoName) async {
    final uri = Uri.parse(_base).replace(queryParameters: {
      'serviceKey': _key,
      'returnType': 'json',
      'numOfRows': '100',
      'pageNo': '1',
      'sidoName': sidoName,
      'ver': '1.3',
    });

    String body;
    try {
      body = await _get(uri.toString());
    } catch (_) {
      body = await _get('https://corsproxy.io/?url=${Uri.encodeComponent(uri.toString())}');
    }

    final data = jsonDecode(body);
    final header = data['response']?['header'];
    if (header != null && header['resultCode'] != '00') {
      throw Exception(header['resultMsg'] ?? '인증키 오류일 수 있어요');
    }
    final items = data['response']?['body']?['items'] as List? ?? [];
    return items.map((e) => AirStation.fromJson(e as Map<String, dynamic>)).toList();
  }

  // 신규: 즐겨찾기 실시간 비교용 — 시도 내에서 측정소 이름으로 최신 데이터 재조회
  static Future<AirStation?> findStation(String sido, String stationName) async {
    final list = await fetch(sido);
    for (final s in list) {
      if (s.stationName == stationName) return s;
    }
    return null;
  }

  static Future<String> _get(String url) async {
    final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    return utf8.decode(res.bodyBytes);
  }
}

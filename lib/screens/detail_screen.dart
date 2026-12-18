import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 공유하기(클립보드)
import '../main.dart';
import '../models/station.dart';
import '../services/user_store.dart';
import '../widgets/air_gauge.dart';

class DetailScreen extends StatefulWidget {
  final AirStation station;
  const DetailScreen({super.key, required this.station});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _memo = TextEditingController();
  int _rating = 0;
  bool _noteLoaded = false;

  AirStation get s => widget.station;

  @override
  void initState() {
    super.initState();
    UserStore.addVisit(s); // 신규: 조회할 때마다 "최근 본 동네"로 기록
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));

  // 신규: 공유하기
  void _share() {
    final text = '[오늘의 공기] ${s.sido} ${s.stationName}\n'
        '등급: ${AirStation.gradeText(s.khaiGrade)}\n'
        'PM10 ${s.pm10?.toStringAsFixed(0) ?? '-'} / PM2.5 ${s.pm25?.toStringAsFixed(0) ?? '-'}\n'
        '${AirStation.recommendText(s.khaiGrade)}';
    Clipboard.setData(ClipboardData(text: text));
    _snack('클립보드에 복사했어요! 친구에게 공유해보세요 📋');
  }

  @override
  Widget build(BuildContext context) {
    final color = AirStation.gradeColor(s.khaiGrade);
    return Scaffold(
      appBar: AppBar(
        title: Text('${s.sido} · ${s.stationName}', style: const TextStyle(fontSize: 18)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined), onPressed: _share),
          StreamBuilder<DocumentSnapshot>(
            stream: UserStore.favorites.doc(s.id).snapshots(),
            builder: (_, snap) {
              final marked = snap.data?.exists ?? false;
              return IconButton(
                icon: Icon(marked ? Icons.favorite : Icons.favorite_border,
                    color: marked ? AppColors.veryBad : AppColors.text),
                onPressed: () async {
                  await UserStore.toggleFavorite(s, marked);
                  _snack(marked ? '즐겨찾기 해제했어요' : '즐겨찾는 동네로 등록했어요');
                },
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: color.withOpacity(0.10),
                child: Stack(
                  children: [
                    Positioned(
                      right: -14, top: -14,
                      child: Icon(AirStation.gradeIcon(s.khaiGrade), size: 110, color: color.withOpacity(0.10)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(AirStation.gradeText(s.khaiGrade),
                                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color)),
                              const SizedBox(height: 6),
                              Text(AirStation.recommendText(s.khaiGrade), style: const TextStyle(fontSize: 15, height: 1.4)),
                              const SizedBox(height: 4),
                              Text('측정시각 ${s.dataTime}', style: const TextStyle(color: AppColors.sub, fontSize: 12)),
                            ]),
                          ),
                          const SizedBox(width: 12),
                          AirGaugeRing(khaiValue: s.khaiValue, color: color), // 신규: 원형 게이지
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              _Section(
                title: '세부 측정값',
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  GridView.count(
                    crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14, crossAxisSpacing: 8, childAspectRatio: 1.3,
                    children: [
                      _Nut('미세먼지', s.pm10, 'µg/m³'),
                      _Nut('초미세먼지', s.pm25, 'µg/m³'),
                      _Nut('오존', s.o3, 'ppm'),
                      _Nut('이산화질소', s.no2, 'ppm'),
                      _Nut('일산화탄소', s.co, 'ppm'),
                      _Nut('아황산가스', s.so2, 'ppm'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'PM10(미세먼지): 지름 10㎛ 이하 먼지 · PM2.5(초미세먼지): 지름 2.5㎛ 이하로 더 작아 폐 깊숙이 침투해 더 해로워요.',
                    style: TextStyle(fontSize: 11, color: AppColors.sub, height: 1.4),
                  ),
                ]),
              ),

              StreamBuilder<DocumentSnapshot>(
                stream: UserStore.notes.doc(s.id).snapshots(),
                builder: (_, snap) {
                  if (snap.hasData && snap.data!.exists && !_noteLoaded) {
                    final d = snap.data!.data() as Map<String, dynamic>;
                    _rating = d['rating'] ?? 0;
                    _memo.text = d['memo'] ?? '';
                    _noteLoaded = true;
                  }
                  return _Section(
                    title: '오늘의 컨디션 기록',
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        for (var i = 1; i <= 5; i++)
                          IconButton(
                            padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                            icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: Colors.amber, size: 32),
                            onPressed: () => setState(() => _rating = i),
                          ),
                      ]),
                      const SizedBox(height: 10),
                      TextField(controller: _memo, maxLines: 3,
                          decoration: const InputDecoration(hintText: '한줄 메모 (예: 목이 칼칼함, 마스크 쓰길 잘함)', fillColor: AppColors.bg)),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () async {
                          await UserStore.saveNote(s, _rating, _memo.text.trim());
                          _snack('기록을 저장했어요');
                        },
                        child: const Text('기록 저장'),
                      ),
                    ]),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title; final Widget child;
  const _Section({required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            child,
          ]),
        ),
      );
}

class _Nut extends StatelessWidget {
  final String label; final double? value; final String unit;
  const _Nut(this.label, this.value, this.unit);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value == null ? '-' : value!.toStringAsFixed(3),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
        Text(unit, style: const TextStyle(fontSize: 10, color: AppColors.sub)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12)),
      ]);
}

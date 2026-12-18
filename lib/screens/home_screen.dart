import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/station.dart';
import '../services/air_api.dart';
import '../services/user_store.dart';
import '../widgets/air_gauge.dart';
import 'detail_screen.dart';
import 'mypage_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: const [AirListTab(), MyPageScreen()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.air), label: '대기질'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: '마이'),
        ],
      ),
    );
  }
}

// ───────────── 신규: 나만의 공기 브리핑 배너 ─────────────
class BriefingCard extends StatefulWidget {
  const BriefingCard({super.key});
  @override
  State<BriefingCard> createState() => _BriefingCardState();
}

class _BriefingCardState extends State<BriefingCard> {
  List<QueryDocumentSnapshot>? _favDocs;
  Future<List<AirStation?>>? _liveFuture;
  StreamSubscription<QuerySnapshot>? _sub;

  @override
  void initState() {
    super.initState();
    // 즐겨찾기 목록이 "실제로 바뀔 때만" 재조회해서 불필요한 API 호출을 막음
    _sub = UserStore.favorites.snapshots().listen((snap) {
      final newIds = snap.docs.map((d) => d.id).join(',');
      final oldIds = _favDocs?.map((d) => d.id).join(',') ?? '';
      if (newIds != oldIds || _liveFuture == null) {
        setState(() {
          _favDocs = snap.docs;
          _liveFuture = Future.wait(snap.docs.map((d) {
            final data = d.data() as Map<String, dynamic>;
            return AirApi.findStation(data['sido'] ?? '', data['stationName'] ?? '');
          }));
        });
      } else {
        _favDocs = snap.docs;
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_favDocs == null) return const SizedBox();
    if (_favDocs!.isEmpty) {
      return Card(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        color: AppColors.primary.withOpacity(0.08),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(children: [
            Icon(Icons.auto_awesome, color: AppColors.primary),
            SizedBox(width: 10),
            Expanded(child: Text(
                '즐겨찾는 동네를 등록하면 매일 나만의 공기 브리핑을 받아볼 수 있어요! 상세 화면에서 ❤️를 눌러보세요.',
                style: TextStyle(fontSize: 13, height: 1.4))),
          ]),
        ),
      );
    }
    return FutureBuilder<List<AirStation?>>(
      future: _liveFuture,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Card(
            margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(children: [
                SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 12),
                Text('나만의 공기 브리핑 준비 중...'),
              ]),
            ),
          );
        }
        final lives = snap.data!.whereType<AirStation>().toList();
        if (lives.isEmpty) return const SizedBox();
        lives.sort((a, b) => (int.tryParse(b.khaiGrade) ?? 0).compareTo(int.tryParse(a.khaiGrade) ?? 0));
        final worst = lives.first;
        final color = AirStation.gradeColor(worst.khaiGrade);
        final allGood = (int.tryParse(worst.khaiGrade) ?? 0) <= 1;
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(station: worst))),
          child: Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            color: color.withOpacity(0.08),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Icon(Icons.auto_awesome, color: color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('나만의 공기 브리핑', style: TextStyle(fontSize: 12, color: AppColors.sub)),
                    const SizedBox(height: 2),
                    Text(
                      allGood
                          ? '즐겨찾는 ${lives.length}곳 모두 공기가 좋아요 🌤 상쾌한 하루 보내세요!'
                          : '즐겨찾는 ${lives.length}곳 중 "${worst.stationName}" 공기가 가장 안좋아요 (${AirStation.gradeText(worst.khaiGrade)})',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    if (!allGood) ...[
                      const SizedBox(height: 2),
                      Text(AirStation.recommendText(worst.khaiGrade), style: const TextStyle(fontSize: 12)),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class AirListTab extends StatefulWidget {
  const AirListTab({super.key});
  @override
  State<AirListTab> createState() => _AirListTabState();
}

class _AirListTabState extends State<AirListTab> {
  String _sido = '서울';
  String _keyword = '';
  String _gradeFilter = '전체';
  String _sort = '기본';
  late Future<List<AirStation>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = AirApi.fetch(_sido);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('오늘의 공기')),
      body: Column(
        children: [
          const BriefingCard(), // 나만의 공기 브리핑

          const SizedBox(height: 16), // 브리핑 카드와 지역 선택 사이 간격

          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final s in AirApi.sidoList) ...[
                  ChoiceChip(
                    label: Text(s),
                    selected: _sido == s,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: _sido == s ? Colors.white : AppColors.text,
                    ),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (_) {
                      _sido = s;
                      _load();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _keyword = v.trim()),
              decoration: const InputDecoration(
                hintText: '측정소(동네) 이름 검색 (예: 강남구)',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final g in ['전체', '좋음', '보통', '나쁨', '매우나쁨']) ...[
                  FilterChip(
                    label: Text(g),
                    selected: _gradeFilter == g,
                    backgroundColor: Colors.white, side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onSelected: (_) => setState(() => _gradeFilter = g),
                  ),
                  const SizedBox(width: 8),
                ],
                const SizedBox(width: 4),
                Container(width: 1, height: 24, color: AppColors.bg),
                const SizedBox(width: 12),
                for (final s in ['기본', '나쁨순', '좋음순']) ...[
                  FilterChip(
                    label: Text(s),
                    selected: _sort == s,
                    backgroundColor: Colors.white, side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    onSelected: (_) => setState(() => _sort = s),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<AirStation>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Padding(padding: const EdgeInsets.all(24),
                      child: Text('불러오기 실패\n${snap.error}', textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.sub))));
                }
                var list = List<AirStation>.from(snap.data ?? []);
                if (_keyword.isNotEmpty) {
                  list = list.where((s) => s.stationName.contains(_keyword)).toList();
                }
                if (_gradeFilter != '전체') {
                  final code = {'좋음': '1', '보통': '2', '나쁨': '3', '매우나쁨': '4'}[_gradeFilter];
                  list = list.where((s) => s.khaiGrade == code).toList();
                }
                if (_sort == '나쁨순') {
                  list.sort((a, b) => (b.khaiValue ?? -1).compareTo(a.khaiValue ?? -1));
                } else if (_sort == '좋음순') {
                  list.sort((a, b) => (a.khaiValue ?? 9999).compareTo(b.khaiValue ?? 9999));
                }
                if (list.isEmpty) {
                  return const Center(child: Text('측정 데이터가 없어요 🥲', style: TextStyle(color: AppColors.sub)));
                }
                return LayoutBuilder(builder: (context, c) {
                  final cols = (c.maxWidth / 240).floor().clamp(1, 4);
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.5),
                    itemCount: list.length,
                    itemBuilder: (_, i) => StationCard(station: list[i]),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}


class StationCard extends StatelessWidget {
  final AirStation station;

  const StationCard({super.key, required this.station});

  @override
  Widget build(BuildContext context) {
    final color = AirStation.gradeColor(station.khaiGrade);
    final ratio = ((station.khaiValue ?? 0) / 500).clamp(0.0, 1.0);
    final value = station.khaiValue?.toStringAsFixed(0) ?? '-';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailScreen(station: station),
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // 배경에 은은한 대기질 아이콘
            Positioned(
              right: -12,
              bottom: -14,
              child: Icon(
                AirStation.gradeIcon(station.khaiGrade),
                size: 90,
                color: color.withOpacity(0.09),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. 측정소 이름 및 등급
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          station.stationName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          AirStation.gradeText(station.khaiGrade),
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 2. 통합대기환경지수 강조
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '통합대기환경지수',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.sub,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                value,
                                style: TextStyle(
                                  fontSize: 34,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(
                                  left: 4,
                                  bottom: 4,
                                ),
                                child: Text(
                                  '/ 500',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.sub,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 3. 미세먼지 및 초미세먼지 정보
                  Row(
                    children: [
                      Expanded(
                        child: _MiniVal('PM10', station.pm10),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniVal('PM2.5', station.pm25),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // 4. 통합대기환경지수 진행률
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: color.withOpacity(0.12),
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '통합지수 $value / 500',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.sub,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PM10 / PM2.5 개별 정보 영역
class _MiniVal extends StatelessWidget {
  final String label;
  final double? value;

  const _MiniVal(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.bg.withOpacity(0.7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.sub,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value == null ? '-' : value!.toStringAsFixed(0),
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

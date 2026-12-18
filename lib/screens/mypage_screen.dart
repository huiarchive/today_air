import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/station.dart';
import '../services/air_api.dart';
import '../services/user_store.dart';
import 'detail_screen.dart';

class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('마이페이지'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), tooltip: '로그아웃',
              onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: AppColors.primary, child: Icon(Icons.person, color: Colors.white)),
                  title: Text('${user.displayName ?? '사용자'}님', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                  subtitle: Text(user.email ?? ''),
                ),
              ),
              const SizedBox(height: 8),
              // 신규: 즐겨찾기 실시간 비교
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: UserStore.favorites.orderBy('createdAt', descending: true).snapshots(),
                    builder: (_, snap) {
                      final docs = snap.data?.docs ?? [];
                      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('❤️ 즐겨찾는 동네 실시간 비교 (${docs.length})',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        const Text('탭하면 상세로 이동, 수치는 지금 다시 조회한 값이에요', style: TextStyle(fontSize: 12, color: AppColors.sub)),
                        const SizedBox(height: 10),
                        if (docs.isEmpty) const Text('즐겨찾는 동네가 없어요', style: TextStyle(color: AppColors.sub)),
                        for (final doc in docs)
                          Builder(builder: (_) {
                            final d = doc.data() as Map<String, dynamic>;
                            return FutureBuilder<AirStation?>(
                              future: AirApi.findStation(d['sido'] ?? '', d['stationName'] ?? ''),
                              builder: (context, liveSnap) {
                                final live = liveSnap.data;
                                final grade = live?.khaiGrade ?? d['khaiGrade'] ?? '';
                                final color = AirStation.gradeColor(grade);
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(Icons.air, color: color)),
                                  title: Text('${d['sido'] ?? ''} ${d['stationName'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                  subtitle: liveSnap.connectionState == ConnectionState.waiting
                                      ? const Text('실시간 조회 중...', style: TextStyle(fontSize: 12))
                                      : Text('${AirStation.gradeText(grade)} · PM10 ${live?.pm10?.toStringAsFixed(0) ?? '-'}'),
                                  trailing: IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.sub),
                                      onPressed: () => doc.reference.delete()),
                                  onTap: live == null ? null : () => Navigator.push(
                                      context, MaterialPageRoute(builder: (_) => DetailScreen(station: live))),
                                );
                              },
                            );
                          }),
                      ]);
                    },
                  ),
                ),
              ),
              // 신규: 최근 조회한 동네 (방문 기록)
              _ListSection(
                title: '🕒 최근 조회한 동네',
                stream: UserStore.visits.orderBy('updatedAt', descending: true).limit(10).snapshots(),
                empty: '아직 조회한 동네가 없어요',
                subtitleBuilder: (d) => '${AirStation.gradeText(d['khaiGrade'] ?? '')} · PM10 ${d['pm10'] ?? '-'}',
              ),
              _ListSection(
                title: '⭐ 나의 기록',
                stream: UserStore.notes.orderBy('updatedAt', descending: true).snapshots(),
                empty: '작성한 기록이 없어요',
                subtitleBuilder: (d) => '${'★' * ((d['rating'] ?? 0) as int)}  ${d['memo'] ?? ''}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListSection extends StatelessWidget {
  final String title, empty;
  final Stream<QuerySnapshot> stream;
  final String Function(Map<String, dynamic>) subtitleBuilder;
  const _ListSection({required this.title, required this.stream, required this.empty, required this.subtitleBuilder});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: StreamBuilder<QuerySnapshot>(
          stream: stream,
          builder: (_, snap) {
            final docs = snap.data?.docs ?? [];
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$title (${docs.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (docs.isEmpty) Text(empty, style: const TextStyle(color: AppColors.sub)),
              for (final doc in docs)
                Builder(builder: (_) {
                  final d = doc.data() as Map<String, dynamic>;
                  final color = AirStation.gradeColor(d['khaiGrade'] ?? '');
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(Icons.air, color: color)),
                    title: Text('${d['sido'] ?? ''} ${d['stationName'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(subtitleBuilder(d), maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.sub),
                        onPressed: () => doc.reference.delete()),
                  );
                }),
            ]);
          },
        ),
      ),
    );
  }
}

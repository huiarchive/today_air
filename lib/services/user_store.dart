import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/station.dart';

class UserStore {
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;
  static DocumentReference get _user =>
      FirebaseFirestore.instance.collection('users').doc(_uid);

  static CollectionReference get favorites => _user.collection('favorites');
  static CollectionReference get notes => _user.collection('notes');
  static CollectionReference get visits => _user.collection('visits'); // 신규: 방문(조회) 기록

  static Map<String, dynamic> _summary(AirStation s) => {
        'sido': s.sido,
        'stationName': s.stationName,
        'khaiGrade': s.khaiGrade,
        'pm10': s.pm10,
        'pm25': s.pm25,
      };

  static Future<void> toggleFavorite(AirStation s, bool isFav) async {
    final doc = favorites.doc(s.id);
    if (isFav) {
      await doc.delete();
    } else {
      await doc.set({..._summary(s), 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  static Future<void> saveNote(AirStation s, int rating, String memo) =>
      notes.doc(s.id).set({
        ..._summary(s),
        'rating': rating,
        'memo': memo,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  // 신규: 조회할 때마다 "최근 본 동네"로 기록 (같은 동네는 시간만 갱신)
  static Future<void> addVisit(AirStation s) => visits.doc(s.id).set({
        ..._summary(s),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}

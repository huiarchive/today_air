import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _name = TextEditingController();
  bool _isLogin = true, _loading = false;
  String? _error;

  Future<void> _submit() async {
    final email = _email.text.trim(), pw = _pw.text.trim(), name = _name.text.trim();
    if (email.isEmpty || pw.isEmpty || (!_isLogin && name.isEmpty)) {
      setState(() => _error = '모든 항목을 입력해주세요.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final auth = FirebaseAuth.instance;
      if (_isLogin) {
        await auth.signInWithEmailAndPassword(email: email, password: pw);
      } else {
        final cred = await auth.createUserWithEmailAndPassword(email: email, password: pw);
        await cred.user!.updateDisplayName(name);
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'email': email, 'name': name, 'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = switch (e.code) {
        'invalid-email' => '이메일 형식이 올바르지 않아요.',
        'weak-password' => '비밀번호는 6자 이상이어야 해요.',
        'email-already-in-use' => '이미 가입된 이메일이에요.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => '이메일 또는 비밀번호가 틀렸어요.',
        _ => '오류: ${e.message}',
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🌤', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(_isLogin ? '다시 만나서 반가워요' : '오늘의 공기 시작하기',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.text)),
                const SizedBox(height: 6),
                const Text('우리 동네 실시간 대기질 대시보드',
                    style: TextStyle(color: AppColors.sub, fontSize: 15)),
                const SizedBox(height: 32),
                if (!_isLogin) ...[
                  TextField(controller: _name, decoration: const InputDecoration(hintText: '이름')),
                  const SizedBox(height: 12),
                ],
                TextField(controller: _email, keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: '이메일')),
                const SizedBox(height: 12),
                TextField(controller: _pw, obscureText: true, onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(hintText: '비밀번호 (6자 이상)')),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_isLogin ? '로그인' : '회원가입'),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() { _isLogin = !_isLogin; _error = null; }),
                    child: Text(_isLogin ? '계정이 없으신가요? 회원가입' : '이미 계정이 있으신가요? 로그인',
                        style: const TextStyle(color: AppColors.sub)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

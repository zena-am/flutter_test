import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;


class AuthService {
  final _storage = const FlutterSecureStorage();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

    final String djangoApiUrl = "http://127.0.0.1:8000/api/google-login/";

  Future<void> signInWithGoogle(BuildContext context) async {
    try {
      // 1. بدء عملية اختيار حساب جوجل
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      // 2. الحصول على التوكن
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      // 3. إرسال POST request للباك-إند
      final response = await http.post(
        Uri.parse(djangoApiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'google_token': idToken}),
      );

      if (response.statusCode == 200) {
        // 4. حفظ البيانات والتوجه للشاشة الرئيسية
        await handleAuthResponse(response.body);

        if (context.mounted) {

        }
      } else {
        print("خطأ في السيرفر: ${response.body}");
      }
    } catch (error) {
      print("حدث خطأ أثناء تسجيل الدخول: $error");
    }
  }

  // الدالة التي تحفظ البيانات القادمة من Django API
  Future<void> handleAuthResponse(String jsonString) async {
    try {
      Map<String, dynamic> data = jsonDecode(jsonString);

      await _storage.write(key: 'access', value: data['access']);
      await _storage.write(key: 'refresh', value: data['refresh']);
      await _storage.write(key: 'username', value: data['username']);

      print("Success: Tokens and username saved securely.");
    } catch (e) {
      print("Error decoding/saving tokens: $e");
    }
  }

  // دالة تسجيل الخروج
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _storage.deleteAll();
  }
}
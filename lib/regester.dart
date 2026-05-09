import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // ضرورية لـ kIsWeb و defaultTargetPlatform
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';
class RegisterOptionsPage extends StatelessWidget {
  const RegisterOptionsPage({super.key});

  String get baseUrl {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return "http://127.0.0.1:8000";
    }
    return "http://10.0.2.2:8000";
  }

  void _handleRegister(BuildContext context, String url) async {

    bool isDesktopOrWeb = kIsWeb || (defaultTargetPlatform == TargetPlatform.windows);

    if (isDesktopOrWeb) {
      final Uri uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        debugPrint("Could not launch $url");
      }
    } else {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AuthWebView(authUrl: url),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Choose Registration Method",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
            ),
            const SizedBox(height: 30),

            SocialLoginButton(
              text: "Sign up with Google",
              color: Colors.white,
              textColor: Colors.black,
              onPressed: () {
                String signupUrl = "$baseUrl/accounts/google/login/?process=signup&prompt=select_account&flowEntry=SignUp";
                _handleRegister(context, signupUrl);
              }
            ),


            const SizedBox(height: 15),

            SocialLoginButton(
              text: "Sign up with GitHub",
              color: const Color(0xFF24292E),
              textColor: Colors.white,
              onPressed: () => _handleRegister(context, "$baseUrl/accounts/github/login/"),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
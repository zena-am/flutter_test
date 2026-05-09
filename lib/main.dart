import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'regester.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
      home: LoginPage(),
      debugShowCheckedModeBanner: false
  ));
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});


  String get baseUrl {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows) {
      return "http://127.0.0.1:8000";
    }
    return "http://10.0.2.2:8000"; 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
              ]
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_circle, size: 60, color: Colors.blueAccent),
              const SizedBox(height: 16),
              const Text("Welcome Back", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),

              SocialLoginButton(
                text: "Sign Up",
                color: Colors.blueAccent,
                textColor: Colors.white,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterOptionsPage()),
                  );
                },
              ),

              const SizedBox(height: 12),

              SocialLoginButton(
                text: "Login with Google",
                color: Colors.white,
                textColor: Colors.black87,
                onPressed: () => _handleAuth(context, "$baseUrl/accounts/google/login/?prompt=select_account"),
              ),

              const SizedBox(height: 12),

              SocialLoginButton(
                text: "Continue as Guest",
                color: const Color(0xFFE5E7EB),
                textColor: const Color(0xFF374151),
                onPressed: () => _handleAuth(context, "$baseUrl/accounts/guest/login/"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // الدالة المعدلة لتناسب الويندوز والويب والموبايل
  void _handleAuth(BuildContext context, String url) async {
    // المنطق الجديد: الويندوز والويب يفتحان المتصفح الخارجي
    bool isDesktopOrWeb = kIsWeb || (defaultTargetPlatform == TargetPlatform.windows);

    if (isDesktopOrWeb) {
      final Uri uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        debugPrint("Could not launch $url");
      }
    } else {
      // الموبايل يفتح الـ WebView الداخلي
      Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AuthWebView(authUrl: url))
      );
    }
  }
}

class AuthWebView extends StatefulWidget {
  final String authUrl;
  const AuthWebView({super.key, required this.authUrl});

  @override
  State<AuthWebView> createState() => _AuthWebViewState();
}

class _AuthWebViewState extends State<AuthWebView> {
  late final WebViewController _controller;


  bool get isMobile => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    if (isMobile) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadRequest(Uri.parse(widget.authUrl));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Authentication")),
      body: isMobile
          ? WebViewWidget(controller: _controller)
          : const Center(
        child: Text(
          "هذه المنصة لا تدعم عرض WebView حالياً.\nيرجى استخدام المتصفح الخارجي.",
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class SocialLoginButton extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  const SocialLoginButton({
    super.key,
    required this.text,
    required this.color,
    required this.textColor,
    required this.onPressed
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: color,
          side: color == Colors.white ? const BorderSide(color: Color(0xFFE5E7EB)) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onPressed,
        child: Text(text, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}
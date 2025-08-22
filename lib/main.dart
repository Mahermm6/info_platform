import 'package:flutter/material.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'login_page.dart';
import 'articles_page.dart';

void main() {
  final api = ApiClient();
  final auth = AuthService(api);
  runApp(MyApp(api: api, auth: auth));
}

class MyApp extends StatefulWidget {
  final ApiClient api;
  final AuthService auth;
  const MyApp({super.key, required this.api, required this.auth});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    // Wrap in try/catch so null values don't crash the app
    widget.auth.loadToken().then((_) {
      setState(() => _ready = true);
    }).catchError((err) {
      debugPrint("Error loading token: $err");
      setState(() => _ready = true); // still continue even if failed
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/', // ensures we always start at login
      routes: {
        '/': (_) => LoginPage(auth: widget.auth),
        '/articles': (_) => ArticlesPage(api: widget.api),
      },
    );
  }
}

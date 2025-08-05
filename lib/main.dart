import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/qr_scanner_page.dart'; // pastikan ini sesuai path kamu

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Code App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomePage(),
        '/scan': (context) => const QrScannerPage(),
      },
    );
  }
}

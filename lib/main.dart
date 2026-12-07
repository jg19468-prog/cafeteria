import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const CafeExpressApp());
}

class CafeExpressApp extends StatelessWidget {
  const CafeExpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Café Express',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6F4E37),
      ),
      home: const HomePage(),
    );
  }
}

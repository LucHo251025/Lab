import 'package:flutter/material.dart';
import 'package:lab9_clima/screens/loading_screen.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2A9D8F),
          secondary: Color(0xFFF4A261),
        ),
      ),
      home: LoadingScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'herois_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: HeroisPage(), debugShowCheckedModeBanner: false);
  }
}

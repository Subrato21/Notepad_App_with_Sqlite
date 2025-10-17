import 'package:flutter/material.dart';
import 'package:notepad_sqlite/data/local/db_helper.dart';
import 'package:notepad_sqlite/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    DBHelper db = DBHelper.getInstance;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'data/game_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GameData.loadData();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Action ou Vérité',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
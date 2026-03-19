import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import 'services/real_inhaler_service.dart';
import 'screens/main_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RealInhalerService>(
      create: (_) => RealInhalerService(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BreathLink',
        theme: ThemeData(primarySwatch: Colors.teal),
        home: const MainApp(),
      ),
    );
  }
}
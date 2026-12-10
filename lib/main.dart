import 'package:flutter/material.dart';

import 'app_state.dart';
import 'constants.dart';
import 'screens/home_page.dart';
import 'screens/onboard_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Buka database (buat tabel + seed R01-R12 kalau belum ada),
  // lalu muat ruangan, booking, dan session login.
  await appState.load();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UB Room Booking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: maroon, primary: maroon),
        scaffoldBackgroundColor: backgorund,
      ),
      // Stay logged in between app launches.
      home: appState.currentUser == null
          ? const OnboardPage()
          : const HomePage(),
    );
  }
}

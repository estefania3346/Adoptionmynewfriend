import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mynewfriend/core_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:vivero/firebase_options.dart';

import 'splash_screen.dart';
import 'cart_provider.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const mynewfriendApp(),
    ),
  );
}


class ViveroApp extends StatelessWidget {
  const ViveroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vivero+',
      debugShowCheckedModeBanner: false,
      theme: buildmynewfriendTheme(),
      home: const SplashScreen(),
    );
  }
}

// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'views/StartScreen.dart';
import 'views/auth/SignInPage.dart';
import 'views/auth/SignUpPage.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); // <-- this must be correct
    await Hive.initFlutter();

  await Hive.openBox('cache');
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDSxQjfwH_38zd3JctYKjlqwzNsHn94H5k",
        authDomain: "parkit-1ee12.firebaseapp.com",
        projectId: "parkit-1ee12",
        storageBucket: "parkit-1ee12.appspot.com",
        messagingSenderId: "442042993729",
        appId: "1:442042993729:web:415d7a003bfe4c52c34ac0",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(const ProviderScope(child: MyApp())); // <-- Wrapped with ProviderScope
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📩 Received a foreground message!');
      if (message.notification != null) {
        print('Title: ${message.notification!.title}');
        print('Body: ${message.notification!.body}');
      }
    });

    return MaterialApp(
      title: 'Parking Finder',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const StartScreen(),
        '/signin': (context) => const SignInPage(),
        '/signup': (context) => const SignUpPage(),
      },
    );
  }
}

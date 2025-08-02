// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'Screen/login_screen.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Flight Predictor',
//       home: LoginScreen(),
//     );
//   }
// }
import 'package:app/Screen/home_screen.dart';
import 'package:app/Screen/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAje4_wuHqGjLnHI-ZkdV2h1TH3NgTsmmw",
      authDomain: "flight-de8fb.firebaseapp.com",
      projectId: "flight-de8fb",
      storageBucket: "flight-de8fb.firebasestorage.app",
      messagingSenderId: "172190780",
      appId: "1:172190780:web:f13e13a9d91599caeae739",
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flight Delay Predictor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home:
          FirebaseAuth.instance.currentUser != null
              ? const HomeScreen(username: 'Ikraan') // Optional dynamic name
              : LoginScreen(),
    );
  }
}

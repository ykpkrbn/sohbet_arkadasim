import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/landing_page.dart';
import 'firebase_options.dart';
import 'locator.dart';
import 'viewmodel/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// Service locator (GetIt) ayağa kaldırılır
  setupLocator();

  /// Firebase başlatılır
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UserModel>(
      create: (_) => UserModel(),
      child: MaterialApp(
        title: 'Sohbet Arkadaşım',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.purple,
        ),
        home: LandingPage(),
      ),
    );
  }
}

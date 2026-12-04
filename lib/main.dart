import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SiagaApp());
}

class SiagaApp extends StatelessWidget {
  const SiagaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Siaga',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text(
            'Siaga terhubung ke Firebase:\n${Firebase.app().options.projectId}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

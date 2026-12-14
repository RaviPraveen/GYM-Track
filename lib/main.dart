import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'controllers/auth_controller.dart';
import 'controllers/workout_controller.dart';
import 'firebase_options.dart';
import 'views/home.dart';
import 'views/welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    Provider(
      create: (context) => AuthController(),
      child: const ToastificationWrapper(child: MyApp()),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Future<User>? _session;

  void _startSession() {
    setState(() {
      _session = context.read<AuthController>().startSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymTrack',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: FutureBuilder<User>(
        future: _session,
        builder: (context, snapshot) {
          if (_session == null) {
            return WelcomeScreen(onGetStarted: _startSession);
          }

          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            final error = snapshot.error;
            final message = error is FirebaseAuthException &&
                    error.code == 'network-request-failed'
                ? 'Connect to the internet to open GymTrack for the first time.'
                : 'Could not open GymTrack. Please try again.';

            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      TextButton(
                        onPressed: _startSession,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return ChangeNotifierProvider(
            key: ValueKey(user.uid),
            create: (context) => WorkoutController(userId: user.uid),
            child: const HomeScreen(),
          );
        },
      ),
    );
  }
}

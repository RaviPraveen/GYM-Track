import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/workout_controller.dart';
import '../widgets/app_message.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/bottom_navigation.dart';
import 'add_workout.dart';
import 'bmi_calculator.dart';
import 'workout_history.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static void openFromTab(BuildContext context) {
    final workouts = context.read<WorkoutController>();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: workouts,
          child: const ProfileScreen(),
        ),
      ),
    );
  }

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _background = Color(0xFF101010);
  static const _gold = Color(0xFFE4B84C);
  static const _muted = Color(0xFFA5A5A5);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final TextEditingController _emailController;
  late Future<void> _profileFuture;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthController>();
    _emailController = TextEditingController(text: auth.profileEmail);
    _profileFuture = _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final name = await context.read<AuthController>().readProfileName();
    if (!mounted) return;
    _nameController.text = name;
  }

  Future<void> _saveName() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final auth = context.read<AuthController>();

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final error = await auth.saveProfileName(name);

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      showAppMessage(error, isError: true);
      return;
    }

    _nameController.text = name;
    showAppMessage('Profile updated.');
  }

  Future<void> _logout() async {
    final error = await context.read<AuthController>().signOut();

    if (!mounted) return;

    if (error != null) {
      showAppMessage(error, isError: true);
      return;
    }

    Navigator.of(context).popUntil((route) => route.isFirst);
    showAppMessage('Logged out.');
  }

  void _onTabTap(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    final Widget page;
    if (index == 1) {
      page = const AddWorkoutScreen();
    } else if (index == 2) {
      page = const WorkoutHistoryScreen();
    } else if (index == 3) {
      page = const BmiCalculatorScreen();
    } else {
      return;
    }

    final workouts = context.read<WorkoutController>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: workouts,
          child: page,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final busy = _saving || auth.isBusy;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    return Scaffold(
      backgroundColor: _background,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 4,
        onTap: (index) {
          if (!busy) _onTabTap(index);
        },
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 35, 24, 24),
          children: [
            const Text(
              'Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Manage your personal details.',
              style: TextStyle(color: _muted),
            ),
            const SizedBox(height: 30),
            Center(
              child: Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF1C1C1C),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/images/profile_avatar.png',
                  width: 38,
                  height: 38,
                ),
              ),
            ),
            const SizedBox(height: 28),
            FutureBuilder<void>(
              future: _profileFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _gold),
                  );
                }

                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const Text(
                        'Could not load your profile.',
                        style: TextStyle(color: _muted),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => _profileFuture = _loadProfile());
                        },
                        style: TextButton.styleFrom(foregroundColor: _gold),
                        child: const Text('Retry'),
                      ),
                    ],
                  );
                }

                return Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthTextField(
                        label: 'Full name',
                        hint: 'Enter your full name',
                        controller: _nameController,
                        readOnly: busy,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        label: 'Email',
                        hint: 'Your sign-in email',
                        controller: _emailController,
                        readOnly: true,
                      ),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: busy ? null : _saveName,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _gold,
                          foregroundColor: Colors.black,
                          minimumSize: const Size(0, 52),
                          elevation: 0,
                          shape: buttonShape,
                        ),
                        child: Text(
                          _saving ? 'Saving…' : 'Save changes',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 19),
            OutlinedButton(
              onPressed: busy ? null : _logout,
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                minimumSize: const Size(0, 52),
                side: const BorderSide(color: _gold),
                shape: buttonShape,
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/workout_controller.dart';
import '../widgets/app_message.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/bottom_navigation.dart';
import 'add_workout.dart';
import 'progress_photos.dart';
import 'workout_history.dart';

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  static const _background = Color(0xFF101010);
  static const _gold = Color(0xFFE4B84C);
  static const _muted = Color(0xFFA5A5A5);
  static const _savedBmiKey = 'last_bmi_result';

  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _preferences = SharedPreferencesAsync();

  double? _bmi;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _loadBmi();
  }

  Future<void> _loadBmi() async {
    try {
      final saved = await _preferences.getStringList(_savedBmiKey);
      if (!mounted || saved == null || saved.length != 3) return;

      final result = double.tryParse(saved[2]);
      if (result == null || !result.isFinite || result <= 0) return;

      _heightController.text = saved[0];
      _weightController.text = saved[1];
      _bmi = result;
    } catch (_) {
      if (mounted) showAppMessage('Could not load the saved BMI.', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value) {
    final number = double.tryParse(value?.trim() ?? '');

    if (number == null || !number.isFinite || number <= 0) {
      return 'Enter a number greater than 0';
    }
    return null;
  }

  Future<void> _calculateBmi() async {
    if (_busy) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _bmi = null);
      return;
    }

    final height = _heightController.text.trim();
    final weight = _weightController.text.trim();
    final heightInMetres = double.parse(height) / 100;
    final weightInKg = double.parse(weight);
    final result = weightInKg / (heightInMetres * heightInMetres);

    if (!result.isFinite || result <= 0) {
      setState(() => _bmi = null);
      showAppMessage('Check your height and weight.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _bmi = result;
      _busy = true;
    });

    try {
      await _preferences.setStringList(_savedBmiKey, [height, weight, '$result']);
    } catch (_) {
      if (mounted) showAppMessage('Could not save the BMI result.', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _category(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal range';
    if (bmi < 30) return 'Overweight';
    return 'Obesity range';
  }

  Future<void> _reset() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);

    try {
      await _preferences.remove(_savedBmiKey);
      if (!mounted) return;

      _formKey.currentState!.reset();
      _heightController.clear();
      _weightController.clear();
      _bmi = null;
    } catch (_) {
      if (mounted) showAppMessage('Could not clear the saved BMI.', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onTabTap(int index) {
    if (_busy) return;
    if (index == 0) {
      Navigator.of(context).pop();
      return;
    }

    if (index == 4) {
      ProgressPhotosScreen.openFromTab(context);
      return;
    }

    if (index == 1 || index == 2) {
      final workouts = context.read<WorkoutController>();
      final page = index == 1
          ? const AddWorkoutScreen()
          : const WorkoutHistoryScreen();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(
            value: workouts,
            child: page,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bmi = _bmi;

    return Scaffold(
      backgroundColor: _background,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 3,
        onTap: _onTabTap,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 35, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'BMI calculator',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Calculate your body mass index.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 40),
                AuthTextField(
                  label: 'Height (cm)',
                  hint: 'e.g. 175',
                  controller: _heightController,
                  readOnly: _busy,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _validateNumber,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Weight (kg)',
                  hint: 'e.g. 70',
                  controller: _weightController,
                  readOnly: _busy,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _validateNumber,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _busy ? null : _calculateBmi,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(0, 52),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Calculate BMI',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (bmi != null) ...[
                  const SizedBox(height: 36),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1C),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your BMI',
                          style: TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          bmi.toStringAsFixed(1),
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _category(bmi),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                const Text(
                  'BMI is a screening measure for adults aged 20+.',
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: _busy ? null : _reset,
                    style: TextButton.styleFrom(foregroundColor: _gold),
                    child: const Text(
                      'Reset',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

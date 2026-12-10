import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../controllers/workout_controller.dart';
import '../widgets/app_message.dart';
import '../widgets/bottom_navigation.dart';
import 'add_workout.dart';
import 'bmi_calculator.dart';
import 'workout_history.dart';

class ProgressPhotosScreen extends StatefulWidget {
  const ProgressPhotosScreen({super.key});

  static void openFromTab(BuildContext context) {
    final workouts = context.read<WorkoutController>();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider.value(
          value: workouts,
          child: const ProgressPhotosScreen(),
        ),
      ),
    );
  }

  @override
  State<ProgressPhotosScreen> createState() => _ProgressPhotosScreenState();
}

class _ProgressPhotosScreenState extends State<ProgressPhotosScreen> {
  static const _gold = Color(0xFFE4B84C);

  final _picker = ImagePicker();
  final _fileDateFormat = DateFormat('yyyy-MM-dd');
  final _displayDateFormat = DateFormat('dd MMM yyyy');

  late Future<List<File>> _photos;
  DateTime? _selectedDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _photos = _loadPhotos(recoverPicker: true);
  }

  Future<Directory> _photoFolder() async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory(
      '${documents.path}${Platform.pathSeparator}progress_photos',
    );
    return folder.create(recursive: true);
  }

  Future<void> _savePhoto(XFile image, Directory folder) async {
    final now = DateTime.now();
    final date = _fileDateFormat.format(now);
    final fileName = '${date}_${now.microsecondsSinceEpoch}.photo';

    await image.saveTo('${folder.path}${Platform.pathSeparator}$fileName');
  }

  Future<List<File>> _loadPhotos({bool recoverPicker = false}) async {
    final folder = await _photoFolder();

    if (recoverPicker && Platform.isAndroid) {
      final lostData = await _picker.retrieveLostData();
      for (final image in lostData.files ?? <XFile>[]) {
        await _savePhoto(image, folder);
      }
    }

    final photos = await folder
        .list()
        .where((item) => item is File && item.path.endsWith('.photo'))
        .cast<File>()
        .toList();

    photos.sort((first, second) => second.path.compareTo(first.path));
    return photos;
  }

  String _photoDate(File photo) {
    return photo.uri.pathSegments.last.split('_').first;
  }

  Future<void> _addPhoto() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (image == null) return;

      final folder = await _photoFolder();
      await _savePhoto(image, folder);

      if (!mounted) return;
      setState(() {
        _selectedDate = null;
        _photos = _loadPhotos();
      });
      showAppMessage('Photo saved.');
    } catch (_) {
      if (mounted) {
        showAppMessage('Could not save the photo.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: DateTime(2020),
      lastDate: today,
    );

    if (!mounted || date == null) return;
    setState(() => _selectedDate = date);
  }

  void _onTabTap(int index) {
    if (_saving) return;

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
    final date = _selectedDate;
    final dateFilter = date == null ? null : _fileDateFormat.format(date);

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 4,
        onTap: _onTabTap,
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Progress Photos',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _addPhoto,
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: Colors.black,
                minimumSize: const Size(0, 48),
              ),
              child: Text(_saving ? 'Saving…' : 'Add photo'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _saving ? null : _pickDate,
                  style: OutlinedButton.styleFrom(foregroundColor: _gold),
                  child: Text(
                    date == null
                        ? 'Filter by date'
                        : _displayDateFormat.format(date),
                  ),
                ),
                if (date != null)
                  TextButton(
                    onPressed: () => setState(() => _selectedDate = null),
                    style: TextButton.styleFrom(foregroundColor: _gold),
                    child: const Text('Clear filter'),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<File>>(
              future: _photos,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Could not load photos.',
                    style: TextStyle(color: Colors.white),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: _gold),
                  );
                }

                final visiblePhotos = snapshot.data!.where((photo) {
                  return dateFilter == null || _photoDate(photo) == dateFilter;
                }).toList();

                if (visiblePhotos.isEmpty) {
                  return Text(
                    dateFilter == null
                        ? 'No photos yet.'
                        : 'No photos for this date.',
                    style: const TextStyle(color: Colors.white70),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final photo in visiblePhotos) ...[
                      Text(
                        _displayDateFormat.format(
                          DateTime.parse(_photoDate(photo)),
                        ),
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Image.file(
                        photo,
                        width: double.infinity,
                        height: 240,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

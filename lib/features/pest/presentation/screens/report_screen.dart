import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../providers/pest_providers.dart';
import '../../providers/pest_report_providers.dart';
import '../../data/models/pest_report_model.dart';
import '../../../../core/providers/location_provider.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  String? selectedPestId;
  String? selectedPestName;
  Severity selectedSeverity = Severity.medium;
  final TextEditingController noteController = TextEditingController();
  String? photoPath;
  bool isSubmitting = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          photoPath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to capture photo: $e')),
        );
      }
    }
  }

  Future<void> _submitReport() async {
    if (selectedPestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pest')),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final location =
          await ref.read(locationServiceProvider).getCurrentLocation();

      if (location == null) {
        throw Exception(
            'Could not get location. Please enable location services.');
      }

      final repository = ref.read(pestReportRepositoryProvider);
      await repository.createReport(
        pestId: selectedPestId!,
        pestName: selectedPestName!,
        severity: selectedSeverity,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
        photoPath: photoPath,
        latitude: location.latitude,
        longitude: location.longitude,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report saved! Will sync when online.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save report: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pestsAsync = ref.watch(allPestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Pest Sighting'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
      ),
      body: pestsAsync.when(
        data: (pests) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pest selection
                Text(
                  'Select Pest *',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedPestId,
                      isExpanded: true,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      hint: const Text('Choose a pest'),
                      items: pests.map((pest) {
                        return DropdownMenuItem(
                          value: pest.pestId,
                          child: Text(pest.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        final pest = pests.firstWhere((p) => p.pestId == value);
                        setState(() {
                          selectedPestId = value;
                          selectedPestName = pest.name;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Severity selection
                Text(
                  'Severity Level *',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<Severity>(
                  segments: const [
                    ButtonSegment(
                      value: Severity.low,
                      label: Text('Low'),
                      icon: Icon(Icons.check_circle, color: Colors.green),
                    ),
                    ButtonSegment(
                      value: Severity.medium,
                      label: Text('Medium'),
                      icon: Icon(Icons.warning, color: Colors.orange),
                    ),
                    ButtonSegment(
                      value: Severity.high,
                      label: Text('High'),
                      icon: Icon(Icons.error, color: Colors.red),
                    ),
                  ],
                  selected: {selectedSeverity},
                  onSelectionChanged: (Set<Severity> newSelection) {
                    setState(() {
                      selectedSeverity = newSelection.first;
                    });
                  },
                ),
                const SizedBox(height: 24),

                // Photo capture
                Text(
                  'Photo (Optional)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                if (photoPath != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(photoPath!),
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(() {
                              photoPath = null;
                            });
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take Photo'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                const SizedBox(height: 24),

                // Notes
                Text(
                  'Additional Notes (Optional)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Describe what you observed...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Submit button
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _submitReport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Submit Report',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),

                // Info text
                Text(
                  'Your report will be saved locally and synced when you\'re online.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error loading pests: $error'),
        ),
      ),
    );
  }
}

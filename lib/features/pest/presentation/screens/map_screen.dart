import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import '../../providers/pest_report_providers.dart';
import '../../providers/pest_providers.dart';
import '../../data/models/pest_report_model.dart';
import '../../../../core/providers/location_provider.dart';
import 'package:intl/intl.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  String? filterPestId;
  DateTime? filterSince;
  final List<String> filterOptions = [
    'Last 7 days',
    'Last 30 days',
    'All time'
  ];
  String selectedTimeFilter = 'Last 7 days';

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  DateTime? _getFilterDate(String filter) {
    switch (filter) {
      case 'Last 7 days':
        return DateTime.now().subtract(const Duration(days: 7));
      case 'Last 30 days':
        return DateTime.now().subtract(const Duration(days: 30));
      default:
        return null;
    }
  }

  Set<Marker> _buildMarkers(List<PestReportModel> reports) {
    return reports.map((report) {
      return Marker(
        markerId: MarkerId(report.reportId),
        position: LatLng(report.latitude, report.longitude),
        icon: _getMarkerColor(report.severity),
        infoWindow: InfoWindow(
          title: report.pestName,
          snippet:
              '${report.severity.name.toUpperCase()} - ${DateFormat.yMd().format(report.createdAt)}',
        ),
      );
    }).toSet();
  }

  BitmapDescriptor _getMarkerColor(Severity severity) {
    // Note: In production, you'd use custom marker icons
    switch (severity) {
      case Severity.low:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case Severity.medium:
        return BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange);
      case Severity.high:
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(currentLocationProvider);
    final pestsAsync = ref.watch(allPestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pest Map'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(),
          ),
        ],
      ),
      body: locationAsync.when(
        data: (location) {
          if (location == null) {
            return const Center(
              child: Text('Location permission required'),
            );
          }

          final nearbyReportsAsync = ref.watch(nearbyReportsProvider(
            NearbyReportsParams(
              latitude: location.latitude,
              longitude: location.longitude,
              radiusInKm: 50.0, // 50km radius
              since: _getFilterDate(selectedTimeFilter),
            ),
          ));

          return Column(
            children: [
              // Filter chips
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.grey[100],
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            // Time filter
                            ChoiceChip(
                              label: Text(selectedTimeFilter),
                              selected: true,
                              onSelected: (_) => _showFilterDialog(),
                            ),
                            const SizedBox(width: 8),
                            // Pest filter
                            if (filterPestId != null)
                              pestsAsync.when(
                                data: (pests) {
                                  final pest = pests.firstWhere(
                                    (p) => p.pestId == filterPestId,
                                  );
                                  return Chip(
                                    label: Text(pest.name),
                                    onDeleted: () {
                                      setState(() {
                                        filterPestId = null;
                                      });
                                    },
                                  );
                                },
                                loading: () => const SizedBox.shrink(),
                                error: (_, __) => const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Map
              Expanded(
                child: nearbyReportsAsync.when(
                  data: (reports) {
                    // Filter by pest if selected
                    final filteredReports = filterPestId != null
                        ? reports
                            .where((r) => r.pestId == filterPestId)
                            .toList()
                        : reports;

                    return GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(location.latitude, location.longitude),
                        zoom: 10,
                      ),
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      markers: _buildMarkers(filteredReports),
                      onMapCreated: (controller) {
                        _mapController = controller;
                      },
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error loading reports: $error'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.invalidate(nearbyReportsProvider);
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Legend
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _LegendItem(
                      color: Colors.green,
                      label: 'Low',
                    ),
                    _LegendItem(
                      color: Colors.orange,
                      label: 'Medium',
                    ),
                    _LegendItem(
                      color: Colors.red,
                      label: 'High',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error getting location: $error'),
        ),
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    final pestsAsync = ref.read(allPestsProvider);
    final pests = pestsAsync.value ?? [];

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Reports'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Time filter
            const Text('Time Range:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ...filterOptions.map((option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: selectedTimeFilter,
                  onChanged: (value) {
                    setState(() {
                      selectedTimeFilter = value!;
                    });
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 16),
            // Pest filter
            const Text('Pest Type:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<String?>(
              value: filterPestId,
              isExpanded: true,
              hint: const Text('All pests'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All pests')),
                ...pests.map((pest) => DropdownMenuItem(
                      value: pest.pestId,
                      child: Text(pest.name),
                    )),
              ],
              onChanged: (value) {
                setState(() {
                  filterPestId = value;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on, color: color, size: 20),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}

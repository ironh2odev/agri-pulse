import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/pest_report_repository.dart';
import '../data/models/pest_report_model.dart';

// Repository provider
final pestReportRepositoryProvider = Provider<PestReportRepository>((ref) {
  return PestReportRepository();
});

// Local reports provider
final localReportsProvider =
    FutureProvider.autoDispose<List<PestReportModel>>((ref) async {
  final repository = ref.watch(pestReportRepositoryProvider);
  return await repository.getLocalReports();
});

// Filtered reports provider
final filteredReportsProvider = FutureProvider.family
    .autoDispose<List<PestReportModel>, ReportFilter>((ref, filter) async {
  final repository = ref.watch(pestReportRepositoryProvider);
  return await repository.getLocalReports(
    pestId: filter.pestId,
    since: filter.since,
  );
});

// Nearby reports provider (from Firebase)
final nearbyReportsProvider = FutureProvider.family
    .autoDispose<List<PestReportModel>, NearbyReportsParams>(
        (ref, params) async {
  final repository = ref.watch(pestReportRepositoryProvider);
  return await repository.fetchNearbyReports(
    latitude: params.latitude,
    longitude: params.longitude,
    radiusInKm: params.radiusInKm,
    since: params.since,
  );
});

// Alert detection provider
final outbreakAlertsProvider = FutureProvider.family
    .autoDispose<Map<String, List<PestReportModel>>, AlertParams>(
        (ref, params) async {
  final repository = ref.watch(pestReportRepositoryProvider);
  return await repository.detectNearbyOutbreaks(
    latitude: params.latitude,
    longitude: params.longitude,
    radiusInKm: params.radiusInKm,
    within: params.within,
  );
});

// Pending sync count provider
final pendingSyncCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final repository = ref.watch(pestReportRepositoryProvider);
  final pending = await repository.getPendingSyncReports();
  return pending.length;
});

// Models for parameters
class ReportFilter {
  final String? pestId;
  final DateTime? since;

  const ReportFilter({this.pestId, this.since});
}

class NearbyReportsParams {
  final double latitude;
  final double longitude;
  final double radiusInKm;
  final DateTime? since;

  const NearbyReportsParams({
    required this.latitude,
    required this.longitude,
    required this.radiusInKm,
    this.since,
  });
}

class AlertParams {
  final double latitude;
  final double longitude;
  final double radiusInKm;
  final Duration within;

  const AlertParams({
    required this.latitude,
    required this.longitude,
    required this.radiusInKm,
    required this.within,
  });
}

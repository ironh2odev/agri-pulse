import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../models/pest_report_model.dart';
import '../datasources/isar_service.dart';
import '../datasources/firebase_service.dart';

class PestReportRepository {
  final FirebaseService _firebaseService = FirebaseService();
  final _uuid = const Uuid();

  Future<void> saveReport(PestReportModel report) async {
    final isar = await IsarService.instance;
    await isar.writeTxn(() async {
      await isar.pestReportModels.put(report);
    });
  }

  Future<PestReportModel> createReport({
    required String pestId,
    required String pestName,
    required Severity severity,
    String? note,
    String? photoPath,
    required double latitude,
    required double longitude,
  }) async {
    final report = PestReportModel(
      reportId: _uuid.v4(),
      pestId: pestId,
      pestName: pestName,
      severity: severity,
      note: note,
      photoPath: photoPath,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
    );

    await saveReport(report);
    return report;
  }

  Future<List<PestReportModel>> getLocalReports({
    String? pestId,
    DateTime? since,
  }) async {
    final isar = await IsarService.instance;
    var query = isar.pestReportModels.where();

    var results = await query.findAll();

    // Apply filters in memory
    if (since != null) {
      results = results.where((r) => r.createdAt.isAfter(since)).toList();
    }

    if (pestId != null) {
      results = results.where((r) => r.pestId == pestId).toList();
    }

    // Sort by date descending
    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return results;
  }

  Future<List<PestReportModel>> getPendingSyncReports() async {
    final isar = await IsarService.instance;
    return await isar.pestReportModels
        .filter()
        .syncStatusEqualTo(SyncStatus.pending)
        .findAll();
  }

  Future<void> markAsSyncing(int reportId) async {
    final isar = await IsarService.instance;
    final report = await isar.pestReportModels.get(reportId);
    if (report != null) {
      report.syncStatus = SyncStatus.syncing;
      await isar.writeTxn(() async {
        await isar.pestReportModels.put(report);
      });
    }
  }

  Future<void> markAsSynced(int reportId, String? photoUrl) async {
    final isar = await IsarService.instance;
    final report = await isar.pestReportModels.get(reportId);
    if (report != null) {
      report.syncStatus = SyncStatus.synced;
      report.syncedAt = DateTime.now();
      if (photoUrl != null) {
        report.photoUrl = photoUrl;
      }
      await isar.writeTxn(() async {
        await isar.pestReportModels.put(report);
      });
    }
  }

  Future<void> markAsFailed(int reportId) async {
    final isar = await IsarService.instance;
    final report = await isar.pestReportModels.get(reportId);
    if (report != null) {
      report.syncStatus = SyncStatus.failed;
      await isar.writeTxn(() async {
        await isar.pestReportModels.put(report);
      });
    }
  }

  // Sync pending reports to Firebase
  Future<void> syncPendingReports() async {
    final pendingReports = await getPendingSyncReports();

    for (final report in pendingReports) {
      try {
        await markAsSyncing(report.id);

        // Upload photo if exists
        String? photoUrl;
        if (report.photoPath != null && report.photoPath!.isNotEmpty) {
          photoUrl = await _firebaseService.uploadPhoto(
            report.photoPath!,
            report.reportId,
          );
        }

        // Upload report
        await _firebaseService.uploadPestReport(report);

        // Mark as synced
        await markAsSynced(report.id, photoUrl);
      } catch (e) {
        // Mark as failed
        await markAsFailed(report.id);
        print('Failed to sync report ${report.reportId}: $e');
      }
    }
  }

  // Fetch nearby reports from Firebase
  Future<List<PestReportModel>> fetchNearbyReports({
    required double latitude,
    required double longitude,
    required double radiusInKm,
    DateTime? since,
  }) async {
    return await _firebaseService.fetchNearbyReports(
      latitude: latitude,
      longitude: longitude,
      radiusInKm: radiusInKm,
      since: since,
    );
  }

  // Get nearby reports for alert detection
  Future<Map<String, List<PestReportModel>>> detectNearbyOutbreaks({
    required double latitude,
    required double longitude,
    required double radiusInKm,
    required Duration within,
  }) async {
    final since = DateTime.now().subtract(within);
    final reports = await fetchNearbyReports(
      latitude: latitude,
      longitude: longitude,
      radiusInKm: radiusInKm,
      since: since,
    );

    // Group by pest
    final Map<String, List<PestReportModel>> groupedByPest = {};
    for (final report in reports) {
      if (!groupedByPest.containsKey(report.pestId)) {
        groupedByPest[report.pestId] = [];
      }
      groupedByPest[report.pestId]!.add(report);
    }

    // Filter to only pests with >= 3 reports
    return Map.fromEntries(
      groupedByPest.entries.where((entry) => entry.value.length >= 3),
    );
  }
}

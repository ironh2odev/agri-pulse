import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import '../../features/pest/providers/pest_report_providers.dart';

// Connectivity provider
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged.map((result) => [result]);
});

// Is online provider
final isOnlineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.when(
    data: (results) => results.any((result) =>
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet),
    loading: () => false,
    error: (_, __) => false,
  );
});

// Sync service provider
final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref);
});

class SyncService {
  final Ref _ref;
  Timer? _syncTimer;

  SyncService(this._ref) {
    _startPeriodicSync();
  }

  void _startPeriodicSync() {
    // Try to sync every 5 minutes
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      syncIfOnline();
    });
  }

  Future<void> syncIfOnline() async {
    final isOnline = _ref.read(isOnlineProvider);
    if (isOnline) {
      await syncNow();
    }
  }

  Future<void> syncNow() async {
    try {
      final repository = _ref.read(pestReportRepositoryProvider);
      await repository.syncPendingReports();

      // Refresh providers after sync
      _ref.invalidate(localReportsProvider);
      _ref.invalidate(pendingSyncCountProvider);
    } catch (e) {
      print('Sync failed: $e');
      // Don't throw - sync failures shouldn't crash the app
    }
  }

  void dispose() {
    _syncTimer?.cancel();
  }
}

// Auto-sync on network change
final autoSyncProvider = Provider<void>((ref) {
  final syncService = ref.watch(syncServiceProvider);

  // Listen to connectivity changes
  ref.listen<AsyncValue<List<ConnectivityResult>>>(
    connectivityProvider,
    (previous, next) {
      next.whenData((results) {
        final isOnline = results.any((result) =>
            result == ConnectivityResult.mobile ||
            result == ConnectivityResult.wifi ||
            result == ConnectivityResult.ethernet);

        if (isOnline) {
          // Sync when coming online
          syncService.syncIfOnline();
        }
      });
    },
  );
});

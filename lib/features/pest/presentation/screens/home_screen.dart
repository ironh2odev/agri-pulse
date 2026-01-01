import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/pest_report_providers.dart';
import '../../../../core/providers/sync_provider.dart';
import '../../../../core/providers/location_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    final pendingSyncCount = ref.watch(pendingSyncCountProvider);
    final currentLocation = ref.watch(currentLocationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriPulse'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        actions: [
          // Online/Offline indicator
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Icon(
                  isOnline ? Icons.cloud_done : Icons.cloud_off,
                  size: 20,
                  color: isOnline ? Colors.white : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome message
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome to AgriPulse',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[800],
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Report pest sightings and stay informed about pest outbreaks in your area.',
                        style: TextStyle(color: Colors.green[700]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Sync status
              if (pendingSyncCount.hasValue && pendingSyncCount.value! > 0)
                Card(
                  color: Colors.orange[50],
                  child: ListTile(
                    leading: Icon(Icons.sync, color: Colors.orange[700]),
                    title: Text(
                      '${pendingSyncCount.value} reports pending sync',
                      style: TextStyle(color: Colors.orange[900]),
                    ),
                    trailing: isOnline
                        ? TextButton(
                            onPressed: () {
                              ref.read(syncServiceProvider).syncNow();
                            },
                            child: const Text('Sync Now'),
                          )
                        : null,
                  ),
                ),
              if (pendingSyncCount.hasValue && pendingSyncCount.value! > 0)
                const SizedBox(height: 16),

              // Quick actions
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Report Pest button
              _BigActionButton(
                icon: Icons.bug_report,
                label: 'Report Pest Sighting',
                color: Colors.red[600]!,
                onPressed: () {
                  Navigator.pushNamed(context, '/report');
                },
              ),
              const SizedBox(height: 12),

              // View Map button
              _BigActionButton(
                icon: Icons.map,
                label: 'View Pest Map',
                color: Colors.blue[600]!,
                onPressed:
                    currentLocation.hasValue && currentLocation.value != null
                        ? () {
                            Navigator.pushNamed(context, '/map');
                          }
                        : null,
              ),
              const SizedBox(height: 12),

              // Pest Library button
              _BigActionButton(
                icon: Icons.library_books,
                label: 'Pest Library',
                color: Colors.green[600]!,
                onPressed: () {
                  Navigator.pushNamed(context, '/library');
                },
              ),
              const SizedBox(height: 12),

              // Alerts button
              _BigActionButton(
                icon: Icons.notifications_active,
                label: 'Pest Alerts',
                color: Colors.orange[600]!,
                onPressed:
                    currentLocation.hasValue && currentLocation.value != null
                        ? () {
                            Navigator.pushNamed(context, '/alerts');
                          }
                        : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _BigActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios),
          ],
        ),
      ),
    );
  }
}

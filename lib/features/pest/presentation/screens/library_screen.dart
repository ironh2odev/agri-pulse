import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/pest_providers.dart';
import '../../data/models/pest_model.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pestsAsync = searchQuery.isEmpty
        ? ref.watch(allPestsProvider)
        : ref.watch(searchPestsProvider(searchQuery));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pest Library'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search pests...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          // Pest list
          Expanded(
            child: pestsAsync.when(
              data: (pests) {
                if (pests.isEmpty) {
                  return const Center(
                    child: Text('No pests found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: pests.length,
                  itemBuilder: (context, index) {
                    final pest = pests[index];
                    return _PestListItem(
                      pest: pest,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PestDetailScreen(pestId: pest.pestId),
                          ),
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PestListItem extends StatelessWidget {
  final PestModel pest;
  final VoidCallback onTap;

  const _PestListItem({
    required this.pest,
    required this.onTap,
  });

  Color _getImpactColor(String impactLevel) {
    switch (impactLevel.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _getImpactColor(pest.impactLevel).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.bug_report,
                  color: _getImpactColor(pest.impactLevel),
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pest.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pest.scientificName,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getImpactColor(pest.impactLevel),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${pest.impactLevel.toUpperCase()} IMPACT',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class PestDetailScreen extends ConsumerWidget {
  final String pestId;

  const PestDetailScreen({super.key, required this.pestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pestAsync = ref.watch(pestByIdProvider(pestId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pest Details'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: pestAsync.when(
        data: (pest) {
          if (pest == null) {
            return const Center(child: Text('Pest not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.bug_report,
                      size: 64,
                      color: Colors.green[700],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Name
                Center(
                  child: Column(
                    children: [
                      Text(
                        pest.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pest.scientificName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Description
                _SectionTitle(title: 'Description'),
                _SectionContent(content: pest.description),

                // Impact
                _SectionTitle(title: 'Impact Level'),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getImpactColor(pest.impactLevel).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _getImpactColor(pest.impactLevel),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning,
                        color: _getImpactColor(pest.impactLevel),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        pest.impactLevel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _getImpactColor(pest.impactLevel),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Control Guidance
                _SectionTitle(title: 'Control Guidance'),
                _SectionContent(content: pest.controlGuidance),

                // Affected Crops
                if (pest.cropTypes != null && pest.cropTypes!.isNotEmpty) ...[
                  _SectionTitle(title: 'Crops Affected'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: pest.cropTypes!.map((crop) {
                      return Chip(
                        label: Text(crop),
                        backgroundColor: Colors.green[50],
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Color _getImpactColor(String impactLevel) {
    switch (impactLevel.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _SectionContent extends StatelessWidget {
  final String content;

  const _SectionContent({required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Text(
        content,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

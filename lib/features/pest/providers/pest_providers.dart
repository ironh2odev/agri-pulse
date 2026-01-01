import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/pest_repository.dart';
import '../data/models/pest_model.dart';

// Repository provider
final pestRepositoryProvider = Provider<PestRepository>((ref) {
  return PestRepository();
});

// All pests provider
final allPestsProvider = FutureProvider<List<PestModel>>((ref) async {
  final repository = ref.watch(pestRepositoryProvider);
  return await repository.getAllPests();
});

// Single pest provider
final pestByIdProvider =
    FutureProvider.family<PestModel?, String>((ref, pestId) async {
  final repository = ref.watch(pestRepositoryProvider);
  return await repository.getPestById(pestId);
});

// Search pests provider
final searchPestsProvider =
    FutureProvider.family<List<PestModel>, String>((ref, query) async {
  if (query.isEmpty) {
    return ref.watch(allPestsProvider).value ?? [];
  }
  final repository = ref.watch(pestRepositoryProvider);
  return await repository.searchPests(query);
});

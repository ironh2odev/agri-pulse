import 'package:isar/isar.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/pest_model.dart';
import '../datasources/isar_service.dart';

class PestRepository {
  Future<List<PestModel>> getAllPests() async {
    final isar = await IsarService.instance;
    return await isar.pestModels.where().findAll();
  }

  Future<PestModel?> getPestById(String pestId) async {
    final isar = await IsarService.instance;
    return await isar.pestModels.filter().pestIdEqualTo(pestId).findFirst();
  }

  Future<void> savePest(PestModel pest) async {
    final isar = await IsarService.instance;
    await isar.writeTxn(() async {
      await isar.pestModels.put(pest);
    });
  }

  Future<void> savePests(List<PestModel> pests) async {
    final isar = await IsarService.instance;
    await isar.writeTxn(() async {
      await isar.pestModels.putAll(pests);
    });
  }

  Future<List<PestModel>> searchPests(String query) async {
    final isar = await IsarService.instance;
    return await isar.pestModels
        .filter()
        .nameContains(query, caseSensitive: false)
        .or()
        .scientificNameContains(query, caseSensitive: false)
        .findAll();
  }

  // Initialize pest library from local JSON
  Future<void> initializePestLibrary() async {
    final isar = await IsarService.instance;
    final count = await isar.pestModels.count();

    // Only load if database is empty
    if (count == 0) {
      try {
        final jsonString =
            await rootBundle.loadString('assets/data/zimbabwe_pests.json');
        final jsonData = json.decode(jsonString) as Map<String, dynamic>;
        final pestsList = jsonData['pests'] as List;

        final pests = pestsList
            .map((pestJson) =>
                PestModel.fromJson(pestJson as Map<String, dynamic>))
            .toList();

        await savePests(pests);
      } catch (e) {
        // If file doesn't exist, create sample data
        await _createSamplePests();
      }
    }
  }

  Future<void> _createSamplePests() async {
    final samplePests = [
      PestModel(
        pestId: 'fall_armyworm',
        name: 'Fall Armyworm',
        scientificName: 'Spodoptera frugiperda',
        description:
            'A destructive pest that feeds on maize and other crops. Larvae create characteristic damage patterns on leaves.',
        impactLevel: 'high',
        controlGuidance:
            'Scout fields regularly. Apply biological controls like Bt or chemical insecticides. Practice crop rotation and remove crop residues.',
        cropTypes: ['Maize', 'Sorghum', 'Millet'],
      ),
      PestModel(
        pestId: 'stalk_borer',
        name: 'Maize Stalk Borer',
        scientificName: 'Busseola fusca',
        description:
            'Larvae bore into maize stems causing "dead heart" symptoms and reducing yields.',
        impactLevel: 'high',
        controlGuidance:
            'Plant early to avoid peak pest periods. Use resistant varieties. Apply granular insecticides at whorl stage.',
        cropTypes: ['Maize', 'Sorghum'],
      ),
      PestModel(
        pestId: 'aphids',
        name: 'Aphids',
        scientificName: 'Aphis spp.',
        description:
            'Small sap-sucking insects that transmit viral diseases and produce honeydew.',
        impactLevel: 'medium',
        controlGuidance:
            'Encourage natural predators. Use neem-based sprays. Apply systemic insecticides if severe.',
        cropTypes: ['Maize', 'Vegetables', 'Legumes'],
      ),
      PestModel(
        pestId: 'cutworm',
        name: 'Cutworms',
        scientificName: 'Agrotis spp.',
        description:
            'Nocturnal caterpillars that cut seedlings at ground level.',
        impactLevel: 'medium',
        controlGuidance:
            'Remove weeds and crop residues. Use baits or soil-applied insecticides. Protect seedlings with collars.',
        cropTypes: ['Maize', 'Vegetables', 'Cotton'],
      ),
      PestModel(
        pestId: 'whitefly',
        name: 'Whitefly',
        scientificName: 'Bemisia tabaci',
        description:
            'Small white flying insects that damage crops by feeding and transmitting viruses.',
        impactLevel: 'medium',
        controlGuidance:
            'Use yellow sticky traps. Apply neem oil or insecticidal soap. Plant trap crops.',
        cropTypes: ['Tomatoes', 'Cotton', 'Vegetables'],
      ),
      PestModel(
        pestId: 'cotton_bollworm',
        name: 'Cotton Bollworm',
        scientificName: 'Helicoverpa armigera',
        description:
            'Major pest of cotton, also attacks tomatoes and other crops.',
        impactLevel: 'high',
        controlGuidance:
            'Monitor regularly. Use pheromone traps. Apply Bt or selective insecticides. Use resistant varieties.',
        cropTypes: ['Cotton', 'Tomatoes', 'Maize'],
      ),
    ];

    await savePests(samplePests);
  }
}

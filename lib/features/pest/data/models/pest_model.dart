import 'package:isar/isar.dart';

part 'pest_model.g.dart';

@collection
class PestModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String pestId;

  late String name;
  late String scientificName;
  late String description;
  late String impactLevel; // low, medium, high
  late String controlGuidance;

  String? imageUrl;
  List<String>? cropTypes; // crops affected

  DateTime? createdAt;
  DateTime? updatedAt;

  PestModel({
    required this.pestId,
    required this.name,
    required this.scientificName,
    required this.description,
    required this.impactLevel,
    required this.controlGuidance,
    this.imageUrl,
    this.cropTypes,
    this.createdAt,
    this.updatedAt,
  });

  // Factory constructor for JSON
  factory PestModel.fromJson(Map<String, dynamic> json) {
    return PestModel(
      pestId: json['pestId'] as String,
      name: json['name'] as String,
      scientificName: json['scientificName'] as String? ?? '',
      description: json['description'] as String,
      impactLevel: json['impactLevel'] as String,
      controlGuidance: json['controlGuidance'] as String,
      imageUrl: json['imageUrl'] as String?,
      cropTypes: (json['cropTypes'] as List?)?.cast<String>(),
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pestId': pestId,
      'name': name,
      'scientificName': scientificName,
      'description': description,
      'impactLevel': impactLevel,
      'controlGuidance': controlGuidance,
      'imageUrl': imageUrl,
      'cropTypes': cropTypes,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

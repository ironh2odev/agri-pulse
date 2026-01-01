import 'package:isar/isar.dart';

part 'pest_report_model.g.dart';

@collection
class PestReportModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String reportId;

  late String pestId;
  late String pestName; // Denormalized for easier display

  @Enumerated(EnumType.name)
  late Severity severity;

  String? note;
  String? photoPath;
  String? photoUrl; // Firebase Storage URL after upload

  late double latitude;
  late double longitude;

  late DateTime createdAt;
  DateTime? syncedAt;

  @Enumerated(EnumType.name)
  late SyncStatus syncStatus;

  // For Firebase - user identification (optional for MVP)
  String? userId;

  PestReportModel({
    required this.reportId,
    required this.pestId,
    required this.pestName,
    required this.severity,
    this.note,
    this.photoPath,
    this.photoUrl,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.syncedAt,
    this.syncStatus = SyncStatus.pending,
    this.userId,
  });

  // Factory constructor for Firebase
  factory PestReportModel.fromFirestore(
      Map<String, dynamic> json, String docId) {
    return PestReportModel(
      reportId: docId,
      pestId: json['pestId'] as String,
      pestName: json['pestName'] as String,
      severity: Severity.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => Severity.low,
      ),
      note: json['note'] as String?,
      photoUrl: json['photoUrl'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      syncedAt:
          json['syncedAt'] != null ? DateTime.parse(json['syncedAt']) : null,
      syncStatus: SyncStatus.synced,
      userId: json['userId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'pestId': pestId,
      'pestName': pestName,
      'severity': severity.name,
      'note': note,
      'photoUrl': photoUrl,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt.toIso8601String(),
      'syncedAt': syncedAt?.toIso8601String(),
      'userId': userId,
    };
  }
}

enum Severity {
  low,
  medium,
  high,
}

enum SyncStatus {
  pending,
  syncing,
  synced,
  failed,
}

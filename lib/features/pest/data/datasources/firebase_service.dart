import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:math';
import '../models/pest_report_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collections
  String get reportsCollection => 'pest_reports';

  // Upload pest report to Firestore
  Future<String> uploadPestReport(PestReportModel report) async {
    try {
      final docRef = await _firestore
          .collection(reportsCollection)
          .add(report.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to upload report: $e');
    }
  }

  // Upload photo to Firebase Storage
  Future<String> uploadPhoto(String localPath, String reportId) async {
    try {
      final file = File(localPath);
      final ref = _storage.ref().child('pest_photos/$reportId.jpg');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      throw Exception('Failed to upload photo: $e');
    }
  }

  // Fetch reports within radius (for map view)
  Future<List<PestReportModel>> fetchNearbyReports({
    required double latitude,
    required double longitude,
    required double radiusInKm,
    DateTime? since,
  }) async {
    try {
      // Simple bounding box query (more efficient than geohash for MVP)
      final latDelta = radiusInKm / 111.0; // roughly 111km per degree
      final lngDelta = radiusInKm / (111.0 * cos(latitude * pi / 180));

      Query query = _firestore
          .collection(reportsCollection)
          .where('latitude', isGreaterThan: latitude - latDelta)
          .where('latitude', isLessThan: latitude + latDelta);

      if (since != null) {
        query =
            query.where('createdAt', isGreaterThan: since.toIso8601String());
      }

      final snapshot = await query.get();

      // Filter by longitude in memory (Firestore can't do 2 range queries)
      final reports = snapshot.docs
          .map((doc) => PestReportModel.fromFirestore(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .where((report) =>
              report.longitude > longitude - lngDelta &&
              report.longitude < longitude + lngDelta)
          .toList();

      return reports;
    } catch (e) {
      throw Exception('Failed to fetch reports: $e');
    }
  }

  // Stream of reports for real-time updates (optional)
  Stream<List<PestReportModel>> streamReports({DateTime? since}) {
    Query query = _firestore.collection(reportsCollection);

    if (since != null) {
      query = query.where('createdAt', isGreaterThan: since.toIso8601String());
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => PestReportModel.fromFirestore(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    });
  }
}

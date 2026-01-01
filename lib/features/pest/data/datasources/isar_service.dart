import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/pest_model.dart';
import '../models/pest_report_model.dart';

class IsarService {
  static Isar? _isar;

  static Future<Isar> get instance async {
    if (_isar != null && _isar!.isOpen) {
      return _isar!;
    }

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [PestModelSchema, PestReportModelSchema],
      directory: dir.path,
    );

    return _isar!;
  }

  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}

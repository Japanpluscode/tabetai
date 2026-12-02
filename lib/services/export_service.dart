import 'dart:convert';
import 'dart:io';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants.dart';
import '../models/models.dart';

/// Pretty JSON for the user's data file.
String encodeExport(Map<String, dynamic> data) => const JsonEncoder.withIndent('  ').convert(data);

/// "Download my data" (blueprint 13): asks the server, saves a JSON file, opens the share sheet.
class ExportService {
  Future<void> exportMyData() async {
    try {
      final r = await FirebaseFunctions.instanceFor(region: K.region).httpsCallable('exportMyData').call<Map<dynamic, dynamic>>();
      final json = encodeExport(Map<String, dynamic>.from(jsonDecode(jsonEncode(r.data)) as Map));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/tabetai_my_data.json');
      await file.writeAsString(json);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/json')]));
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      throw AppError(d is Map && d['code'] is String ? d['code'] as String : 'GENERIC');
    }
  }
}

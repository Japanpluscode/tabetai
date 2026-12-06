import 'package:cloud_functions/cloud_functions.dart';
import '../core/constants.dart';
import '../models/models.dart';

/// "See in English": the server translates one restaurant's menu or reviews with Gemini
/// (cached there until the texts change). Keys: `dishId.name`, `dishId.description`, or the review id.
class TranslateService {
  Future<Map<String, String>> fetch(String rid, String kind) async {
    try {
      final r = await FirebaseFunctions.instanceFor(region: K.region).httpsCallable('translateTexts').call<Map<dynamic, dynamic>>({'rid': rid, 'kind': kind});
      final items = (r.data['items'] as Map?) ?? const {};
      return {for (final e in items.entries) e.key as String: e.value as String};
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      throw AppError(d is Map && d['code'] is String ? d['code'] as String : 'GENERIC');
    }
  }
}

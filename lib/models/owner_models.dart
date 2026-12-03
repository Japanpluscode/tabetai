import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/jst.dart';

/// A dish as the owner sees it (includes hidden dishes and sort order).
class OwnerDish {
  final String id, name;
  final int price, order;
  final bool hidden;
  final String description, category;
  const OwnerDish(this.id, this.name, this.price, this.order, this.hidden, {this.description = '', this.category = 'main'});
  factory OwnerDish.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return OwnerDish(d.id, (m['name'] ?? '') as String, ((m['price'] ?? 0) as num).toInt(),
        ((m['order'] ?? 0) as num).toInt(), (m['hidden'] ?? false) as bool,
        description: (m['description'] ?? '') as String, category: (m['category'] ?? 'main') as String);
  }
}

/// A visit as shown in the restaurant's Transactions list.
class OwnerVisit {
  final String id, status, kind;
  final int billTotal, discountAmount;
  final bool flagged;
  final DateTime createdAt;
  const OwnerVisit(this.id, this.status, this.kind, this.billTotal, this.discountAmount, this.flagged, this.createdAt);
  bool get cancelled => status == 'cancelled' || status == 'expired';
  bool get counts => status == 'approved' || status == 'edited';
  bool get canEdit => counts;
  factory OwnerVisit.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final ts = m['createdAt'];
    return OwnerVisit(
      d.id,
      (m['status'] ?? '') as String,
      (m['kind'] ?? 'discount') as String,
      ((m['billTotal'] ?? 0) as num).toInt(),
      ((m['discountAmount'] ?? 0) as num).toInt(),
      (m['flags'] as List?)?.isNotEmpty == true,
      ts is Timestamp ? ts.toDate() : DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class OwnerReview {
  final String id, comment, reply;
  final int stars;
  final bool hidden;
  const OwnerReview(this.id, this.stars, this.comment, this.hidden, {this.reply = ''});
  factory OwnerReview.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return OwnerReview(d.id, ((m['stars'] ?? 0) as num).toInt(), (m['comment'] ?? '') as String, (m['hidden'] ?? false) as bool,
        reply: (m['ownerReply'] ?? '') as String);
  }
}

/// Overview numbers. Only approved or edited visits count; cancelled ones never do.
class OwnerStats {
  final int today, month, discountGiven, flagged, couponsUsed;
  const OwnerStats(this.today, this.month, this.discountGiven, this.flagged, this.couponsUsed);

  factory OwnerStats.from(List<OwnerVisit> visits, DateTime nowJst) {
    var today = 0, month = 0, given = 0, flagged = 0, coupons = 0;
    for (final v in visits.where((v) => v.counts)) {
      final t = toJst(v.createdAt);
      if (t.year == nowJst.year && t.month == nowJst.month) {
        month++;
        given += v.discountAmount;
        if (t.day == nowJst.day) today++;
      }
      if (v.flagged) flagged++;
      if (v.kind == 'coupon') coupons++;
    }
    return OwnerStats(today, month, given, flagged, coupons);
  }
}

/// New dish order after a drag from [oldIndex] to [newIndex] (ReorderableListView semantics).
List<String> reorderedIds(List<String> ids, int oldIndex, int newIndex) {
  final out = [...ids];
  if (newIndex > oldIndex) newIndex -= 1;
  out.insert(newIndex, out.removeAt(oldIndex));
  return out;
}

class OwnerStaff {
  final String uid, role, name, phoneLast4;
  const OwnerStaff(this.uid, this.role, this.name, this.phoneLast4);
  factory OwnerStaff.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return OwnerStaff(d.id, (m['role'] ?? 'staff') as String, (m['name'] ?? '') as String, (m['phoneLast4'] ?? '') as String);
  }
}

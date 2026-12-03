import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/jst.dart';

/// A dish as the owner sees it (includes hidden dishes and sort order).
class OwnerDish {
  final String id, name;
  final int price, order;
  final bool hidden;
  final String description, category, photo;
  const OwnerDish(this.id, this.name, this.price, this.order, this.hidden, {this.description = '', this.category = 'main', this.photo = ''});
  factory OwnerDish.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return OwnerDish(d.id, (m['name'] ?? '') as String, ((m['price'] ?? 0) as num).toInt(),
        ((m['order'] ?? 0) as num).toInt(), (m['hidden'] ?? false) as bool,
        description: (m['description'] ?? '') as String, category: (m['category'] ?? 'main') as String, photo: (m['photo'] ?? '') as String);
  }
}

/// A visit as shown in the restaurant's Transactions list.
class OwnerVisit {
  final String id, status, kind;
  final int billTotal, discountAmount;
  final bool flagged;
  final DateTime createdAt;
  final String customerId; // never shown, only used to tell new from returning customers
  final String customer, ref; // customer = first and last initial only, like "S. K."
  final bool hasBill, stamped, createdCoupon;
  final int percent;
  final int? correctionAmount; // what the customer says the bill really was
  const OwnerVisit(this.id, this.status, this.kind, this.billTotal, this.discountAmount, this.flagged, this.createdAt,
      {this.customerId = '', this.customer = '', this.ref = '', this.hasBill = true, this.stamped = false, this.createdCoupon = false, this.percent = 0, this.correctionAmount});
  bool get edited => status == 'edited';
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
      customerId: (m['uid'] ?? '') as String,
      customer: (m['customerInitials'] ?? '') as String,
      ref: (m['ref'] ?? '') as String,
      hasBill: m['billPath'] != null,
      stamped: m['stamped'] == true,
      createdCoupon: m['createdCouponId'] != null,
      percent: ((m['percent'] ?? 0) as num).toInt(),
      correctionAmount: (m['correctionAmount'] as num?)?.toInt(),
    );
  }
}

class OwnerReview {
  final String id, comment, reply, who; // who = first and last initial only
  final int stars;
  final bool hidden;
  final DateTime? createdAt;
  const OwnerReview(this.id, this.stars, this.comment, this.hidden, {this.reply = '', this.who = '', this.createdAt});
  factory OwnerReview.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return OwnerReview(d.id, ((m['stars'] ?? 0) as num).toInt(), (m['comment'] ?? '') as String, (m['hidden'] ?? false) as bool,
        reply: (m['ownerReply'] ?? '') as String, who: (m['initials'] ?? '') as String, createdAt: (m['createdAt'] as Timestamp?)?.toDate());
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

/// One line of a visit's history (the audit trail the server writes).
class VisitEvent {
  final String action; // edit | cancel | confirm
  final DateTime at;
  final int? from, to;
  const VisitEvent(this.action, this.at, {this.from, this.to});
  factory VisitEvent.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final ts = m['at'];
    return VisitEvent(
      (m['action'] ?? '') as String,
      ts is Timestamp ? ts.toDate() : DateTime.fromMillisecondsSinceEpoch(0),
      from: ((m['old'] as Map?)?['billTotal'] as num?)?.toInt(),
      to: ((m['new'] as Map?)?['billTotal'] as num?)?.toInt(),
    );
  }
}

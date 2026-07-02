import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  FirebaseFirestore? _firestore;

  // Initialize service
  void initialize() {
    try {
      _firestore = FirebaseFirestore.instance;
      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
    }
  }

  // --- Customers CRUD ---

  // Stream of customers
  Stream<List<Map<String, String>>> getCustomersStream() {
    return _firestore!.collection('customers').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final map = data.map((key, val) => MapEntry(key, val.toString()));
        if (!map.containsKey('firestore_id')) {
          map['firestore_id'] = doc.id;
        }
        return map;
      }).toList();
    });
  }

  // Add customer
  Future<void> addCustomer(Map<String, String> customer) async {
    await _firestore!.collection('customers').add(customer);
  }

  // Update customer
  Future<void> updateCustomer(
    String? firestoreId,
    String customerName,
    Map<String, String> updatedFields,
  ) async {
    if (!_isInitialized || _firestore == null) {
      return;
    }

    if (firestoreId != null && firestoreId.isNotEmpty) {
      await _firestore!
          .collection('customers')
          .doc(firestoreId)
          .update(updatedFields);
    } else {
      // Lookup by name
      final query = await _firestore!
          .collection('customers')
          .where('name', isEqualTo: customerName)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.update(updatedFields);
      }
    }
  }

  // --- Orders CRUD ---

  // Stream of orders
  Stream<List<Map<String, String>>> getOrdersStream() {
    return _firestore!.collection('orders').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final map = data.map((key, val) => MapEntry(key, val.toString()));
        if (!map.containsKey('firestore_id')) {
          map['firestore_id'] = doc.id;
        }
        return map;
      }).toList();
    });
  }

  // Add order
  Future<void> addOrder(Map<String, String> order) async {
    await _firestore!.collection('orders').add(order);
  }

  // Update order (e.g. status, comments, images)
  Future<void> updateOrder(
    String? firestoreId,
    String orderId,
    Map<String, String> updatedFields,
  ) async {
    if (!_isInitialized || _firestore == null) {
      return;
    }

    if (firestoreId != null && firestoreId.isNotEmpty) {
      await _firestore!
          .collection('orders')
          .doc(firestoreId)
          .update(updatedFields);
    } else {
      // Lookup by custom id ORD-XXX
      final query = await _firestore!
          .collection('orders')
          .where('id', isEqualTo: orderId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.update(updatedFields);
      }
    }
  }

  // --- Follow-ups CRUD ---

  Stream<List<Map<String, String>>> getFollowUpsStream() {
    return _firestore!.collection('followups').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final map = data.map((key, val) => MapEntry(key, val.toString()));
        if (!map.containsKey('firestore_id')) {
          map['firestore_id'] = doc.id;
        }
        return map;
      }).toList();
    });
  }

  Future<void> addFollowUp(Map<String, String> followup) async {
    await _firestore!.collection('followups').add(followup);
  }

  Future<void> updateFollowUp(
    String? firestoreId,
    String followupId,
    Map<String, String> updatedFields,
  ) async {
    if (!_isInitialized || _firestore == null) return;

    if (firestoreId != null && firestoreId.isNotEmpty) {
      await _firestore!
          .collection('followups')
          .doc(firestoreId)
          .update(updatedFields);
    } else {
      final query = await _firestore!
          .collection('followups')
          .where('id', isEqualTo: followupId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.update(updatedFields);
      }
    }
  }

  Future<void> deleteFollowUp(String firestoreId) async {
    if (!_isInitialized || _firestore == null) return;
    await _firestore!.collection('followups').doc(firestoreId).delete();
  }
}

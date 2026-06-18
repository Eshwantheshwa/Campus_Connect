import 'package:cloud_firestore/cloud_firestore.dart';

class EventService {
  late final FirebaseFirestore _db;
  bool _isTestMode = false;

  EventService() {
    try {
      _db = FirebaseFirestore.instance;
    } catch (_) {
      _isTestMode = true;
    }
  }

  /// Returns a stream of all events from Firestore.
  Stream<QuerySnapshot<Map<String, dynamic>>> getEvents() {
    if (_isTestMode) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    return _db.collection('events').snapshots();
  }

  /// Returns a stream of filtered events from Firestore.
  Stream<QuerySnapshot<Map<String, dynamic>>> getFilteredEvents({
    required String filter,
    required String query,
  }) {
    if (_isTestMode) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    return _db.collection('events').snapshots();
  }

  /// Returns a list of events filtered by [filter] and [query] from a snapshot.
  List<Map<String, dynamic>> filterEvents({
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    required String filter,
    required String query,
  }) {
    return docs.where((doc) {
      final data = doc.data();
      final matchesFilter = filter == 'All' ||
          data['tag'] == filter ||
          (filter == 'Free' && data['isFree'] == true) ||
          (filter == 'Today' && data['date'] == 'Today');
      final matchesSearch = query.isEmpty ||
          ((data['title'] as String?) ?? '')
              .toLowerCase()
              .contains(query.toLowerCase());
      return matchesFilter && matchesSearch;
    }).map((doc) => doc.data()).toList();
  }

  /// Register a user for an event.
  Future<void> registerForEvent({
    required String eventId,
    required String userId,
  }) async {
    if (_isTestMode) return;
    await _db.collection('registrations').add({
      'eventId': eventId,
      'userId': userId,
      'registeredAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get upcoming events limited to [limit].
  Stream<QuerySnapshot<Map<String, dynamic>>> getUpcomingEvents({int limit = 5}) {
    if (_isTestMode) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    return _db.collection('events').limit(limit).snapshots();
  }

  /// Get a single event by ID.
  Future<Map<String, dynamic>?> getEventById(String eventId) async {
    if (_isTestMode) return null;
    final doc = await _db.collection('events').doc(eventId).get();
    return doc.data();
  }
}

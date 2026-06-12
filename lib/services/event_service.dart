import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventService {
  final List<Map<String, dynamic>> _events = [
    {
      'title': 'Hackathon 2025',
      'date': 'May 15-16',
      'venue': 'CSE Block B',
      'colorValue': 0xFF6C63FF,
      'tag': 'Tech',
      'spotsLeft': 200,
      'isFree': true,
    },
    {
      'title': 'Inter-Dept Football',
      'date': 'May 12',
      'venue': 'Sports Ground A',
      'colorValue': 0xFFFFD166,
      'tag': 'Sports',
      'spotsLeft': 50,
      'isFree': true,
    },
    {
      'title': 'Art Exhibition',
      'date': 'May 10',
      'venue': 'Art Block C',
      'colorValue': 0xFF43E8A0,
      'tag': 'Arts',
      'spotsLeft': 50,
      'isFree': true,
    },
    {
      'title': 'Photography Workshop',
      'date': 'May 18',
      'venue': 'Media Lab',
      'colorValue': 0xFFFF6B6B,
      'tag': 'Arts',
      'spotsLeft': 30,
      'isFree': false,
    },
    {
      'title': 'Cultural Night 2025',
      'date': 'May 20',
      'venue': 'Main Hall',
      'colorValue': 0xFFFFD166,
      'tag': 'Social',
      'spotsLeft': 500,
      'isFree': true,
    },
    {
      'title': 'Startup Pitch Competition',
      'date': 'May 22',
      'venue': 'Seminar Hall',
      'colorValue': 0xFF6C63FF,
      'tag': 'Tech',
      'spotsLeft': 100,
      'isFree': false,
    },
  ];

  Stream<QuerySnapshot> getEvents() {
    // Convert mock data to stream that emulates Firestore QuerySnapshot
    return Stream.value(
      _MockQuerySnapshot(_events),
    );
  }

  List<Map<String, dynamic>> filterEvents({required String filter, required String query}) {
    return _events.where((event) {
      final matchesFilter = filter == 'All' ||
          event['tag'] == filter ||
          (filter == 'Free' && event['isFree'] == true) ||
          (filter == 'Today' && event['date'] == 'Today');
      final matchesSearch = query.isEmpty ||
          (event['title'] as String)
              .toLowerCase()
              .contains(query.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
  }
}

// Mock QuerySnapshot implementation
class _MockQuerySnapshot implements QuerySnapshot {
  final List<Map<String, dynamic>> data;

  _MockQuerySnapshot(this.data);

  @override
  List<QueryDocumentSnapshot> get docs => data
      .asMap()
      .entries
      .map((e) => _MockQueryDocumentSnapshot(e.value))
      .toList();

  @override
  int get size => docs.length;

  @override
  bool get empty => docs.isEmpty;

  @override
  SnapshotMetadata get metadata => throw UnimplementedError();

  @override
  List<DocumentChange<QueryDocumentSnapshot>> get docChanges => throw UnimplementedError();

  @override
  Future<void> forEach(void Function(QueryDocumentSnapshot) f) {
    throw UnimplementedError();
  }
}

// Mock QueryDocumentSnapshot implementation
class _MockQueryDocumentSnapshot implements QueryDocumentSnapshot {
  final Map<String, dynamic> _data;

  _MockQueryDocumentSnapshot(this._data);

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

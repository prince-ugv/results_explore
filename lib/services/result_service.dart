import 'package:cloud_firestore/cloud_firestore.dart';

class ResultService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<Map<String, dynamic>> fetchResult({
    required String roll,
    required String registration,
    required String boardId,
  }) async {
    try {
      // Check if result exists in Firestore cache
      final resultId = '${boardId}_${roll}_$registration';
      try {
        final cachedResult = await _firestore
            .collection('results')
            .doc(resultId)
            .get()
            .timeout(Duration(seconds: 5));

        if (cachedResult.exists) {
          print('Found cached result');
          return {
            'success': true,
            'data': cachedResult.data(),
            'fromCache': true,
          };
        }
      } catch (e) {
        print('Firestore read failed: $e');
      }

      // No cached result found
      return {
        'success': false,
        'error': 'No result found in cache.',
        'noCache': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Service error: ${e.toString()}',
      };
    }
  }

  // Get all cached results (for admin/debug purposes)
  static Future<List<Map<String, dynamic>>> getAllCachedResults() async {
    try {
      final snapshot = await _firestore
          .collection('results')
          .orderBy('fetchedAt', descending: true)
          .limit(50)
          .get()
          .timeout(Duration(seconds: 10));

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Failed to get cached results: $e');
      return [];
    }
  }

  // Clear specific result from cache
  static Future<bool> clearCachedResult({
    required String roll,
    required String registration,
    required String boardId,
  }) async {
    try {
      final resultId = '${boardId}_${roll}_$registration';
      await _firestore
          .collection('results')
          .doc(resultId)
          .delete()
          .timeout(Duration(seconds: 5));
      return true;
    } catch (e) {
      print('Failed to clear cached result: $e');
      return false;
    }
  }
}

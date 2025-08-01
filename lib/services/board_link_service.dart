import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class BoardLinkService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _parentCollection = 'board-name';
  
  // Random colors for boards
  static final List<String> _randomColors = [
    '#2196F3', // Blue
    '#4CAF50', // Green
    '#FF9800', // Orange
    '#9C27B0', // Purple
    '#F44336', // Red
    '#00BCD4', // Cyan
    '#795548', // Brown
    '#607D8B', // Blue Grey
    '#3F51B5', // Indigo
    '#009688', // Teal
    '#FF5722', // Deep Orange
    '#673AB7', // Deep Purple
    '#E91E63', // Pink
    '#8BC34A', // Light Green
    '#FFC107', // Amber
  ];
  
  // Map English board names to Bangla names
  static final Map<String, String> _boardNameMap = {
    'Dhaka Board': 'ঢাকা বোর্ড',
    'Chittagong Board': 'চট্টগ্রাম বোর্ড',
    'Rajshahi Board': 'রাজশাহী বোর্ড',
    'Jashore Board': 'যশোর বোর্ড',
    'Comilla Board': 'কুমিল্লা বোর্ড',
    'Barisal Board': 'বরিশাল বোর্ড',
    'Sylhet Board': 'সিলেট বোর্ড',
    'Dinajpur Board': 'দিনাজপুর বোর্ড',
    'Mymensingh Board': 'ময়মনসিংহ বোর্ড',
    'Madrasah Board': 'মাদ্রাসা বোর্ড',
    'Technical Board': 'কারিগরি বোর্ড',
  };

  /// Get all board configurations from Firebase
  static Future<List<Map<String, dynamic>>> getAllBoardConfigs() async {
    try {
      print('Fetching all boards from Firebase...');
      
      // Get all documents from the 'board-name' collection
      final QuerySnapshot snapshot = await _firestore
          .collection(_parentCollection)
          .get();
      
      List<Map<String, dynamic>> boards = [];
      int order = 0;
      
      for (QueryDocumentSnapshot doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Create board config with the data from Firebase and random color
        final board = {
          'id': _generateBoardId(data['nameEnglish'] ?? doc.id),
          'name': data['nameEnglish'] ?? doc.id,
          'nameBangla': data['nameBangla'] ?? _boardNameMap[data['nameEnglish']] ?? '',
          'resultUrl': data['link'] ?? 'https://eboardresults.com/app/',
          'website': data['website'] ?? data['link'] ?? 'https://eboardresults.com/app/',
          'color': _getRandomColor(),
          'isActive': data['isActive'] ?? true,
          'order': order++,
          'docId': doc.id,
        };
        
        boards.add(board);
      }
      
      print('Fetched ${boards.length} boards from Firebase');
      return boards;
      
    } catch (e) {
      print('Error fetching boards from Firebase: $e');
      return [];
    }
  }
  
  /// Generate a unique board ID from board name
  static String _generateBoardId(String boardName) {
    return boardName.toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll('board', '')
        .replaceAll('_', '')
        .trim();
  }
  
  /// Get a random color from the predefined list
  static String _getRandomColor() {
    final random = Random();
    return _randomColors[random.nextInt(_randomColors.length)];
  }
  
  /// Initialize default board configurations in Firebase if none exist
  static Future<void> initializeDefaultConfigs() async {
    try {
      print('Checking if default boards need to be initialized...');
      
      final snapshot = await _firestore.collection(_parentCollection).get();
      
      if (snapshot.docs.isEmpty) {
        print('No boards found in Firebase. Initializing default boards...');
        
        final defaultBoards = [
          {
            'nameEnglish': 'Dhaka Board',
            'nameBangla': 'ঢাকা বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://dhakaeducationboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Chittagong Board',
            'nameBangla': 'চট্টগ্রাম বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://bise-ctg.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Rajshahi Board',
            'nameBangla': 'রাজশাহী বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://rajshahieducationboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Jashore Board',
            'nameBangla': 'যশোর বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://jessoreboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Comilla Board',
            'nameBangla': 'কুমিল্লা বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://comillaeducationboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Barisal Board',
            'nameBangla': 'বরিশাল বোর্ড',
            'link': 'https://result.barisalboard.gov.bd/',
            'website': 'https://result.barisalboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Sylhet Board',
            'nameBangla': 'সিলেট বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://sylhetboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Dinajpur Board',
            'nameBangla': 'দিনাজপুর বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://dinajpureducationboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Mymensingh Board',
            'nameBangla': 'ময়মনসিংহ বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://mymensingheducationboard.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Madrasah Board',
            'nameBangla': 'মাদ্রাসা বোর্ড',
            'link': 'https://eboardresults.com/app/',
            'website': 'https://bmeb.gov.bd/',
            'isActive': true,
          },
          {
            'nameEnglish': 'Technical Board',
            'nameBangla': 'কারিগরি বোর্ড',
            'link': 'https://bteb.gov.bd/',
            'website': 'https://bteb.gov.bd/',
            'isActive': true,
          },
        ];
        
        for (final board in defaultBoards) {
          await addBoard(
            board['nameEnglish'] as String,
            board['nameBangla'] as String,
            board['link'] as String,
            board['website'] as String,
          );
        }
        
        print('Default boards initialized successfully');
      } else {
        print('Boards already exist in Firebase. Skipping initialization.');
      }
    } catch (e) {
      print('Error initializing default boards: $e');
    }
  }
  
  /// Add a new board to Firebase
  static Future<bool> addBoard(String nameEnglish, String nameBangla, String link, [String? website]) async {
    try {
      print('Adding new board: $nameEnglish');
      
      // Add board data directly to the 'board-name' collection
      await _firestore.collection(_parentCollection).add({
        'nameEnglish': nameEnglish,
        'nameBangla': nameBangla,
        'link': link,
        'website': website ?? link, // Use link as website if not provided
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      print('Board "$nameEnglish" added successfully');
      return true;
    } catch (e) {
      print('Error adding board: $e');
      return false;
    }
  }
  
  /// Update board result URL
  static Future<bool> updateBoardResultUrl(String boardName, String docId, String newResultUrl) async {
    try {
      print('Updating board: $boardName, docId: $docId');
      
      await _firestore
          .collection(_parentCollection)
          .doc(docId)
          .update({
        'link': newResultUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('Board "$boardName" updated successfully');
      return true;
    } catch (e) {
      print('Error updating board: $e');
      return false;
    }
  }
  
  /// Delete a board from Firebase
  static Future<bool> deleteBoard(String boardName, String docId) async {
    try {
      print('Deleting board: $boardName, docId: $docId');
      
      await _firestore
          .collection(_parentCollection)
          .doc(docId)
          .delete();
      
      print('Board "$boardName" deleted successfully');
      return true;
    } catch (e) {
      print('Error deleting board: $e');
      return false;
    }
  }
  
  /// Get all board configurations from Firebase as a stream for real-time updates
  static Stream<List<Map<String, dynamic>>> getAllBoardConfigsStream() {
    return _firestore
        .collection(_parentCollection)
        .snapshots()
        .map((snapshot) {
      List<Map<String, dynamic>> boards = [];
      int order = 0;
      
      try {
        for (QueryDocumentSnapshot doc in snapshot.docs) {
          final data = doc.data() as Map<String, dynamic>;
          
          // Create board config with the data from Firebase and random color
          final board = {
            'id': _generateBoardId(data['nameEnglish'] ?? doc.id),
            'name': data['nameEnglish'] ?? doc.id,
            'nameBangla': data['nameBangla'] ?? _boardNameMap[data['nameEnglish']] ?? '',
            'resultUrl': data['link'] ?? 'https://eboardresults.com/app/',
            'website': data['website'] ?? data['link'] ?? 'https://eboardresults.com/app/',
            'color': _getRandomColor(),
            'isActive': data['isActive'] ?? true,
            'order': order++,
            'docId': doc.id,
          };
          
          boards.add(board);
        }
        
        print('Stream updated: ${boards.length} boards from Firebase');
        return boards;
        
      } catch (e) {
        print('Error in stream: $e');
        return <Map<String, dynamic>>[];
      }
    });
  }
}

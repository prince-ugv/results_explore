import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/board_link_service.dart';
import 'webview_screen.dart';
import 'admin_login_screen.dart';

class BoardSelectionScreen extends StatefulWidget {
  const BoardSelectionScreen({super.key});

  @override
  State<BoardSelectionScreen> createState() => _BoardSelectionScreenState();
}

class _BoardSelectionScreenState extends State<BoardSelectionScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize default boards if none exist
    _initializeBoards();
  }

  Future<void> _initializeBoards() async {
    try {
      await BoardLinkService.initializeDefaultConfigs();
    } catch (e) {
      print('Error initializing boards: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () {
            // Secret admin access
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AdminLoginScreen(),
              ),
            );
          },
          child: const Text(
            'Education Boards of Bangladesh',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        backgroundColor: Colors.blue[700],
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            tooltip: 'Developer Info',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Developer Details'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Name:'),
                      const SizedBox(height: 8),
                      const Text('Md. Ayub Islam Prince', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('B.Sc in CSE'),
                      const Text('University Of Global Village (UGV)'),
                      const SizedBox(height: 16),
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        width: double.infinity,
                        height: 1,
                        color: Colors.grey[300],
                      ),
                      const Text('Contact:'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: Text('0xayub.me@gmail.com')),
                          SizedBox(width: 8),
                          IconButton(
                            icon: Icon(Icons.copy, size: 18),
                            tooltip: 'Copy Email',
                            onPressed: () {
                              Clipboard.setData(const ClipboardData(text: '0xayub.me@gmail.com'));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Email copied to clipboard')),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0),
        child: _selectedIndex == 1
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.work_outline, size: 60, color: Colors.blueGrey),
                    SizedBox(height: 24),
                    Text(
                      'This Feature Coming Soon!',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  // Header Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue[600]!, Colors.blue[800]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.school,
                          size: 50,
                          color: Colors.white,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Select Your Education Board',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'শিক্ষা বোর্ড নির্বাচন করুন',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Real-time Boards Grid with StreamBuilder
                  Expanded(
                    child: StreamBuilder<List<Map<String, dynamic>>>(
                      stream: BoardLinkService.getAllBoardConfigsStream(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text('Loading boards...'),
                              ],
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.red,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Error loading boards',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.red,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Please check your internet connection',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        }
                        final boards = snapshot.data ?? [];
                        final activeBoards = boards.where((board) => board['isActive'] == true).toList();
                        activeBoards.sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));
                        if (activeBoards.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No boards available',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Please check your internet connection',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 1.1,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: activeBoards.length,
                          itemBuilder: (context, index) {
                            final board = activeBoards[index];
                            return _buildBoardCard(context, board);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: Container(
        color: const Color.fromARGB(255, 65, 122, 120), // Soft light blue background
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildInlineNavItem(
              icon: Icons.school,
              label: 'JSC/SSC/HSC',
              selected: _selectedIndex == 0,
              onTap: () {
                setState(() {
                  _selectedIndex = 0;
                });
              },
            ),
            _buildInlineNavItem(
              icon: Icons.work_outline,
              label: 'Job Section',
              selected: _selectedIndex == 1,
              onTap: () {
                setState(() {
                  _selectedIndex = 1;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardCard(BuildContext context, Map<String, dynamic> board) {
    final Color cardColor = _parseColor(board['color']);

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () async {
          // Show simple dialog with Cancel and "রেজাল্ট দেখুন" options
          final result = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Container(
                  padding: const EdgeInsets.only(bottom: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey, width: 1),
                    ),
                  ),
                  child: Text(
                    board['name'] ?? 'Board',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                content: const Text(
                  'আপনি কি রেজাল্ট দেখতে চান ?',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'রেজাল্ট দেখুন',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              );
            },
          );

          if (result == true) {
            // Open in WebView using resultUrl (dynamic link)
            final url = board['resultUrl'] ?? board['website'] ?? '';
            if (url.isNotEmpty) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => WebViewScreen(
                    url: url,
                    title: board['name'] ?? 'Board Website',
                    forceBoard: (
                      (board['name']?.toString().toLowerCase().contains('dhaka') == true || board['key'] == 'dhaka') ? 'dhaka' :
                      (board['name']?.toString().toLowerCase().contains('rajshahi') == true || board['key'] == 'rajshahi') ? 'rajshahi' :
                      (board['name']?.toString().toLowerCase().contains('sylhet') == true || board['key'] == 'sylhet') ? 'sylhet' :
                      null
                    ),
                  ),
                ),
              );
            }
          }
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              colors: [
                cardColor.withOpacity(0.1),
                cardColor.withOpacity(0.2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),

                // Board Name in English
                Text(
                  board['name'] ?? 'Board',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Board Name in Bangla
                Text(
                  board['nameBangla'] ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    color: cardColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    ); // <-- Properly closes the Card widget
  }

  Widget _buildInlineNavItem({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
        decoration: selected
            ? BoxDecoration(
                color: const Color.fromARGB(50, 129, 202, 212), // More prominent active tab color
                borderRadius: BorderRadius.circular(18),
              )
            : null,
        child: Row(
          children: [
            Icon(icon, color: selected ? const Color.fromARGB(255, 201, 225, 245) : Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color.fromARGB(255, 247, 248, 248) : const Color.fromARGB(214, 255, 255, 255),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) {
      return Colors.blue;
    }
    try {
      String hexColor = colorString.replaceAll('#', '');
      return Color(int.parse('FF$hexColor', radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }
}

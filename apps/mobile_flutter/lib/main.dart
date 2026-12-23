import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const EqualAiApp());
}

class EqualAiApp extends StatelessWidget {
  const EqualAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EQUAL AI+',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFFFFF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A846),
          primary: const Color(0xFF00A846),
        ),
      ),
      home: const EqualHomeScreen(),
    );
  }
}

class EqualHomeScreen extends StatefulWidget {
  const EqualHomeScreen({super.key});

  @override
  State<EqualHomeScreen> createState() => _EqualHomeScreenState();
}

class _EqualHomeScreenState extends State<EqualHomeScreen> {
  int _selectedTab = 0;
  bool _isAssistantOn = false;
  String _backendUrl = 'https://i-m-your-assistant.onrender.com';

  final List> _callLogs = [
    {
      'name': 'Amazon',
      'subtitle': 'Missed by Assistant',
      'date': '11 Apr',
      'initials': 'AM',
      'unread': '0',
    },
    {
      'name': 'Khadija Student',
      'subtitle': 'Missed by Assistant',
      'date': '10 Apr',
      'initials': 'KS',
      'unread': '0',
    },
    {
      'name': 'Amazon',
      'subtitle': 'Missed by Assistant',
      'date': '10 Apr',
      'initials': 'AM',
      'unread': '1',
    },
  ];

  void _openChatSheet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => AssistantChatScreen(backendUrl: _backendUrl),
      ),
    );
  }

  void _openSettings() {
    final urlController = TextEditingController(text: _backendUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Settings'),
        content: TextField(
          controller: urlController,
          decoration: const InputDecoration(
            labelText: 'Render API URL',
            hintText: 'https://i-m-your-assistant.onrender.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A846),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _backendUrl =
                    urlController.text.trim().replaceAll(RegExp(r'/$'), '');
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            _selectedTab == 0 ? _buildChatsHome() : _buildProfileTab(),
            Positioned(
              left: 24,
              right: 24,
              bottom: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _buildNavPill(0, Icons.chat_bubble_rounded, 'Chats',
                            badge: '14'),
                        const SizedBox(width: 6),
                        _buildNavPill(1, Icons.person_rounded, 'You'),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _openChatSheet,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00A846),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00A846).withOpacity(0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.apps_rounded,
                          color: Colors.white, size: 30),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavPill(int index, IconData icon, String label,
      {String? badge}) {
    final active = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF1F3F5) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: active ? const Color(0xFF00A846) : Colors.black54,
                  size: 22,
                ),
                if (badge != null)
                  Positioned(
                    right: -10,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: active ? const Color(0xFF00A846) : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatsHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00A846),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.apps_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'equal ai',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A7E35),
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: _openSettings,
                icon: const Icon(Icons.settings_outlined,
                    color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F1E7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE7DFCF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00A846).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.smart_toy_rounded,
                          color: Color(0xFF00A846), size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isAssistantOn
                                ? 'Equal AI is active'
                                : 'Equal is off till 9 AM',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isAssistantOn
                                ? 'Assistant answers your calls now'
                                : 'Calls ring you directly till then',
                            style: const TextStyle(
                                fontSize: 13, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isAssistantOn,
                      activeColor: const Color(0xFF00A846),
                      onChanged: (v) => setState(() => _isAssistantOn = v),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "You're on Free: Equal answers 9 AM to 5 PM",
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEDF7F0), Color(0xFFDDF3E4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '★ SAY HELLO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Talk to your assistant',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0A7E35),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Try talking to your assistant about what all it can do',
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A846),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 10),
                        ),
                        onPressed: _openChatSheet,
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: const Text(
                          'Call Now',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFF00A846),
                  child: Icon(Icons.face_3_rounded,
                      color: Colors.white, size: 46),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'CHATS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 0.6,
                ),
              ),
              Icon(Icons.search_rounded, color: Colors.black87),
            ],
          ),
          const SizedBox(height: 12),
          ..._callLogs.map((log) => _buildCallLogTile(log)),
        ],
      ),
    );
  }

  Widget _buildCallLogTile(Map<String, String> log) {
    final unread = log['unread'] != '0';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.only(bottom: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF0F0F0)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFFE9ECEF),
            child: Text(
              log['initials'] ?? 'AI',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      log['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      log['date'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: unread
                            ? const Color(0xFF00A846)
                            : Colors.black45,
                        fontWeight:
                            unread ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_missed_rounded,
                        size: 16, color: Colors.redAccent),
                    const SizedBox(width: 6),
                    Text(
                      log['subtitle'] ?? '',
                      style: const TextStyle(
                          fontSize: 14, color: Colors.black54),
                    ),
                    const Spacer(),
                    if (unread)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: const BoxDecoration(
                          color: Color(0xFF00A846),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          log['unread'] ?? '1',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Color(0xFFDDE2E5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 8),
                  ),
                  onPressed: _openChatSheet,
                  child: const Text('Call back  >'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFF00A846),
              child: Icon(Icons.person_rounded, size: 46, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const Text(
              'EQUAL AI+ User',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _backendUrl,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A846),
                foregroundColor: Colors.white,
              ),
              onPressed: _openSettings,
              icon: const Icon(Icons.settings_outl
                                             icon: const Icon(Icons.settings_outlined),
              label: const Text('Change Backend URL'),
            ),
          ],
        ),
      ),
    );
  }
}

class AssistantChatScreen extends StatefulWidget {
  final String backendUrl;
  const AssistantChatScreen({super.key, required this.backendUrl});

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final _messages = [
    {
      'role': 'assistant',
      'content':
          'Namaste! Main aapka EQUAL AI+ assistant hoon. Aaj main aapki kya madad karun?',
    },
  ];
  bool _isLoading = false;

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _isLoading = true;
    });
    _controller.clear();

    try {
      final response = await http
          .post(
            Uri.parse('${widget.backendUrl}/api/v1/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'messages': _messages,
              'companion_name': 'EQUAL AI+',
              'language': 'hinglish',
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _messages.add({
            'role': 'assistant',
            'content': data['reply'] ?? 'Jawab nahi mila.',
          });
        });
      } else {
        setState(() {
          _messages.add({
            'role': 'assistant',
            'content': 'Server error (${response.statusCode}).',
          });
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content':
              'Backend connect nahi hua. INTERNET permission aur Render URL check karein.',
        });
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        title: const Text(
          'EQUAL AI+ Assistant',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (ctx, i) {
                final msg = _messages[i];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF00A846)
                          : const Color(0xFFF1F3F5),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      msg['content'] ?? '',
                      style: TextStyle(
                        fontSize: 15,
                        color: isUser ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const LinearProgressIndicator(color: Color(0xFF00A846)),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Assistant se baat karein...',
                      filled: true,
                      fillColor: const Color(0xFFF1F3F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF00A846),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

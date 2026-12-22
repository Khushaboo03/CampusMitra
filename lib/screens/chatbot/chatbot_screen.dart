import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/navigation_controller.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/chat_message.dart';
import '../../models/navigation_route.dart';
import '../../services/chatbot_service.dart';
import '../map/campus_map_screen.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _input = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_UiChatMessage>[];
  bool _busy = false;

  final _quickQuestions = [
    'How do I get to the Computer Lab?',
    'Where is the library?',
    'Nearest Canteen',
    'Navigate to Admin',
    'Which floor is Room 101?',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      _UiChatMessage(
        id: 'welcome',
        isBot: true,
        text:
            '🤖 Hi! I\'m your Campus Assistant.\n\nI can help you find rooms, buildings and calculate 3D walking directions across campus.',
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend([String? presetText]) async {
    final text = presetText ?? _input.text.trim();
    if (text.isEmpty || _busy) return;

    if (presetText == null) {
      _input.clear();
    }

    setState(() {
      _messages.add(
        _UiChatMessage(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          isBot: false,
          text: text,
          timestamp: DateTime.now(),
        ),
      );
      _busy = true;
    });
    _scrollToBottom();

    try {
      final nav = context.read<NavigationController>();
      final chatbot = context.read<ChatbotService>();

      final response = await chatbot.sendMessage(
        text,
        startNodeId: nav.startNode ?? 'N001',
      );

      if (mounted) {
        setState(() {
          _messages.add(
            _UiChatMessage(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              isBot: true,
              text: response.replyText,
              route: response.route,
              destinationLabel: response.destination?.name,
              timestamp: DateTime.now(),
            ),
          );
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(
            _UiChatMessage(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              isBot: true,
              text: 'Assistant is temporarily unavailable. You can search manually.',
              timestamp: DateTime.now(),
            ),
          );
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open3DNavigation(NavigationRoute route) {
    final nav = context.read<NavigationController>();
    nav.openRoute(route);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CampusMapScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Assistant'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: Column(
        children: [
          const OfflineBanner(),

          // Message Bubbles List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _ChatBubble(
                  message: msg,
                  onNavigate: msg.route != null ? () => _open3DNavigation(msg.route!) : null,
                );
              },
            ),
          ),

          // Quick Questions Chips Bar (Section 15)
          Container(
            height: 48,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickQuestions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final q = _quickQuestions[i];
                return ActionChip(
                  label: Text(
                    q,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: const Color(0xFFEBF3FB),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  onPressed: _busy ? null : () => _handleSend(q),
                );
              },
            ),
          ),

          // Message Input Field with Mic & Send Buttons (Section 15)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      decoration: InputDecoration(
                        hintText: 'Ask something... (e.g. Where is the library?)',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onSubmitted: (_) => _handleSend(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Voice Mic Placeholder
                  IconButton(
                    tooltip: 'Voice Search',
                    icon: const Icon(Icons.mic, color: Color(0xFF0F4C81)),
                    onPressed: () {
                      showAppSnackBar(
                        context,
                        'Voice input: Listening... (Speak your destination)',
                      );
                      _input.text = 'Take me to the computer lab';
                    },
                  ),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF0F4C81),
                    child: IconButton(
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white, size: 20),
                      onPressed: _busy ? null : () => _handleSend(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UiChatMessage {
  _UiChatMessage({
    required this.id,
    required this.isBot,
    required this.text,
    this.route,
    this.destinationLabel,
    required this.timestamp,
  });

  final String id;
  final bool isBot;
  final String text;
  final NavigationRoute? route;
  final String? destinationLabel;
  final DateTime timestamp;
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    this.onNavigate,
  });

  final _UiChatMessage message;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    final timeStr = DateFormat('HH:mm').format(message.timestamp);

    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isBot ? Colors.white : const Color(0xFF0F4C81),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isBot ? 4 : 16),
            bottomRight: Radius.circular(isBot ? 16 : 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isBot ? Colors.black87 : Colors.white,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),

            // Navigation CTA button inside bubble (Section 18 & 19)
            if (message.route != null) ...[
              const SizedBox(height: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.view_in_ar, size: 16),
                label: const Text('Open 3D Route'),
                onPressed: onNavigate,
              ),
            ],

            Text(
              timeStr,
              style: TextStyle(
                color: isBot ? Colors.grey : Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

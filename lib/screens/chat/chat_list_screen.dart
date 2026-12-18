import 'package:flutter/material.dart';
import 'chat_screen.dart';

const Color _kBackground = Color(0xFF0D0D0D);
const Color _kSurface = Color(0xFF1A1717);
const Color _kGold = Color(0xFFCBA35C);
const Color _kBorder = Color(0xFF2A2626);
const Color _kMutedText = Color(0xFF9B9B9B);
const Color _kMaroon = Color(0xFF7A1F35);

class _Convo {
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  const _Convo({required this.name, required this.lastMessage, required this.time, this.unread = 0});
}

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final List<_Convo> _convos = const [
    _Convo(name: 'Ahmed Khan', lastMessage: 'Is the room still available?', time: '2h ago', unread: 3),
    _Convo(name: 'Sara Malik', lastMessage: 'I will visit tomorrow morning.', time: '5h ago'),
    _Convo(name: 'Bilal Iqbal', lastMessage: 'Can we negotiate the rent?', time: 'Yesterday', unread: 1),
    _Convo(name: 'Zara Hussain', lastMessage: 'Thanks, I will confirm by evening.', time: 'Yesterday'),
    _Convo(name: 'Usman Tariq', lastMessage: 'What utilities are included?', time: '2 days ago'),
    _Convo(name: 'Nadia Farooq', lastMessage: 'Okay, see you then!', time: '3 days ago'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBackground,
      appBar: AppBar(
        backgroundColor: _kSurface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Image.asset('assets/icons/appicon.png', height: 30),
        ),
        title: const Text(
          'Messages',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _kBorder),
        ),
      ),
      body: _convos.isEmpty
          ? _buildEmpty()
          : ListView.separated(
              itemCount: _convos.length,
              separatorBuilder: (_, __) => Divider(color: _kBorder, height: 1, indent: 72),
              itemBuilder: (context, index) => _buildTile(_convos[index]),
            ),
    );
  }

  Widget _buildTile(_Convo c) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen()));
      },
      child: Container(
        color: _kBackground,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: _kSurface,
              child: Icon(Icons.person, color: _kGold, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Text(
                        c.time,
                        style: const TextStyle(color: _kMutedText, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.unread > 0 ? Colors.white70 : _kMutedText,
                            fontSize: 12,
                            fontWeight: c.unread > 0 ? FontWeight.w500 : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (c.unread > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _kGold,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${c.unread}',
                            style: const TextStyle(
                              color: Color(0xFF0D0D0D),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, color: _kMutedText, size: 56),
          const SizedBox(height: 14),
          const Text(
            'No messages yet',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Start a conversation from a listing',
            style: TextStyle(color: _kMutedText, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

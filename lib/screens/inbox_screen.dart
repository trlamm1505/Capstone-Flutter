import 'package:flutter/material.dart';
import 'package:capstone_flutter/constants/colors.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _activeFilter = 'Tất cả';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _chats = [
    {
      'id': '1',
      'name': 'Alex Wright',
      'role': 'UI/UX Designer',
      'avatarColor': Colors.indigo,
      'lastMsg': 'Chào bạn, tôi muốn đặt hàng thiết kế website landing page...',
      'time': '10:24 AM',
      'unread': true,
      'starred': false,
      'messages': [
        {'isMe': false, 'text': 'Xin chào! Tôi thấy bạn đang tìm dịch vụ thiết kế UI/UX.'},
        {'isMe': true, 'text': 'Đúng vậy ạ, tôi muốn làm một landing page giới thiệu sản phẩm mới.'},
        {'isMe': false, 'text': 'Tuyệt vời. Bạn đã có wireframe hay yêu cầu cụ thể nào chưa?'},
        {'isMe': false, 'text': 'Chào bạn, tôi muốn đặt hàng thiết kế website landing page...'},
      ]
    },
    {
      'id': '2',
      'name': 'Fiverr Support',
      'role': 'Hệ thống',
      'avatarColor': AppColors.primary,
      'lastMsg': 'Tài khoản của bạn đã được xác minh thành công. Hãy bắt đầu trải nghiệm dịch vụ...',
      'time': 'Hôm qua',
      'unread': false,
      'starred': true,
      'messages': [
        {'isMe': false, 'text': 'Chào mừng bạn đến với Fiverr!'},
        {'isMe': false, 'text': 'Tài khoản của bạn đã được xác minh thành công. Hãy bắt đầu trải nghiệm dịch vụ ngay thôi.'},
      ]
    },
    {
      'id': '3',
      'name': 'Sophia Martinez',
      'role': 'Content Writer',
      'avatarColor': Colors.pink,
      'lastMsg': 'Tôi đã gửi bản thảo đầu tiên của bài blog cho bạn, hãy kiểm tra lại nhé.',
      'time': '2 ngày trước',
      'unread': false,
      'starred': false,
      'messages': [
        {'isMe': true, 'text': 'Chào Sophia, bài viết chuẩn SEO cần khoảng 1000 từ nhé.'},
        {'isMe': false, 'text': 'Vâng, tôi đang thực hiện viết bài.'},
        {'isMe': false, 'text': 'Tôi đã gửi bản thảo đầu tiên của bài blog cho bạn, hãy kiểm tra lại nhé.'},
      ]
    },
    {
      'id': '4',
      'name': 'David Miller',
      'role': 'Flutter Developer',
      'avatarColor': Colors.teal,
      'lastMsg': 'Cảm ơn bạn. Dự án đã hoàn thành thành công và code đã push lên git.',
      'time': '3 ngày trước',
      'unread': false,
      'starred': false,
      'messages': [
        {'isMe': false, 'text': 'Tôi đã fix xong các bug liên quan đến API rồi nhé.'},
        {'isMe': true, 'text': 'Cảm ơn David, tôi sẽ build thử.'},
        {'isMe': false, 'text': 'Cảm ơn bạn. Dự án đã hoàn thành thành công và code đã push lên git.'},
      ]
    },
  ];

  List<Map<String, dynamic>> get _filteredChats {
    return _chats.where((chat) {
      final matchesSearch = chat['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          chat['lastMsg'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      
      if (!matchesSearch) return false;

      if (_activeFilter == 'Chưa đọc') {
        return chat['unread'] == true;
      } else if (_activeFilter == 'Gắn sao') {
        return chat['starred'] == true;
      }
      return true;
    }).toList();
  }

  void _openChatRoom(Map<String, dynamic> chat) {
    
    setState(() {
      chat['unread'] = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatRoomScreen(
          chat: chat,
          onMessageSent: (newMsg) {
            setState(() {
              chat['lastMsg'] = newMsg;
              chat['time'] = 'Vừa xong';
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Hộp thư',
          style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm tin nhắn...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                fillColor: const Color(0xFFF1F5F9),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['Tất cả', 'Chưa đọc', 'Gắn sao'].map((filter) {
                final isSelected = _activeFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _activeFilter = filter;
                        });
                      }
                    },
                    selectedColor: AppColors.primary,
                    backgroundColor: const Color(0xFFF1F5F9),
                    elevation: 0,
                    pressElevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: 8),

          Expanded(
            child: _filteredChats.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.mail_outline, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text(
                          'Không có tin nhắn nào',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _filteredChats.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    itemBuilder: (context, index) {
                      final chat = _filteredChats[index];
                      final Color color = chat['avatarColor'] as Color;
                      final String initials = chat['name'].toString().split(' ').map((e) => e[0]).join().take(2);

                      return InkWell(
                        onTap: () => _openChatRoom(chat),
                        child: Container(
                          color: chat['unread'] == true ? AppColors.primary.withOpacity(0.03) : Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: color.withOpacity(0.1),
                                child: Text(
                                  initials,
                                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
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
                                          chat['name'],
                                          style: TextStyle(
                                            fontWeight: chat['unread'] == true ? FontWeight.bold : FontWeight.w600,
                                            fontSize: 14,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        Text(
                                          chat['time'],
                                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            chat['lastMsg'],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: chat['unread'] == true ? AppColors.textDark : const Color(0xFF64748B),
                                              fontWeight: chat['unread'] == true ? FontWeight.w500 : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                        if (chat['unread'] == true) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: AppColors.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          )
                                        ],
                                        if (chat['starred'] == true) ...[
                                          const SizedBox(width: 8),
                                          const Icon(Icons.star, size: 16, color: Colors.amber),
                                        ]
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ChatRoomScreen extends StatefulWidget {
  final Map<String, dynamic> chat;
  final ValueChanged<String> onMessageSent;

  const ChatRoomScreen({
    super.key,
    required this.chat,
    required this.onMessageSent,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<Map<String, dynamic>> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.chat['messages']);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'isMe': true, 'text': text});
      widget.chat['messages'] = _messages;
    });

    widget.onMessageSent(text);
    _messageController.clear();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
      
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {
            _messages.add({
              'isMe': false, 
              'text': 'Cảm ơn thông tin của bạn. Tôi sẽ xem xét và phản hồi sớm nhất có thể!'
            });
            widget.chat['messages'] = _messages;
          });
          widget.onMessageSent('Cảm ơn thông tin của bạn...');
          _scrollToBottom();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.chat['avatarColor'] as Color;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.1),
              child: Text(
                widget.chat['name'].toString().split(' ').map((e) => e[0]).join().take(2),
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chat['name'],
                    style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    widget.chat['role'],
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['isMe'] == true;

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                        bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      msg['text'] ?? '',
                      style: TextStyle(
                        color: isMe ? Colors.white : AppColors.textDark,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(12, 10, 12, MediaQuery.of(context).viewInsets.bottom + 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      fillColor: const Color(0xFFF1F5F9),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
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

extension StringTake on String {
  String take(int count) {
    if (length <= count) return this;
    return substring(0, count);
  }
}

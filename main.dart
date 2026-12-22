import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

// 1. Message model
class ChatMessage {
  final String english;
  final String telugu;
  final bool isMe;
  final DateTime time;

  ChatMessage({
    required this.english,
    required this.telugu,
    required this.isMe,
    required this.time,
  });
}

// 2. Main application
class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat App',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121820),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ChatScreen(),
    );
  }
}

// 3. Chat screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  bool showTelugu = false;

  // Five predefined messages
  final List<ChatMessage> messages = [
    ChatMessage(
      english: "Hello! How are you?",
      telugu: "హలో! మీరు ఎలా ఉన్నారు?",
      isMe: false,
      time: DateTime.now(),
    ),
    ChatMessage(
      english: "I am fine. How about you?",
      telugu: "నేను బాగున్నాను. మీరెలా ఉన్నారు?",
      isMe: true,
      time: DateTime.now(),
    ),
    ChatMessage(
      english: "I am doing great!",
      telugu: "నేను చాలా బాగున్నాను!",
      isMe: false,
      time: DateTime.now(),
    ),
    ChatMessage(
      english: "What are you doing?",
      telugu: "మీరు ఏమి చేస్తున్నారు?",
      isMe: false,
      time: DateTime.now(),
    ),
    ChatMessage(
      english: "I am learning Flutter.",
      telugu: "నేను ఫ్లట్టర్ నేర్చుకుంటున్నాను.",
      isMe: true,
      time: DateTime.now(),
    ),
  ];

  // 4. Send message function
  void sendMessage() {
    String text = messageController.text.trim();

    // Empty message validation
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a message!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      messages.add(
        ChatMessage(
          english: text,
          telugu: text,
          isMe: true,
          time: DateTime.now(),
        ),
      );
    });

    messageController.clear();

    // Automatically scroll to latest message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // 5. Translation toggle
  void toggleLanguage() {
    setState(() {
      showTelugu = !showTelugu;
    });
  }

  // Format timestamp
  String formatTime(DateTime time) {
    String hour = time.hour > 12
        ? '${time.hour - 12}'
        : time.hour == 0
            ? '12'
            : '${time.hour}';

    String minute = time.minute.toString().padLeft(2, '0');

    String period = time.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D2935),
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.teal,
              child: Icon(Icons.person, color: Colors.white),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Ravi",
                  style: TextStyle(fontSize: 18),
                ),
                Text(
                  "Online",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.greenAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: toggleLanguage,
            icon: const Icon(Icons.translate),
            tooltip: "Change language",
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                showTelugu ? "తెలుగు" : "English",
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),

      // Chat message list
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];

                return MessageBubble(
                  message: message,
                  showTelugu: showTelugu,
                  formattedTime: formatTime(message.time),
                );
              },
            ),
          ),

          // Message input section
          ChatInput(
            controller: messageController,
            onSend: sendMessage,
          ),
        ],
      ),
    );
  }
}

// 6. Reusable message bubble widget
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool showTelugu;
  final String formattedTime;

  const MessageBubble({
    super.key,
    required this.message,
    required this.showTelugu,
    required this.formattedTime,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: message.isMe
              ? const Color(0xFF087F75)
              : const Color(0xFF263442),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.isMe ? "Me" : "Ravi",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              showTelugu
                  ? message.telugu
                  : message.english,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formattedTime,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 7. Reusable message input widget
class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      color: const Color(0xFF1D2935),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: "Type a message...",
                filled: true,
                fillColor: const Color(0xFF2B3946),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.teal,
            child: IconButton(
              onPressed: onSend,
              icon: const Icon(
                Icons.send,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
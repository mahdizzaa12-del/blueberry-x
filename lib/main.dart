import 'package:flutter/material.dart';

void main() {
  runApp(const BlueberryApp());
}

class BlueberryApp extends StatelessWidget {
  const BlueberryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BLUEBERRY X',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8055E8),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1020),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: ChatPage(),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController controller = TextEditingController();

  final List<Map<String, dynamic>> messages = [];

  void sendMessage() {
    final text = controller.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add({
        'text': text,
        'user': true,
      });

      messages.add({
        'text':
            'پیام شما دریافت شد! برای پاسخ هوشمند، باید موتور هوش مصنوعی BLUEBERRY X را متصل کنیم.',
        'user': false,
      });
    });

    controller.clear();
  }

  void newChat() {
    setState(() {
      messages.clear();
    });
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF11182B),
        leading: IconButton(
          onPressed: newChat,
          icon: const Icon(Icons.add_comment_rounded),
          tooltip: 'گفت‌وگوی جدید',
        ),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF8055E8),
                    Color(0xFF37B9D6),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BLUEBERRY X',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'دستیار هوشمند شما',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? welcomeScreen()
                : ListView(
                    reverse: true,
                    padding: const EdgeInsets.all(18),
                    children: messages.reversed
                        .map((message) => messageBubble(message))
                        .toList(),
                  ),
          ),

          composer(),
        ],
      ),
    );
  }

  Widget welcomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 45),

          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF8055E8),
                  Color(0xFF37B9D6),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 52,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'سلام! من BLUEBERRY X هستم',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'دستیار شما برای یادگیری، برنامه‌نویسی، '
            'تحلیل اطلاعات و حل مسائل.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.white70,
              height: 1.8,
            ),
          ),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF1B263B),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'نسخه آزمایشی | در انتظار اتصال هوش مصنوعی',
              style: TextStyle(
                color: Color(0xFF61D9B0),
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(height: 35),

          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'از کجا شروع کنیم؟',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 15),

          suggestion(
            Icons.code,
            'برنامه‌نویسی',
            'در برنامه‌نویسی به من کمک کن.',
          ),

          suggestion(
            Icons.lightbulb_outline,
            'ایده‌پردازی',
            'یک ایده خلاقانه به من پیشنهاد بده.',
          ),

          suggestion(
            Icons.school_outlined,
            'یادگیری',
            'یک موضوع جدید به من آموزش بده.',
          ),
        ],
      ),
    );
  }

  Widget suggestion(
    IconData icon,
    String title,
    String prompt,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          controller.text = prompt;
        },
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: const Color(0xFF151F34),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF293550),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFFAC8AFF),
              ),
              const SizedBox(width: 14),
              Text(title),
              const Spacer(),
              const Icon(
                Icons.arrow_back_ios_new,
                size: 15,
                color: Colors.white54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget messageBubble(Map<String, dynamic> message) {
    final isUser = message['user'] as bool;

    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF6949B8)
              : const Color(0xFF19243A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message['text'],
          style: const TextStyle(
            fontSize: 14,
            height: 1.8,
          ),
        ),
      ),
    );
  }

  Widget composer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF11182B),
        border: Border(
          top: BorderSide(
            color: Color(0xFF293550),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => sendMessage(),
              decoration: InputDecoration(
                hintText: 'پیامت را بنویس...',
                filled: true,
                fillColor: const Color(0xFF1B263B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF8055E8),
                  Color(0xFF37B9D6),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: IconButton(
              onPressed: sendMessage,
              icon: const Icon(
                Icons.send_rounded,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

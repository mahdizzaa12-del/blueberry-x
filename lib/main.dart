import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String ollamaUrl =
    'http://10.43.151.202:11434/api/chat';

const String modelName = 'blueberry-x:latest';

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
        scaffoldBackgroundColor:
            const Color(0xFF0B1020),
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
  final TextEditingController controller =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final List<Map<String, String>> messages = [];

  bool isLoading = false;

  final String systemPrompt = '''
تو BLUEBERRY X هستی؛ یک دستیار هوش مصنوعی عمومی،
هوشمند، دقیق، خلاق و مسئولیت‌پذیر.

به طور پیش‌فرض فقط فارسی روان و صحیح صحبت کن.
زبان کاربر را تشخیص بده و در صورت نیاز به همان زبان پاسخ بده.

در برنامه‌نویسی، ریاضیات، مهندسی، آموزش،
تحلیل داده، تحقیق و تولید محتوا کمک کن.

پاسخ‌ها را مستقیم و طبیعی ارائه بده.
مراحل تحلیل داخلی و زنجیره استدلال خصوصی خود را
نمایش نده. فقط پاسخ نهایی و توضیحات مفید را ارائه کن.

اگر چیزی را نمی‌دانی، صادقانه بیان کن.
''';

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || isLoading) return;

    controller.clear();

    setState(() {
      messages.add({
        'role': 'user',
        'content': text,
      });

      isLoading = true;
    });

    _scrollToBottom();

    try {
      final chatMessages = [
        {
          'role': 'system',
          'content': systemPrompt,
        },
        ...messages,
      ];

      final response = await http
          .post(
            Uri.parse(ollamaUrl),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': modelName,
              'messages': chatMessages,
              'stream': false,
              'think': false,
              'keep_alive': '10m',
            }),
          )
          .timeout(const Duration(minutes: 5));

      if (response.statusCode != 200) {
        throw Exception(
          'خطای سرور: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      final answer = data['message']['content']
          .toString()
          .trim();

      if (answer.isEmpty) {
        throw Exception('پاسخ موتور خالی است.');
      }

      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'assistant',
          'content': answer,
        });
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        messages.add({
          'role': 'assistant',
          'content':
              'ارتباط با موتور هوش مصنوعی برقرار نشد.\n'
              'جزئیات خطا: $e',
        });
      });

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        _scrollToBottom();
      }
    }
  }

  void newChat() {
    if (isLoading) return;

    setState(() {
      messages.clear();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget welcomeScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF8055E8),
                    Color(0xFF37B9D6),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 45,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 25),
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
              'چه کاری می‌توانم برایت انجام دهم؟',
              style: TextStyle(
                fontSize: 15,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget messageBubble(
      Map<String, String> message) {
    final isUser = message['role'] == 'user';

    return Align(
      alignment: isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width * 0.86,
        ),
        margin: const EdgeInsets.symmetric(
          vertical: 7,
          horizontal: 12,
        ),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF6949B8)
              : const Color(0xFF19243A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: SelectableText(
          message['content'] ?? '',
          style: const TextStyle(
            fontSize: 14,
            height: 1.9,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget composer() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF11182B),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => sendMessage(),
                decoration: InputDecoration(
                  hintText: 'پیامت را بنویس...',
                  filled: true,
                  fillColor:
                      const Color(0xFF1B263B),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF8055E8),
                    Color(0xFF37B9D6),
                  ],
                ),
                borderRadius:
                    BorderRadius.circular(16),
              ),
              child: IconButton(
                onPressed:
                    isLoading ? null : sendMessage,
                icon: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF11182B),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BLUEBERRY X',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            Text(
              'دستیار هوشمند',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white60,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: newChat,
            icon: const Icon(Icons.add_comment_rounded),
            tooltip: 'گفتگوی جدید',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? welcomeScreen()
                : ListView.builder(
                    controller: scrollController,
                    padding:
                        const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    itemCount: messages.length +
                        (isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == messages.length) {
                        return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('BLUEBERRY X در حال پاسخ است...'),
                            ],
                          ),
                        );
                      }

                      return messageBubble(
                        messages[index],
                      );
                    },
                  ),
          ),
          composer(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }
}

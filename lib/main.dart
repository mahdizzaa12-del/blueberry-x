import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

const String ollamaUrl =
    'http://10.43.151.202:11434/api/chat';

const String modelName = 'blueberry-x:latest';

const String systemPrompt = '''
تو BLUEBERRY X هستی؛ یک دستیار هوش مصنوعی عمومی،
پیشرفته، خلاق، دقیق و مسئولیت‌پذیر.

به طور پیش‌فرض فقط فارسی روان و صحیح صحبت کن.
زبان کاربر را تشخیص بده و به زبان مناسب پاسخ بده.

در برنامه‌نویسی، ریاضیات، مهندسی، آموزش،
تحلیل داده، تحقیق و تولید محتوا کمک کن.

پاسخ‌ها را مستقیم، طبیعی و مفید ارائه بده.
مراحل تحلیل داخلی خود را نمایش نده.
اطلاعات نادرست نساز و محدودیت‌هایت را صادقانه بیان کن.
''';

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

class ChatMessage {
  final String role;
  final String content;

  const ChatMessage({
    required this.role,
    required this.content,
  });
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

  final List<ChatMessage> messages = [];

  bool isLoading = false;

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || isLoading) return;

    controller.clear();

    setState(() {
      messages.add(
        ChatMessage(role: 'user', content: text),
      );
      isLoading = true;
    });

    scrollToBottom();

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);

    try {
      final uri = Uri.parse(ollamaUrl);

      final request = await client.postUrl(uri).timeout(
        const Duration(seconds: 20),
      );

      request.headers.contentType = ContentType.json;

      request.write(
        jsonEncode({
          'model': modelName,
          'messages': [
            {
              'role': 'system',
              'content': systemPrompt,
            },
            ...messages.map(
              (message) => {
                'role': message.role,
                'content': message.content,
              },
            ),
          ],
          'stream': false,
          'think': false,
          'keep_alive': '10m',
          'options': {
            'num_predict': 128,
          },
        }),
      );

      final response = await request.close().timeout(
        const Duration(minutes: 5),
      );

      final responseText = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(minutes: 5));

      if (response.statusCode != 200) {
        throw HttpException(
          'خطای سرور: ${response.statusCode}\n$responseText',
        );
      }

      final data = jsonDecode(responseText);

      final answer = data['message']?['content']
          ?.toString()
          .trim();

      if (answer == null || answer.isEmpty) {
        throw Exception('پاسخ موتور خالی است.');
      }

      if (!mounted) return;

      setState(() {
        messages.add(
          ChatMessage(
            role: 'assistant',
            content: answer,
          ),
        );
      });

    } on SocketException {
      addError(
        'اتصال به موتور برقرار نشد. '
        'مطمئن شو لپ‌تاپ روشن است و Ollama اجرا می‌شود.',
      );

    } on TimeoutException {
      addError(
        'پاسخ‌گویی بیش از حد طول کشید. '
        'دوباره امتحان کن.',
      );

    } on HttpException catch (e) {
      addError(e.message);

    } catch (e) {
      addError('خطای غیرمنتظره:\n$e');

    } finally {
      client.close(force: true);

      if (mounted) {
        setState(() {
          isLoading = false;
        });

        scrollToBottom();
      }
    }
  }

  void addError(String text) {
    if (!mounted) return;

    setState(() {
      messages.add(
        ChatMessage(
          role: 'assistant',
          content: text,
        ),
      );
    });
  }

  void newChat() {
    if (isLoading) return;

    setState(() {
      messages.clear();
    });

    controller.clear();
  }

  void scrollToBottom() {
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

  // لوگوی اصلی BLUEBERRY X
  // دقیقاً همان ایموجی بلوبری

  Widget blueberryLogo() {
    return const Text(
      '🫐',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 82,
        height: 1.2,
      ),
    );
  }

  Widget welcomeScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            blueberryLogo(),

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
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white70,
              ),
            ),

            const SizedBox(height: 30),

            suggestion('برنامه‌نویسی'),
            suggestion('آموزش و یادگیری'),
            suggestion('تحلیل و حل مسائل'),
          ],
        ),
      ),
    );
  }

  Widget suggestion(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: () {
          controller.text = 'در زمینه $title به من کمک کن.';
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(title),
        ),
      ),
    );
  }

  Widget messageBubble(ChatMessage message) {
    final isUser = message.role == 'user';

    return Align(
      alignment: isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width * 0.88,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 7,
        ),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF6949B8)
              : const Color(0xFF19243A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: SelectableText(
          message.content,
          textDirection: TextDirection.rtl,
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
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 15),
      decoration: const BoxDecoration(
        color: Color(0xFF11182B),
        border: Border(
          top: BorderSide(
            color: Color(0xFF293550),
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => sendMessage(),
                decoration: InputDecoration(
                  hintText: 'پیامت را بنویس...',
                  filled: true,
                  fillColor: const Color(0xFF1B263B),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 14,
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
                onPressed: isLoading ? null : sendMessage,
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

        leadingWidth: 55,

        leading: const Center(
          child: Text(
            '🫐',
            style: TextStyle(fontSize: 30),
          ),
        ),

        title: const Text(
          'BLUEBERRY X',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),

        actions: [
          IconButton(
            onPressed: newChat,
            icon: const Icon(Icons.add_comment_rounded),
            tooltip: 'گفت‌وگوی جدید',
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
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                    ),
                    itemCount:
                        messages.length + (isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == messages.length) {
                        return const Padding(
                          padding: EdgeInsets.all(20),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'BLUEBERRY X در حال پاسخ است...',
                              ),
                            ],
                          ),
                        );
                      }

                      return messageBubble(messages[index]);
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

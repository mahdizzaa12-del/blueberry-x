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

const Color bgColor = Color(0xFF212121);
const Color panelColor = Color(0xFF171717);
const Color inputColor = Color(0xFF303030);
const Color borderColor = Color(0xFF414141);
const Color textColor = Color(0xFFECECEC);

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
        scaffoldBackgroundColor: bgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8055E8),
          brightness: Brightness.dark,
        ),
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

  final FocusNode inputFocusNode = FocusNode();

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
      final request = await client
          .postUrl(Uri.parse(ollamaUrl))
          .timeout(const Duration(seconds: 20));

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
            'num_predict': 256,
          },
        }),
      );

      final response = await request
          .close()
          .timeout(const Duration(minutes: 5));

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
        'لپ‌تاپ و Ollama را بررسی کن.',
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

  Widget welcomeScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 650,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '🫐',
                style: TextStyle(
                  fontSize: 75,
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'با چه چیزی می‌توانم کمکت کنم؟',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 35),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  suggestion(
                    '💻 برنامه‌نویسی',
                    'در برنامه‌نویسی به من کمک کن.',
                  ),
                  suggestion(
                    '🧠 ایده‌پردازی',
                    'چند ایده خلاقانه به من بده.',
                  ),
                  suggestion(
                    '📚 آموزش',
                    'یک موضوع جدید به من آموزش بده.',
                  ),
                  suggestion(
                    '✍️ نویسندگی',
                    'در نوشتن یک متن به من کمک کن.',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget suggestion(String title, String prompt) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        setState(() {
          controller.text = prompt;
        });

        inputFocusNode.requestFocus();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: inputColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget messageBubble(ChatMessage message) {
    final isUser = message.role == 'user';

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth:
                MediaQuery.of(context).size.width * 0.82,
          ),
          margin: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 12,
          ),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: inputColor,
            borderRadius: BorderRadius.circular(22),
          ),
          child: SelectableText(
            message.content,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: textColor,
              fontSize: 15,
              height: 1.8,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 17,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🫐',
            style: TextStyle(fontSize: 27),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: SelectableText(
              message.content,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: textColor,
                fontSize: 15,
                height: 1.9,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget loadingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          Text(
            '🫐',
            style: TextStyle(fontSize: 25),
          ),
          SizedBox(width: 13),
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white70,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'در حال فکر کردن...',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget composer() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 5),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 760,
            ),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: inputColor,
                    borderRadius: BorderRadius.circular(27),
                    border: Border.all(
                      color: borderColor,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          focusNode: inputFocusNode,
                          minLines: 1,
                          maxLines: 6,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          textInputAction:
                              TextInputAction.newline,
                          decoration: const InputDecoration(
                            hintText:
                                'از BLUEBERRY X هر چیزی بپرس...',
                            hintStyle: TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 19,
                            ),
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                          onSubmitted: (_) => sendMessage(),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(7),
                        child: IconButton.filled(
                          onPressed:
                              isLoading ? null : sendMessage,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                          ),
                          icon: const Icon(
                            Icons.arrow_upward_rounded,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'BLUEBERRY X ممکن است اشتباه کند. پاسخ‌ها را بررسی کن.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget sideDrawer() {
    return Drawer(
      width: 290,
      backgroundColor: panelColor,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Text(
                    '🫐',
                    style: TextStyle(fontSize: 34),
                  ),

                  const SizedBox(width: 12),

                  const Text(
                    'BLUEBERRY X',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(
              color: borderColor,
            ),

            ListTile(
              leading: const Icon(
                Icons.add,
                color: Colors.white,
              ),
              title: const Text('گفت‌وگوی جدید'),
              onTap: () {
                Navigator.pop(context);
                newChat();
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.chat_bubble_outline,
                color: Colors.white70,
              ),
              title: const Text('گفت‌وگوی فعلی'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            const Spacer(),

            const Divider(
              color: borderColor,
            ),

            ListTile(
              leading: const Text(
                '🫐',
                style: TextStyle(fontSize: 25),
              ),
              title: const Text('BLUEBERRY X'),
              subtitle: const Text(
                'مدل blueberry-x:latest',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: sideDrawer(),

      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        leading: Builder(
          builder: (context) {
            return IconButton(
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              icon: const Icon(
                Icons.menu_rounded,
                color: Colors.white,
              ),
            );
          },
        ),

        title: const Row(
          children: [
            Text(
              '🫐',
              style: TextStyle(fontSize: 26),
            ),

            SizedBox(width: 10),

            Text(
              'BLUEBERRY X',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: Colors.white,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: newChat,
            tooltip: 'گفت‌وگوی جدید',
            icon: const Icon(
              Icons.edit_square,
              color: Colors.white70,
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? welcomeScreen()
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 800,
                      ),
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        itemCount: messages.length +
                            (isLoading ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == messages.length) {
                            return loadingIndicator();
                          }

                          return messageBubble(
                            messages[index],
                          );
                        },
                      ),
                    ),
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
    inputFocusNode.dispose();
    super.dispose();
  }
}

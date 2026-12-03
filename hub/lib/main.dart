import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:turtagent_hub/features/chat/presentation/chat.dart';
import 'package:turtagent_hub/features/conversations/presentation/conversations_sidebar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final _chatContainerController = ChatContainerController();
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatContainer = ChatContainer(controller: _chatContainerController);

    _newChat();

    return DynamicColorBuilder(
      builder: (ColorScheme? light, ColorScheme? dark) {
        light = light ?? ColorScheme.fromSeed(seedColor: Color(0xFF00A1BC));
        dark = dark ?? ColorScheme.fromSeed(seedColor: Color(0xFF00A1BC));

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: light,
            scaffoldBackgroundColor: light.surface,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: dark,
            scaffoldBackgroundColor: dark.surface,
          ),
          home: Scaffold(
            appBar: AppBar(
              title: const Text('Strontium Agent Hub'),
              actionsPadding: const EdgeInsets.only(right: 8),
              actions: [
                IconButton(
                  onPressed: _newChat,
                  icon: const Icon(Icons.chat_rounded),
                  tooltip: 'New chat',
                ),
              ],
            ),
            drawer: Drawer(
              child: ConversationsSidebar(
                chatContainerController: _chatContainerController,
              ),
            ),
            body: chatContainer,
          ),
        );
      },
    );
  }

  void _newChat() {
    _chatContainerController.setChat(null);
  }
}

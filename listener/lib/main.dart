import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF071426);
const panel = Color(0xFF10243D);
const blue = Color(0xFF36A9FF);

void main() => runApp(const BurmoldaListener());

class BurmoldaListener extends StatelessWidget {
  const BurmoldaListener({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'BURMOLDA FM',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: navy,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark),
      cardColor: panel,
    ),
    home: const ListenerHome(),
  );
}

class ListenerHome extends StatefulWidget {
  const ListenerHome({super.key});
  @override
  State<ListenerHome> createState() => _ListenerHomeState();
}

class _ListenerHomeState extends State<ListenerHome> {
  int tab = 0;
  String nickname = '';
  bool readChat = false;
  bool weatherAnnouncements = true;

  @override
  void initState() {
    super.initState();
    _loadNickname();
  }

  Future<void> _loadNickname() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('guest_nickname') ?? '';
    if (!mounted) return;
    setState(() => nickname = saved);
    if (saved.isEmpty) _askNickname();
  }

  Future<void> _askNickname() async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Добро пожаловать'),
        content: TextField(
          controller: controller,
          maxLength: 24,
          decoration: const InputDecoration(labelText: 'Твоё имя', hintText: 'Например, Радиослушатель'),
        ),
        actions: [
          FilledButton(
            onPressed: () async {
              final value = controller.text.trim();
              if (value.isEmpty) return;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('guest_nickname', value);
              if (!mounted) return;
              setState(() => nickname = value);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Продолжить'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _RadioPage(),
      _ChatPage(nickname: nickname.isEmpty ? 'Гость' : nickname),
      _VoicePage(
        readChat: readChat,
        weatherAnnouncements: weatherAnnouncements,
        onReadChatChanged: (v) => setState(() => readChat = v),
        onWeatherChanged: (v) => setState(() => weatherAnnouncements = v),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Text('BURMOLDA FM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text(nickname.isEmpty ? 'Гость' : nickname, style: const TextStyle(color: blue))),
          ),
        ],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.radio), label: 'Радио'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Чат'),
          NavigationDestination(icon: Icon(Icons.record_voice_over), label: 'ИИ-голос'),
        ],
      ),
    );
  }
}

class _RadioPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF123B65), Color(0xFF10243D)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: blue.withValues(alpha: .35)),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ИНТЕРНЕТ-РАДИО', style: TextStyle(color: blue, letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.bold)),
          SizedBox(height: 14),
          Text('Твой эфир.\nТвои станции.', style: TextStyle(fontSize: 30, height: 1.12, fontWeight: FontWeight.w800)),
          SizedBox(height: 12),
          Text('Открывай публичные станции BURMOLDA FM', style: TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 26),
      const Text('ПОПУЛЯРНЫЕ СТАНЦИИ', style: TextStyle(fontSize: 12, letterSpacing: 1.5, color: Colors.white60, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const _StationCard(name: 'BURMOLDA FM — Demo', channel: '1015', subtitle: 'Демонстрационная станция'),
      const Center(child: Text('Публичный каталог подключится к серверу', style: TextStyle(color: Colors.white38, fontSize: 12))),
    ],
  );
}

class _ChatPage extends StatefulWidget {
  final String nickname;
  const _ChatPage({required this.nickname});
  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final controller = TextEditingController();
  final messages = <({String name, String text})>[
    (name: 'BURMOLDA FM', text: 'Добро пожаловать в чат станции!'),
    (name: 'Система', text: 'Это предварительный макет. Онлайн-чат подключится к серверу позже.'),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Container(
      width: double.infinity,
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
      child: const Text('ОБЩИЙ ЧАТ СТАНЦИИ  •  ПИШИ ПОД СВОИМ ИМЕНЕМ', style: TextStyle(color: blue, fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.bold)),
    ),
    Expanded(child: ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final m = messages[index];
        return Card(
          color: panel,
          child: ListTile(
            title: Text(m.name, style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
            subtitle: Text(m.text),
          ),
        );
      },
    )),
    Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: Row(children: [
        Expanded(child: TextField(controller: controller, maxLength: 300, decoration: const InputDecoration(counterText: '', hintText: 'Сообщение...', filled: true, fillColor: panel, border: OutlineInputBorder()))),
        const SizedBox(width: 8),
        IconButton.filled(
          onPressed: () {
            final text = controller.text.trim();
            if (text.isEmpty) return;
            setState(() => messages.add((name: widget.nickname, text: text)));
            controller.clear();
          },
          icon: const Icon(Icons.send),
        ),
      ]),
    ),
  ]);
}

class _VoicePage extends StatelessWidget {
  final bool readChat;
  final bool weatherAnnouncements;
  final ValueChanged<bool> onReadChatChanged;
  final ValueChanged<bool> onWeatherChanged;
  const _VoicePage({required this.readChat, required this.weatherAnnouncements, required this.onReadChatChanged, required this.onWeatherChanged});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Text('ИИ-ВЕДУЩИЙ', style: TextStyle(color: blue, letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Голос радиостанции', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      SwitchListTile(
        tileColor: panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        value: weatherAnnouncements,
        onChanged: onWeatherChanged,
        title: const Text('Сообщать погоду'),
        subtitle: const Text('Озвучивать прогноз между музыкальными треками'),
      ),
      const SizedBox(height: 10),
      SwitchListTile(
        tileColor: panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        value: readChat,
        onChanged: onReadChatChanged,
        title: const Text('Читать сообщения чата'),
        subtitle: const Text('Озвучивать только сообщения, прошедшие модерацию'),
      ),
      const SizedBox(height: 16),
      const Card(
        color: panel,
        child: ListTile(
          leading: Icon(Icons.record_voice_over, color: blue, size: 32),
          title: Text('Русский голос ИИ'),
          subtitle: Text('Движок озвучки и выбор голосов подключатся на следующем этапе.'),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text('ИИ не должен прерывать музыку. Все объявления и сообщения ставятся в очередь и звучат между треками.', style: TextStyle(color: Colors.white60)),
      ),
    ],
  );
}

class _StationCard extends StatelessWidget {
  final String name, channel, subtitle;
  const _StationCard({required this.name, required this.channel, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
    color: panel,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    child: ListTile(
      contentPadding: const EdgeInsets.all(14),
      leading: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(color: blue.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.graphic_eq, color: blue, size: 28),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: Text(channel, style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
    ),
  );
}

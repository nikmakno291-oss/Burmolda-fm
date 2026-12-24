import 'package:flutter/material.dart';

const navy = Color(0xFF071426);
const panel = Color(0xFF10243D);
const blue = Color(0xFF36A9FF);

void main() => runApp(const BurmoldaStudio());

class BurmoldaStudio extends StatelessWidget {
  const BurmoldaStudio({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'BURMOLDA FM Studio',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: navy,
      colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.dark),
      cardColor: panel,
    ),
    home: const StudioHome(),
  );
}

class StudioHome extends StatefulWidget {
  const StudioHome({super.key});
  @override
  State<StudioHome> createState() => _StudioHomeState();
}

class _StudioHomeState extends State<StudioHome> {
  double channel = 1015;
  bool aiEnabled = true;

  @override
  Widget build(BuildContext context) {
    final number = channel.round();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Text('BURMOLDA FM  /  STUDIO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        actions: const [Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: Chip(label: Text('STUDIO • PREVIEW')))],
      ),
      body: Row(children: [
        NavigationRail(
          backgroundColor: panel,
          selectedIndex: 0,
          labelType: NavigationRailLabelType.all,
          destinations: const [
            NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Обзор')),
            NavigationRailDestination(icon: Icon(Icons.queue_music), label: Text('Плейлист')),
            NavigationRailDestination(icon: Icon(Icons.record_voice_over), label: Text('ИИ-ведущий')),
            NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Настройки')),
          ],
        ),
        Expanded(child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('ПАНЕЛЬ ЭФИРА', style: TextStyle(color: blue, letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Управление станцией', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _panel('МОЯ СТАНЦИЯ', [
                const Text('Моя первая радиостанция', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Внутренний номер: $number', style: const TextStyle(color: blue, fontSize: 16)),
                const SizedBox(height: 12),
                const Text('Выбери свободный номер от 1 до 9000. Сервер должен проверить, что он не занят.', style: TextStyle(color: Colors.white60)),
                Slider(value: channel, min: 1, max: 9000, divisions: 8999, onChanged: (v) => setState(() => channel = v)),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [Text('1'), Text('9000')]),
              ])),
              const SizedBox(width: 16),
              Expanded(child: _panel('СОСТОЯНИЕ ЭФИРА', [
                const Icon(Icons.graphic_eq, color: blue, size: 48),
                const SizedBox(height: 8),
                const Text('Эфир не запущен', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Подключение к серверу появится в следующем этапе.', style: TextStyle(color: Colors.white60)),
              ])),
            ]),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: _panel('МУЗЫКАЛЬНАЯ ОЧЕРЕДЬ', [
                const ListTile(leading: Icon(Icons.music_note, color: blue), title: Text('Плейлист пока пуст'), subtitle: Text('Добавление и загрузка аудио — следующий этап')),
                const Divider(color: Colors.white12),
                const ListTile(leading: Icon(Icons.queue_music, color: blue), title: Text('Автоматический порядок'), subtitle: Text('После трека — выбранная передача — следующий трек')),
              ])),
              const SizedBox(width: 16),
              Expanded(child: _panel('ИИ-ВЕДУЩИЙ', [
                SwitchListTile(value: aiEnabled, onChanged: (v) => setState(() => aiEnabled = v), title: const Text('ИИ-ведущий'), activeColor: blue),
                const Text('Темы: новости • погода • объявления • рассказы', style: TextStyle(color: Colors.white60)),
                const SizedBox(height: 12),
                const Text('Голос и расписание передач будут настраиваться здесь.', style: TextStyle(color: Colors.white60)),
              ])),
            ]),
          ],
        )),
      ]),
    );
  }

  Widget _panel(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      ...children,
    ]),
  );
}

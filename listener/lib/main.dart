import 'package:flutter/material.dart';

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

class ListenerHome extends StatelessWidget {
  const ListenerHome({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: navy,
      title: const Text('BURMOLDA FM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)),
      actions: const [Padding(padding: EdgeInsets.only(right: 18), child: Icon(Icons.wifi_tethering, color: blue))],
    ),
    body: ListView(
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
        const _StationCard(name: 'Новая станция', channel: 'Свободный эфир', subtitle: 'Здесь появятся публичные станции'),
        const SizedBox(height: 24),
        const Center(child: Text('Каталог подключится к серверу BURMOLDA FM', style: TextStyle(color: Colors.white38, fontSize: 12))),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      backgroundColor: panel,
      selectedIndex: 0,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.radio), label: 'Радио'),
        NavigationDestination(icon: Icon(Icons.search), label: 'Поиск'),
        NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Избранное'),
      ],
    ),
  );
}

class _StationCard extends StatelessWidget {
  final String name, channel, subtitle;
  const _StationCard({required this.name, required this.channel, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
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

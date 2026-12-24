import 'package:flutter/material.dart';

void main() => runApp(const BurmoldaStudio());

class BurmoldaStudio extends StatefulWidget {
  const BurmoldaStudio({super.key});
  @override
  State<BurmoldaStudio> createState() => _BurmoldaStudioState();
}

class _BurmoldaStudioState extends State<BurmoldaStudio> {
  int page = 0, themeIndex = 0;
  bool onAir = false, ai1 = true, ai2 = true, ai3 = true, chatOpen = true;
  double volume = 75;
  final station = TextEditingController(text: 'Burmolda FM');
  final channel = TextEditingController(text: '1015');
  final trackInput = TextEditingController();
  final keyInput = TextEditingController();
  final tracks = <String>[];
  final keys = <String>['OWNER-LOCAL-001'];
  final messages = <String>['Гость_12: Всем привет!', 'RadioFan: Какая сегодня программа?', 'Музыка2026: Отличный эфир!'];

  static const palettes = <List<dynamic>>[
    ['Сине-чёрная', Color(0xFF071426), Color(0xFF10243D), Color(0xFF36A9FF)],
    ['Красно-чёрная', Color(0xFF1B090D), Color(0xFF35151C), Color(0xFFFF4D5A)],
    ['Чёрно-белая', Color(0xFF101010), Color(0xFF242424), Color(0xFFEAEAEA)],
  ];
  Color get bg => palettes[themeIndex][1] as Color;
  Color get panel => palettes[themeIndex][2] as Color;
  Color get accent => palettes[themeIndex][3] as Color;

  @override
  void dispose() {
    station.dispose(); channel.dispose(); trackInput.dispose(); keyInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const names = ['Обзор','Станции','Плейлист','ИИ-система','Чат','Доступ','Сервер','Настройки'];
    const icons = [Icons.dashboard,Icons.radio,Icons.queue_music,Icons.smart_toy,Icons.forum,Icons.key,Icons.dns,Icons.settings];
    return MaterialApp(
      debugShowCheckedModeBanner: false, title: 'BURMOLDA FM Studio',
      theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.dark(primary: accent, surface: panel), useMaterial3: true),
      home: LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final menu = ListView(padding: EdgeInsets.zero, children: [
          DrawerHeader(
            decoration: BoxDecoration(color: panel),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
              Icon(Icons.radio, color: accent, size: 36),
              const SizedBox(height: 8),
              const Text('BURMOLDA STUDIO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
              const Text('ЛИЧНАЯ ПАНЕЛЬ ВЛАДЕЛЬЦА', style: TextStyle(color: Colors.white60, fontSize: 10)),
            ]),
          ),
          for (int i = 0; i < names.length; i++)
            ListTile(
              selected: page == i,
              leading: Icon(icons[i], color: page == i ? accent : null),
              title: Text(names[i]),
              onTap: () { setState(() => page = i); Navigator.pop(context); },
            ),
        ]);
        final content = Column(children: [
          Container(width: double.infinity, color: panel, padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(child: Text(names[page].toUpperCase(), style: TextStyle(color: accent, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
              const Text('ВЛАДЕЛЕЦ', style: TextStyle(color: Colors.white54, fontSize: 10)),
            ])),
          Expanded(child: ListView(padding: EdgeInsets.all(compact ? 14 : 24), children: [_content()])),
        ]);
        return Scaffold(
          drawer: compact ? Drawer(backgroundColor: bg, child: SafeArea(child: menu)) : null,
          appBar: AppBar(
            backgroundColor: bg,
            title: const Text('BURMOLDA FM', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            actions: [
              Icon(Icons.circle, size: 9, color: onAir ? Colors.greenAccent : Colors.orangeAccent),
              const SizedBox(width: 5),
              Padding(padding: const EdgeInsets.only(right: 12), child: Center(
                child: Text(onAir ? 'ЭФИР' : 'СТОП', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)))),
            ],
          ),
          body: compact ? content : Row(children: [
            NavigationRail(backgroundColor: panel, selectedIndex: page,
              onDestinationSelected: (v) => setState(() => page = v),
              labelType: NavigationRailLabelType.all,
              destinations: List.generate(names.length, (i) => NavigationRailDestination(
                icon: Icon(icons[i]), selectedIcon: Icon(icons[i], color: accent), label: Text(names[i])))),
            Expanded(child: content),
          ]),
        );
      }),
    );
  }

  Widget heading(String title, String sub) => Padding(padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5), Text(sub, style: const TextStyle(color: Colors.white60))]));

  Widget card(String title, List<Widget> children, IconData icon) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: accent), const SizedBox(width: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: .8))]),
      const SizedBox(height: 12), ...children]));

  Widget _content() {
    switch (page) {
      case 0: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Панель владельца', 'Управляй своей радиостанцией из одного приложения.'),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _stat('СЛУШАТЕЛИ ОНЛАЙН','—',Icons.people), _stat('КАНАЛЫ','1',Icons.radio),
          _stat('ТРЕКИ В ОЧЕРЕДИ',tracks.length.toString(),Icons.music_note)]),
        const SizedBox(height: 16),
        card('ГЛАВНЫЙ ЭФИР', [
          TextField(controller: station, decoration: const InputDecoration(labelText: 'Название радиостанции')),
          TextField(controller: channel, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Номер канала (1–9000)')),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: () => setState(() => onAir = !onAir),
            icon: Icon(onAir ? Icons.stop : Icons.play_arrow), label: Text(onAir ? 'Остановить эфир' : 'Запустить эфир')),
          const SizedBox(height: 8),
          const Text('Демо: кнопка меняет статус интерфейса. Реальный эфир требует подключения сервера.', style: TextStyle(color: Colors.white54, fontSize: 12)),
        ], Icons.radio),
      ]);
      case 1: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Мои станции','Управление личными радиоканалами.'),
        card('СТАНЦИЯ', [
          ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.radio, color: accent, size: 34),
            title: Text(station.text), subtitle: Text('Канал №' + channel.text + ' • Владелец: ты')),
          const Text('Пока отображается одна тестовая станция. Создание и удаление каналов подключим к серверу.', style: TextStyle(color: Colors.white60)),
        ], Icons.radio)]);
      case 2: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Музыкальная очередь','Добавляй треки и управляй порядком.'),
        card('ДОБАВИТЬ ТРЕК', [
          Row(children: [Expanded(child: TextField(controller: trackInput, decoration: const InputDecoration(hintText: 'Название трека'))),
            const SizedBox(width: 8), FilledButton(onPressed: () { final t=trackInput.text.trim(); if(t.isNotEmpty) setState(() {tracks.add(t);trackInput.clear();}); }, child: const Text('Добавить'))])
        ], Icons.library_music),
        const SizedBox(height: 12),
        card('ОЧЕРЕДЬ (' + tracks.length.toString() + ')', [
          if (tracks.isEmpty) const Text('Очередь пока пустая.')
          else ...tracks.asMap().entries.map((e) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text((e.key + 1).toString())),
            title: Text(e.value),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => setState(() => tracks.removeAt(e.key)),
            ),
          )),
          const Text('Пока это локальный список. Загрузка аудио и воспроизведение ещё не подключены.',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
        ], Icons.queue_music),
      ]);
      case 3: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Три ИИ Burmolda','Настройки ролей и управления.'),
        _ai('ИИ №1 — ВЕДУЩИЙ','Говорит со слушателями, читает чат, объявляет треки и обсуждает темы.',ai1,(v)=>setState(()=>ai1=v),Icons.record_voice_over),
        const SizedBox(height: 12),
        _ai('ИИ №2 — ЭКРАН И ГРАФИКА','Показывает погоду, время, новости и оформление передачи. Не говорит.',ai2,(v)=>setState(()=>ai2=v),Icons.tv),
        const SizedBox(height: 12),
        _ai('ИИ №3 — ПРОДЮСЕР','Помогает с расписанием, эфиром и модерацией. Не говорит.',ai3,(v)=>setState(()=>ai3=v),Icons.admin_panel_settings),
        const SizedBox(height: 12),
        card('ГРОМКОСТЬ ВЕДУЩЕГО',[Slider(value:volume,min:0,max:100,divisions:100,label:volume.round().toString() + '%',onChanged:(v)=>setState(()=>volume=v)),Text(volume.round().toString() + '%')],Icons.volume_up),
        const Text('Переключатели пока работают локально. Сами ИИ и озвучка ещё не подключены.',style:TextStyle(color:Colors.white54,fontSize:12))
      ]);
      case 4: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Чат слушателей','Сообщения и инструменты модерации.'),
        card('УПРАВЛЕНИЕ ЧАТОМ',[
          SwitchListTile(contentPadding:EdgeInsets.zero,value:chatOpen,onChanged:(v)=>setState(()=>chatOpen=v),title:const Text('Чат открыт'),activeColor:accent),
          ...messages.asMap().entries.map((e)=>ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.account_circle_outlined),
            title:Text(e.value),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>setState(()=>messages.removeAt(e.key))))),
          if(messages.isEmpty) const Text('Сообщений нет.')
        ],Icons.forum),
        const Text('Здесь пока тестовые сообщения. Для реального чата требуется авторизация владельца.',style:TextStyle(color:Colors.white54,fontSize:12))
      ]);
      case 5: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Ключи и доступ','Выдавай приглашения другим студиям.'),
        card('СОЗДАТЬ КЛЮЧ',[
          TextField(controller:keyInput,decoration:const InputDecoration(hintText:'Например: STUDIO-FRIEND-01')),
          const SizedBox(height:8),
          FilledButton.icon(onPressed:(){final k=keyInput.text.trim();if(k.isNotEmpty&&!keys.contains(k))setState(()=>keys.add(k));keyInput.clear();},icon:const Icon(Icons.add),label:const Text('Добавить ключ'))
        ],Icons.key),
        const SizedBox(height:12),
        card('СПИСОК КЛЮЧЕЙ',keys.map((k)=>ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.vpn_key),title:Text(k),
          subtitle:Text(k.startsWith('OWNER')?'Главный локальный ключ':'Локальное приглашение'),
          trailing:k.startsWith('OWNER')?const Chip(label:Text('Владелец')):IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>setState(()=>keys.remove(k))))).toList(),Icons.admin_panel_settings),
        const Text('Ключи пока только в памяти приложения. Настоящие права доступа должны проверяться сервером.',style:TextStyle(color:Colors.white54,fontSize:12))
      ]);
      case 6: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Сервер и вещание','Радио должно работать, даже когда Studio закрыта.'),
        card('СОСТОЯНИЕ СЕРВЕРА',[
          const ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.cloud_off,color:Colors.orangeAccent,size:32),
            title:Text('Сервер не подключён'),subtitle:Text('Демонстрационный режим')),
          const Divider(color:Colors.white12),
          const Text('После подключения здесь будут статус вещания, нагрузка, слушатели и журнал ошибок.')
        ],Icons.dns)
      ]);
      default: return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        heading('Настройки Studio','Оформление и параметры владельца.'),
        card('ЦВЕТОВАЯ ТЕМА',[
          for(int i=0;i<palettes.length;i++) RadioListTile<int>(value:i,groupValue:themeIndex,
            onChanged:(v)=>setState(()=>themeIndex=v!),title:Text(palettes[i][0] as String),
            secondary:CircleAvatar(backgroundColor:palettes[i][3] as Color))
        ],Icons.palette),
        const SizedBox(height:12),
        card('ИНФОРМАЦИЯ',[const Text('Burmolda FM Studio • личная сборка владельца • версия 0.2')],Icons.info_outline)
      ]);
    }
  }

  Widget _stat(String title,String value,IconData icon)=>SizedBox(width:210,
    child:card(title,[Text(value,style:const TextStyle(fontSize:26,fontWeight:FontWeight.w800)),
      const Text('Данные появятся после подключения сервера.',style:TextStyle(color:Colors.white54,fontSize:11))],icon));

  Widget _ai(String title,String desc,bool enabled,ValueChanged<bool> change,IconData icon)=>card(title,[
    SwitchListTile(contentPadding:EdgeInsets.zero,value:enabled,onChanged:change,title:const Text('Включить модуль'),activeColor:accent),
    Text(desc,style:const TextStyle(color:Colors.white60))
  ],icon);
}

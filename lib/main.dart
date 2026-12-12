import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const AlfabetulRoboApp());

const ink = Color(0xFF17324D);
const teal = Color(0xFF16B8B0);
const orange = Color(0xFFFFA83D);

class AlfabetulRoboApp extends StatelessWidget {
  const AlfabetulRoboApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Alfabetul prietenos',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(seedColor: teal),
      scaffoldBackgroundColor: const Color(0xFFF4FAFF)),
    home: const HomePage(),
  );
}

class Lesson {
  final String letter, word, phrase;
  final IconData icon;
  final Color color;
  const Lesson(this.letter, this.word, this.phrase, this.icon, this.color);
}

const lessons = <Lesson>[
  Lesson('A','Avion','A de la avion',Icons.flight_takeoff_rounded,Color(0xFFFFC85A)),
  Lesson('Ă','Măr','Ă se aude în cuvântul măr',Icons.apple_rounded,Color(0xFFFF9E9E)),
  Lesson('Â','Mână','Â se aude în cuvântul mână',Icons.back_hand_rounded,Color(0xFFB7A2FF)),
  Lesson('B','Balon','B de la balon',Icons.circle_rounded,Color(0xFFFFA7C5)),
  Lesson('C','Casă','C de la casă',Icons.home_rounded,Color(0xFF80D9C7)),
  Lesson('D','Delfin','D de la delfin',Icons.waves_rounded,Color(0xFF83C9F4)),
  Lesson('E','Elefant','E de la elefant',Icons.pets_rounded,Color(0xFFB8B8F4)),
  Lesson('F','Floare','F de la floare',Icons.local_florist_rounded,Color(0xFFFFB77A)),
  Lesson('G','Girafă','G de la girafă',Icons.pets_rounded,Color(0xFFFFD66E)),
  Lesson('H','Haină','H de la haină',Icons.checkroom_rounded,Color(0xFF9CCBFF)),
  Lesson('I','Iepure','I de la iepure',Icons.cruelty_free_rounded,Color(0xFFFFB3D1)),
  Lesson('Î','Înger','Î de la înger',Icons.auto_awesome_rounded,Color(0xFFC9B7FF)),
  Lesson('J','Jucărie','J de la jucărie',Icons.toys_rounded,Color(0xFFFFC078)),
  Lesson('K','Kiwi','K de la kiwi',Icons.egg_alt_rounded,Color(0xFFB8D88B)),
  Lesson('L','Leu','L de la leu',Icons.pets_rounded,Color(0xFFFFC45B)),
  Lesson('M','Măr','M de la măr',Icons.apple_rounded,Color(0xFFFF9999)),
  Lesson('N','Nor','N de la nor',Icons.cloud_rounded,Color(0xFF9DD7F5)),
  Lesson('O','Ochi','O de la ochi',Icons.visibility_rounded,Color(0xFFB8B7F5)),
  Lesson('P','Pisică','P de la pisică',Icons.pets_rounded,Color(0xFFFFB5C9)),
  Lesson('Q','Quiz','Q de la quiz',Icons.quiz_rounded,Color(0xFFB5A5F5)),
  Lesson('R','Rachetă','R de la rachetă',Icons.rocket_launch_rounded,Color(0xFFFFA86B)),
  Lesson('S','Soare','S de la soare',Icons.wb_sunny_rounded,Color(0xFFFFD36B)),
  Lesson('Ș','Șarpe','Ș de la șarpe',Icons.pets_rounded,Color(0xFF91D6A9)),
  Lesson('T','Tren','T de la tren',Icons.train_rounded,Color(0xFF8DC9F4)),
  Lesson('Ț','Țestoasă','Ț de la țestoasă',Icons.pets_rounded,Color(0xFF9FD9B4)),
  Lesson('U','Urs','U de la urs',Icons.pets_rounded,Color(0xFFC5B1A2)),
  Lesson('V','Vulpe','V de la vulpe',Icons.pets_rounded,Color(0xFFFFB16F)),
  Lesson('W','Weekend','W de la weekend',Icons.weekend_rounded,Color(0xFF9BC8FF)),
  Lesson('X','Xilofon','X de la xilofon',Icons.music_note_rounded,Color(0xFFB7A6F5)),
  Lesson('Y','Yo-yo','Y de la yo-yo',Icons.sports_baseball_rounded,Color(0xFFFFA9C6)),
  Lesson('Z','Zebră','Z de la zebră',Icons.pets_rounded,Color(0xFF9CAFC2)),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final tts = FlutterTts();
  final confetti = ConfettiController(duration: const Duration(seconds: 2));
  late final AnimationController bob;
  Lesson? selected;
  List<int> remaining = [];
  List<String?> slots = [];
  bool completed = false;
  bool voiceReady = false;
  String voiceStatus = 'Verific vocea românească…';

  @override
  void initState() {
    super.initState();
    bob = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700))..repeat(reverse: true);
    prepareVoice();
  }

  Future<void> prepareVoice() async {
    try {
      await tts.setLanguage('ro-RO');
      await tts.setSpeechRate(0.36);
      await tts.setPitch(1.05);
      await tts.setVolume(1.0);
      final available = await tts.isLanguageAvailable('ro-RO');
      final dynamic result = await tts.getVoices;
      if (result is List) {
        final voices = result.whereType<Map>().where((v) =>
          (v['locale']?.toString().toLowerCase() ?? '').startsWith('ro')).toList();
        if (voices.isNotEmpty) {
          final v = voices.first;
          await tts.setVoice({'name': v['name'].toString(), 'locale': v['locale'].toString()});
          voiceReady = true;
          voiceStatus = 'Voce românească găsită';
        } else {
          voiceReady = available == true;
          voiceStatus = voiceReady ? 'Voce românească activă' : 'Nu este instalată o voce românească pe telefon';
        }
      } else {
        voiceReady = available == true;
        voiceStatus = voiceReady ? 'Voce românească activă' : 'Vocea românească nu este disponibilă';
      }
    } catch (_) {
      voiceStatus = 'Verifică vocea românească în setările telefonului';
    }
    if (mounted) setState(() {});
  }

  Future<void> speak(String words) async {
    try {
      await tts.stop();
      await tts.speak(words);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vocea nu este disponibilă pe acest telefon.')));
    }
  }

  void choose(Lesson lesson) {
    final chars = lesson.word.toUpperCase().split('');
    setState(() {
      selected = lesson;
      remaining = List<int>.generate(chars.length, (i) => i)..shuffle();
      slots = List<String?>.filled(chars.length, null);
      completed = false;
    });
    speak(lesson.phrase + '! ' + lesson.word + '!');
  }

  void place(int piece, int target) {
    final lesson = selected;
    if (lesson == null || completed || slots[target] != null || !remaining.contains(piece)) return;
    final chars = lesson.word.toUpperCase().split('');
    setState(() {
      slots[target] = chars[piece];
      remaining.remove(piece);
      completed = slots.join() == chars.join();
    });
    if (completed) {
      confetti.play();
      speak('Bravo! Ai reușit! ' + lesson.word + '!');
    }
  }

  @override
  void dispose() {
    tts.stop();
    confetti.dispose();
    bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width < 370 ? 4 : 5;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFE1F7F1), Color(0xFFF3FAFF), Color(0xFFFFF7ED)])),
        child: SafeArea(child: Stack(children: [
          ListView(padding: const EdgeInsets.fromLTRB(17, 10, 17, 100), children: [
            Row(children: [
              const Spacer(),
              const Text('Alfabetul prietenos', style: TextStyle(color: ink, fontSize: 23, fontWeight: FontWeight.w900)),
              const Spacer(),
              IconButton(onPressed: () => speak('Salut! Eu sunt Robo! Hai să învățăm literele!'),
                icon: const Icon(Icons.volume_up_rounded, color: ink)),
            ]),
            const SizedBox(height: 10),
            welcomeCard(),
            const SizedBox(height: 22),
            Row(children: [
              const Expanded(child: Text('Alege o literă', style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w900))),
              Text((selected == null ? 0 : lessons.indexOf(selected!) + 1).toString() + '/31',
                style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: lessons.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns, crossAxisSpacing: 9, mainAxisSpacing: 9, childAspectRatio: 1.08),
              itemBuilder: (context, index) {
                final l = lessons[index];
                return TweenAnimationBuilder<double>(
                  key: ValueKey(l.letter + (selected?.letter == l.letter ? 'on' : 'off')),
                  tween: Tween(begin: 0.88, end: 1),
                  duration: Duration(milliseconds: 220 + (index % 5) * 35),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: Material(
                    color: selected?.letter == l.letter ? l.color : Colors.white,
                    borderRadius: BorderRadius.circular(19), elevation: selected?.letter == l.letter ? 5 : 1,
                    child: InkWell(borderRadius: BorderRadius.circular(19), onTap: () => choose(l),
                      child: Center(child: Text(l.letter, style: const TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w900)))),
                  ),
                );
              },
            ),
            if (selected != null) ...[
              const SizedBox(height: 22),
              lessonCard(selected!),
            ],
            const SizedBox(height: 15),
            Container(padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Icon(voiceReady ? Icons.volume_up_rounded : Icons.info_outline_rounded, color: voiceReady ? teal : orange),
                const SizedBox(width: 8),
                Expanded(child: Text(voiceStatus, style: const TextStyle(color: Color(0xFF587084), fontSize: 12, fontWeight: FontWeight.w600))),
                if (!voiceReady) TextButton(onPressed: () => speak('Salut! Eu sunt Robo!'), child: const Text('Test')),
              ]),
            ),
          ]),
          Align(alignment: Alignment.topCenter, child: IgnorePointer(child: ConfettiWidget(
            confettiController: confetti, blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 36, gravity: 0.18, maxBlastForce: 28, minBlastForce: 10))),
        ])),
      ),
    );
  }

  Widget welcomeCard() => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: const LinearGradient(colors: [Color(0xFFBDF1E8), Color(0xFFDCEBFF)]),
      boxShadow: [BoxShadow(color: teal.withValues(alpha: 0.15), blurRadius: 18, offset: const Offset(0, 8))]),
    child: Row(children: [
      AnimatedBuilder(animation: bob, builder: (context, child) =>
        Transform.translate(offset: Offset(0, -3 * math.sin(bob.value * math.pi)), child: child),
        child: const RoboAvatar(size: 112)),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Salut! Eu sunt Robo!', style: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w900)),
        SizedBox(height: 6),
        Text('Apasă pe o literă. Eu te ajut să o descoperi!', style: TextStyle(color: Color(0xFF31516A), fontSize: 15, height: 1.25, fontWeight: FontWeight.w600)),
      ])),
    ]),
  );

  Widget lessonCard(Lesson l) {
    final chars = l.word.toUpperCase().split('');
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: a, child: child)),
      child: Container(key: ValueKey(l.letter), padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(29),
          boxShadow: [BoxShadow(color: l.color.withValues(alpha: 0.28), blurRadius: 22, offset: const Offset(0, 9))]),
        child: Column(children: [
          Container(width: 116, height: 116, decoration: BoxDecoration(
            color: l.color.withValues(alpha: 0.3), shape: BoxShape.circle),
            child: Icon(l.icon, size: 72, color: ink)),
          const SizedBox(height: 10),
          Text(l.word, style: const TextStyle(color: ink, fontSize: 32, fontWeight: FontWeight.w900)),
          Text(l.phrase, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF61788A), fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13), shape: const StadiumBorder()),
            onPressed: () => speak(l.phrase + '. ' + l.word + '.'),
            icon: const Icon(Icons.volume_up_rounded), label: const Text('Ascultă cuvântul')),
          const SizedBox(height: 17),
          const Text('Pune literele la locul lor!', style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.center, spacing: 7, runSpacing: 8,
            children: List.generate(slots.length, (i) => DragTarget<int>(
              onWillAcceptWithDetails: (d) => slots[i] == null && !completed && remaining.contains(d.data),
              onAcceptWithDetails: (d) => place(d.data, i),
              builder: (context, candidates, rejects) => AnimatedContainer(
                duration: const Duration(milliseconds: 180), width: 47, height: 55,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: candidates.isNotEmpty ? const Color(0xFFB9F0D8) : slots[i] != null ? const Color(0xFFDDF7EF) : const Color(0xFFF0F5FC),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: candidates.isNotEmpty ? teal : const Color(0xFFD6E2EF), width: 2)),
                child: Text(slots[i] ?? '·', style: const TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w900)),
              ),
            ))),
          const SizedBox(height: 15),
          Wrap(alignment: WrapAlignment.center, spacing: 9, runSpacing: 9,
            children: remaining.map((index) => Draggable<int>(
              data: index,
              feedback: Material(color: Colors.transparent, child: letterPiece(chars[index], l.color, true)),
              childWhenDragging: Opacity(opacity: 0.2, child: letterPiece(chars[index], l.color)),
              child: letterPiece(chars[index], l.color),
            )).toList()),
          if (completed) ...[
            const SizedBox(height: 15),
            const Text('BRAVO! AI REUȘIT!', style: TextStyle(color: Color(0xFF159A76), fontSize: 21, fontWeight: FontWeight.w900)),
            const Text('Robo este mândru de tine!'),
          ],
          TextButton.icon(onPressed: () => choose(l), icon: const Icon(Icons.refresh_rounded), label: const Text('Mai încercăm o dată')),
        ]),
      ),
    );
  }

  Widget letterPiece(String letter, Color color, [bool lifted = false]) => Container(
    width: 49, height: 53, alignment: Alignment.center,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15),
      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))]),
    child: Text(letter, style: const TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w900)),
  );
}

class RoboAvatar extends StatelessWidget {
  final double size;
  const RoboAvatar({super.key, this.size = 112});
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: Stack(alignment: Alignment.center, children: [
    Container(width: size * .9, height: size * .9, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
    Positioned(top: size * .05, child: Container(width: size * .08, height: size * .18,
      decoration: BoxDecoration(color: const Color(0xFF71899A), borderRadius: BorderRadius.circular(8)),
      child: Align(alignment: Alignment.topCenter, child: Container(width: size * .07, height: size * .07,
        decoration: const BoxDecoration(color: orange, shape: BoxShape.circle))))),
    Positioned(top: size * .2, child: Container(width: size * .75, height: size * .58,
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.white, Color(0xFFDCEAF0)]),
        borderRadius: BorderRadius.circular(size * .2), border: Border.all(color: const Color(0xFFB7D4DF), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x332D6474), blurRadius: 8, offset: Offset(0, 4))]),
      child: Stack(children: [
        Positioned(left: size * .08, top: size * .13, child: eye(size * .14)),
        Positioned(right: size * .08, top: size * .13, child: eye(size * .14)),
        Positioned(left: size * .24, right: size * .24, bottom: size * .1,
          child: Container(height: size * .07, decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(20)),
            child: Center(child: Container(width: size * .22, height: 3, color: Colors.white)))),
      ]))),
    Positioned(left: size * .035, top: size * .39, child: ear(size)),
    Positioned(right: size * .035, top: size * .39, child: ear(size)),
    Positioned(bottom: size * .025, child: Container(width: size * .43, height: size * .2,
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF27C6C1), Color(0xFF138D9D)]),
        borderRadius: BorderRadius.circular(size * .12)),
      child: Icon(Icons.favorite_rounded, color: const Color(0xFFFFC45B), size: size * .13))),
  ]));
  Widget eye(double s) => Container(width: s, height: s * 1.15,
    decoration: BoxDecoration(color: const Color(0xFF168BD2), shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Color(0x5520AFFF), blurRadius: 7)]),
    child: Align(alignment: const Alignment(-.3, -.35), child: Container(width: s * .27, height: s * .27,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))));
  Widget ear(double s) => Container(width: s * .12, height: s * .24,
    decoration: BoxDecoration(color: orange, borderRadius: BorderRadius.circular(8)),
    child: Center(child: Container(width: s * .045, height: s * .14,
      decoration: BoxDecoration(color: const Color(0xFF22C8CF), borderRadius: BorderRadius.circular(6)))));
}

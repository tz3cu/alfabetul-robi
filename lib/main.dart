import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const AlfabetulRoboApp());

class AlfabetulRoboApp extends StatelessWidget {
  const AlfabetulRoboApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Alfabetul prietenos',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16A6A1)),
          scaffoldBackgroundColor: const Color(0xFFF2FBFF),
          fontFamily: 'Roboto',
        ),
        home: const HomePage(),
      );
}

class LetterLesson {
  final String letter;
  final String word;
  final String emoji;
  const LetterLesson(this.letter, this.word, this.emoji);
}

const lessons = <LetterLesson>[
  LetterLesson('A', 'Avion', '✈️'), LetterLesson('Ă', 'Ăsta', '👆'),
  LetterLesson('Â', 'Ână', '🧶'), LetterLesson('B', 'Balon', '🎈'),
  LetterLesson('C', 'Casă', '🏠'), LetterLesson('D', 'Delfin', '🐬'),
  LetterLesson('E', 'Elefant', '🐘'), LetterLesson('F', 'Floare', '🌸'),
  LetterLesson('G', 'Girafă', '🦒'), LetterLesson('H', 'Haină', '🧥'),
  LetterLesson('I', 'Iepure', '🐰'), LetterLesson('Î', 'Înger', '👼'),
  LetterLesson('J', 'Jucărie', '🧸'), LetterLesson('K', 'Kiwi', '🥝'),
  LetterLesson('L', 'Leu', '🦁'), LetterLesson('M', 'Măr', '🍎'),
  LetterLesson('N', 'Nor', '☁️'), LetterLesson('O', 'Ochi', '👁️'),
  LetterLesson('P', 'Pisică', '🐱'), LetterLesson('Q', 'Qilin', '🐉'),
  LetterLesson('R', 'Rachetă', '🚀'), LetterLesson('S', 'Soare', '☀️'),
  LetterLesson('Ș', 'Șarpe', '🐍'), LetterLesson('T', 'Tren', '🚂'),
  LetterLesson('Ț', 'Țestoasă', '🐢'), LetterLesson('U', 'Urs', '🐻'),
  LetterLesson('V', 'Vulpe', '🦊'), LetterLesson('W', 'Waffle', '🧇'),
  LetterLesson('X', 'Xilofon', '🎼'), LetterLesson('Y', 'Yo-yo', '🪀'),
  LetterLesson('Z', 'Zebră', '🦓'),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FlutterTts tts = FlutterTts();
  final ConfettiController confetti = ConfettiController(duration: const Duration(seconds: 2));
  LetterLesson? selected;
  late List<String> pieces;
  late List<String?> slots;
  bool completed = false;

  @override
  void initState() {
    super.initState();
    pieces = [];
    slots = [];
    tts.setLanguage('ro-RO');
    tts.setSpeechRate(0.42);
    tts.setPitch(1.15);
  }

  Future<void> speak(String text) async {
    await tts.stop();
    await tts.speak(text);
  }

  void choose(LetterLesson lesson) {
    setState(() {
      selected = lesson;
      pieces = lesson.word.toUpperCase().split('')..shuffle();
      slots = List<String?>.filled(lesson.word.length, null);
      completed = false;
    });
    speak('Litera ${lesson.letter}! ${lesson.letter} de la ${lesson.word}!');
  }

  void place(String value, int index) {
    if (slots[index] != null || completed) return;
    setState(() {
      slots[index] = value;
      pieces.remove(value);
      completed = slots.join() == selected!.word.toUpperCase();
    });
    if (completed) {
      confetti.play();
      speak('Bravo! Ai reușit! ${selected!.word}!');
    }
  }

  @override
  void dispose() {
    tts.stop();
    confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = selected;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alfabetul prietenos', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
        backgroundColor: const Color(0xFFE0F7F5),
      ),
      body: Stack(children: [
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFDAF7F3), Color(0xFFE6F1FF)]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(children: [
                  Container(
                    width: 76, height: 76,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                    child: const Center(child: Text('🤖', style: TextStyle(fontSize: 48))),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Salut! Eu sunt Robo!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    SizedBox(height: 4),
                    Text('Hai să învățăm literele și să ne distrăm împreună!', style: TextStyle(fontSize: 15)),
                  ])),
                ]),
              ),
              const SizedBox(height: 20),
              const Text('Alege o literă', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: lessons.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final item = lessons[index];
                  final active = selected?.letter == item.letter;
                  return Material(
                    color: active ? const Color(0xFFFFC857) : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => choose(item),
                      child: Center(child: Text(item.letter,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
                    ),
                  );
                },
              ),
              if (lesson != null) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  child: Column(children: [
                    Text(lesson.emoji, style: const TextStyle(fontSize: 76)),
                    Text(lesson.word, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text('Ascultă și reconstruiește cuvântul!', style: TextStyle(color: Colors.grey.shade700)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => speak('${lesson.letter}. ${lesson.word}.'),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Ascultă din nou'),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(slots.length, (i) => DragTarget<String>(
                        onWillAcceptWithDetails: (d) => slots[i] == null && !completed,
                        onAcceptWithDetails: (d) => place(d.data, i),
                        builder: (context, candidates, rejects) => Container(
                          width: 46, height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: candidates.isNotEmpty ? const Color(0xFFB8F2E6) : const Color(0xFFEAF2FF),
                            border: Border.all(color: const Color(0xFF83B8D5), width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(slots[i] ?? '?', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                        ),
                      )),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: pieces.map((letter) => Draggable<String>(
                        data: letter,
                        feedback: Material(color: Colors.transparent, child: _letterChip(letter)),
                        childWhenDragging: Opacity(opacity: 0.25, child: _letterChip(letter)),
                        child: _letterChip(letter),
                      )).toList(),
                    ),
                    if (completed)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text('🎉 Felicitări! Ai format cuvântul!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF16856F))),
                      ),
                    TextButton(onPressed: () => choose(lesson), child: const Text('Încearcă din nou')),
                  ]),
                ),
              ],
            ],
          ),
        ),
        Align(alignment: Alignment.topCenter, child: ConfettiWidget(
          confettiController: confetti, blastDirectionality: BlastDirectionality.explosive,
          numberOfParticles: 24, gravity: 0.2, shouldLoop: false,
        )),
      ]),
    );
  }

  Widget _letterChip(String letter) => Container(
    width: 48, height: 52, alignment: Alignment.center,
    decoration: BoxDecoration(color: const Color(0xFFFFE4A8), borderRadius: BorderRadius.circular(13)),
    child: Text(letter, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
  );
}

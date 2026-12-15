import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const AlfabetulPrietenosApp());

class AlfabetulPrietenosApp extends StatelessWidget {
  const AlfabetulPrietenosApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Alfabetul prietenos',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF18B8B0)),
        home: const AvionLesson(),
      );
}

class AvionLesson extends StatefulWidget {
  const AvionLesson({super.key});
  @override
  State<AvionLesson> createState() => _AvionLessonState();
}

class _AvionLessonState extends State<AvionLesson> with TickerProviderStateMixin {
  static const ink = Color(0xFF183650);
  static const teal = Color(0xFF18B8B0);
  static const letters = ['A', 'V', 'I', 'O', 'N'];

  final tts = FlutterTts();
  final effects = AudioPlayer();
  double voicePitch = 1.08;
  final confetti = ConfettiController(duration: const Duration(seconds: 3));
  final placed = List<String?>.filled(5, null);
  late final AnimationController floatAnimation;
  late final AnimationController planeAnimation;
  bool started = false;
  bool complete = false;
  int mistakes = 0;

  @override
  void initState() {
    super.initState();
    floatAnimation = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
    planeAnimation = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
    _prepareVoice();
  }

  Future<void> _prepareVoice() async {
    try {
      await tts.setLanguage('ro-RO');
      // Prefer a natural Romanian female voice when the Android TTS engine
      // exposes one. Pitch alone does not turn a voice into a female voice.
      final rawVoices = await tts.getVoices;
      if (rawVoices is List) {
        final voices = rawVoices
            .whereType<Map>()
            .map((voice) => Map<String, String>.from(
                  voice.map((key, value) => MapEntry('$key', '$value')),
                ))
            .where((voice) {
              final language = (voice['locale'] ?? voice['language'] ?? '')
                  .toLowerCase().replaceAll('_', '-');
              return language == 'ro-ro' || language == 'ro';
            })
            .toList();
        if (voices.isNotEmpty) {
          voices.sort((a, b) {
            final aText = '${a['name']} ${a['gender']} ${a['quality']}'.toLowerCase();
            final bText = '${b['name']} ${b['gender']} ${b['quality']}'.toLowerCase();
            int score(String value) =>
                (value.contains('female') ? 4 : 0) +
                (value.contains('natural') ? 3 : 0) +
                (value.contains('enhanced') || value.contains('high') ? 2 : 0);
            return score(bText).compareTo(score(aText));
          });
          await tts.setVoice(voices.first);
        }
      }
      await tts.setSpeechRate(0.38);
      await tts.setPitch(1.02);
      await tts.awaitSpeakCompletion(true);
    } catch (_) {}
  }

  Future<void> say(String words) async {
    try {
      await tts.stop();
      await tts.speak(words);
    } catch (_) {}
  }


  Future<void> _playSound(int kind) async {
    try {
      const rate = 22050;
      final samples = kind == 0 ? 2400 : kind == 1 ? 4200 : kind == 2 ? 5200 : 16000;
      final data = ByteData(44 + samples * 2);
      data.setUint8(0, 0x52); data.setUint8(1, 0x49); data.setUint8(2, 0x46); data.setUint8(3, 0x46);
      data.setUint32(4, 36 + samples * 2, Endian.little);
      data.setUint8(8, 0x57); data.setUint8(9, 0x41); data.setUint8(10, 0x56); data.setUint8(11, 0x45);
      data.setUint8(12, 0x66); data.setUint8(13, 0x6d); data.setUint8(14, 0x74); data.setUint8(15, 0x20);
      data.setUint32(16, 16, Endian.little); data.setUint16(20, 1, Endian.little);
      data.setUint16(22, 1, Endian.little); data.setUint32(24, rate, Endian.little);
      data.setUint32(28, rate * 2, Endian.little); data.setUint16(32, 2, Endian.little);
      data.setUint16(34, 16, Endian.little); data.setUint8(36, 0x64); data.setUint8(37, 0x61);
      data.setUint8(38, 0x74); data.setUint8(39, 0x61); data.setUint32(40, samples * 2, Endian.little);
      for (var i = 0; i < samples; i++) {
        final t = i / rate;
        final progress = i / samples;
        final frequency = switch (kind) {
          0 => 520 + 360 * progress,
          1 => 680 + 520 * math.sin(progress * math.pi),
          2 => 250 - 100 * progress + 110 * math.sin(progress * math.pi * 3),
          _ => 150 + 95 * math.sin(progress * math.pi * 7),
        };
        final attack = math.min(1.0, progress * 12);
        final decay = math.pow(1 - progress, kind == 3 ? 0.65 : 1.8).toDouble();
        final wave = math.sin(2 * math.pi * frequency * t) * attack * decay * 0.34;
        data.setInt16(44 + i * 2, (wave * 32767).round(), Endian.little);
      }
      await effects.stop();
      await effects.play(BytesSource(data.buffer.asUint8List()));
    } catch (_) {}
  }

  Future<void> _toggleVoiceStyle() async {
    voicePitch = voicePitch < 1.13 ? 1.02 : 1.08;
    try {
      await tts.setPitch(voicePitch);
      await say(voicePitch > 1.05
          ? 'Bună! Hai să ne jucăm împreună!'
          : 'Bună! Eu sunt Robo și mă bucur să te cunosc!');
    } catch (_) {}
  }

  void begin() {
    setState(() {
      started = true;
      complete = false;
      mistakes = 0;
      for (var i = 0; i < placed.length; i++) {
        placed[i] = null;
      }
    });
    planeAnimation.reset();
    _playSound(0);
    say('Să construim cuvântul avion! Potrivește fiecare literă cu umbra ei.');
  }

  void dropLetter(int piece, int target) {
    if (complete || placed[target] != null) return;
    if (piece != target) {
      setState(() => mistakes++);
      _playSound(2);
      say(mistakes.isEven ? 'Privește cu atenție! Ce literă urmează?' : 'Mai încearcă! Tu poți!');
      return;
    }
    setState(() {
      placed[target] = letters[piece];
      complete = placed.every((letter) => letter != null);
    });
    _playSound(1);
    if (complete) {
      confetti.play();
      _playSound(3);
      planeAnimation.forward();
      say('Bravo! Super! Foarte bine! Ai format cuvântul AVION! Privește avionul cum zboară!');
    } else {
      // Keep spoken praise for the end of the whole word, not each letter.
    }
  }

  @override
  void dispose() {
    tts.stop();
    effects.dispose();
    floatAnimation.dispose();
    planeAnimation.dispose();
    confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF9DE1F7), Color(0xFFDDF5FF), Color(0xFFFFF1D5)],
            ),
          ),
          child: Stack(
            children: [
              const _SkyDecorations(),
              SafeArea(
                child: Column(
                  children: [
                    _topBar(),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 450),
                        switchInCurve: Curves.easeOutBack,
                        child: started ? _gameScreen() : _welcomeScreen(),
                      ),
                    ),
                  ],
                ),
              ),
              if (complete)
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: confetti,
                    blastDirectionality: BlastDirectionality.explosive,
                    numberOfParticles: 24,
                    maxBlastForce: 22,
                    minBlastForce: 8,
                    gravity: 0.18,
                    emissionFrequency: 0.04,
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 14, 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(22)),
              child: const Row(children: [
                Icon(Icons.auto_awesome_rounded, color: Color(0xFFFF765F), size: 19),
                SizedBox(width: 7),
                Text('ALFABETUL PRIETENOS', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.4)),
              ]),
            ),
            const Spacer(),
            IconButton.filledTonal(
              tooltip: 'Ascultă vocea lui Robo',
              onPressed: () => say('Salut! Eu sunt Robo. Hai să ne jucăm cu litera A!'),
              icon: const Icon(Icons.volume_up_rounded),
            ),
            IconButton.filledTonal(
              tooltip: 'Schimbă stilul vocii',
              onPressed: _toggleVoiceStyle,
              icon: const Icon(Icons.record_voice_over_rounded),
            ),
          ],
        ),
      );

  Widget _welcomeScreen() => Padding(
        key: const ValueKey('welcome'),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: floatAnimation,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, math.sin(floatAnimation.value * math.pi * 2) * 7),
                child: child,
              ),
              child: const _Robo3D(size: 126),
            ),
            const SizedBox(height: 12),
            const Text('Bună! Eu sunt Robo!', textAlign: TextAlign.center, style: TextStyle(color: ink, fontSize: 27, fontWeight: FontWeight.w900)),
            const SizedBox(height: 7),
            Text('Astăzi ne jucăm cu litera…', style: TextStyle(color: ink.withValues(alpha: 0.78), fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(28), boxShadow: const [BoxShadow(color: Color(0x22345A70), blurRadius: 18, offset: Offset(0, 7))]),
              child: const Text('A a', style: TextStyle(fontSize: 76, height: 1.1, fontWeight: FontWeight.w900, color: Color(0xFFFF765F))),
            ),
            const SizedBox(height: 12),
            _Airplane3D(size: 76),
            const Text('A este de la AVION!', style: TextStyle(color: ink, fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 22),
            _mainButton('Hai să ne jucăm!', Icons.play_arrow_rounded, begin),
            const SizedBox(height: 10),
            Text('Apasă pe difuzor ca să-l asculți pe Robo.', style: TextStyle(color: ink.withValues(alpha: 0.65), fontSize: 12)),
          ],
        ),
      );

  Widget _gameScreen() => Padding(
        key: const ValueKey('game'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          children: [
            const Text('Hai să scriem AVION!', style: TextStyle(color: ink, fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text('Privește umbrele și potrivește fiecare literă cu forma ei.', textAlign: TextAlign.center, style: TextStyle(color: ink.withValues(alpha: 0.75), fontSize: 14)),
            const SizedBox(height: 17),
            _wordSlots(),
            const SizedBox(height: 8),
            Expanded(child: LayoutBuilder(builder: (context, box) => _playground(box.maxWidth, box.maxHeight))),
            if (complete) _successPanel(),
            if (!complete)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _RoboBuddy(size: 48, compact: true),
                  const SizedBox(width: 10),
                  Flexible(child: Text(mistakes == 0 ? 'Robo: Știu că poți! Hai!' : 'Robo: Nu-i nimic, încearcă din nou!', style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 14))),
                  IconButton(tooltip: 'Indiciu', onPressed: () => say('Prima literă este A. Caută litera A!'), icon: const Icon(Icons.lightbulb_rounded, color: Color(0xFFE9A526))),
                ],
              ),
            TextButton.icon(onPressed: begin, icon: const Icon(Icons.refresh_rounded), label: const Text('O luăm de la capăt'), style: TextButton.styleFrom(foregroundColor: ink)),
          ],
        ),
      );

  Widget _wordSlots() => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (index) {
          final filled = placed[index] != null;
          return DragTarget<int>(
            onWillAcceptWithDetails: (_) => !filled && !complete,
            onAcceptWithDetails: (details) => dropLetter(details.data, index),
            builder: (context, candidates, rejects) {
              final hovering = candidates.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 53,
                height: 63,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: filled ? const Color(0xFFB8F0D2) : hovering ? const Color(0xFFFFE49A) : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: filled ? const Color(0xFF48B987) : teal, width: hovering ? 3.5 : 2),
                  boxShadow: const [BoxShadow(color: Color(0x1C315B78), blurRadius: 8, offset: Offset(0, 4))],
                ),
                child: AnimatedScale(
                  scale: filled ? 1 : hovering ? 1.08 : 1,
                  duration: const Duration(milliseconds: 160),
                  child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!filled)
                      Text(
                        letters[index],
                        style: TextStyle(
                          fontSize: 39,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          color: ink.withValues(alpha: hovering ? 0.30 : 0.19),
                        ),
                      ),
                    if (filled)
                      Text(
                        placed[index]!,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF25845B),
                        ),
                      ),
                  ],
                ),
                ),
              );
            },
          );
        }),
      );

  Widget _playground(double width, double height) {
    final spots = [
      Offset(width * 0.10, height * 0.12),
      Offset(width * 0.64, height * 0.10),
      Offset(width * 0.36, height * 0.39),
      Offset(width * 0.08, height * 0.68),
      Offset(width * 0.66, height * 0.66),
    ];
    return AnimatedBuilder(
      animation: floatAnimation,
      builder: (context, child) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: width * 0.34, top: height * 0.02, child: Icon(Icons.cloud_rounded, size: 45, color: Colors.white.withValues(alpha: 0.65))),
          Positioned(right: width * 0.08, top: height * 0.42, child: Icon(Icons.cloud_rounded, size: 34, color: Colors.white.withValues(alpha: 0.6))),
          for (final i in const [3, 0, 4, 1, 2])
            if (placed[i] == null)
              Positioned(
                left: (spots[i].dx + math.sin(floatAnimation.value * math.pi + i) * 5).clamp(0.0, math.max(0.0, width - 78)).toDouble(),
                top: (spots[i].dy + math.cos(floatAnimation.value * math.pi + i) * 5).clamp(0.0, math.max(0.0, height - 86)).toDouble(),
                child: Draggable<int>(
                  data: i,
                  maxSimultaneousDrags: 1,
                  onDragStarted: () => _playSound(0),
                  feedback: Material(color: Colors.transparent, child: Transform.scale(scale: 1.13, child: _LetterFriend(letter: letters[i], index: i))),
                  childWhenDragging: Opacity(opacity: 0.18, child: _LetterFriend(letter: letters[i], index: i)),
                  child: Transform.rotate(angle: math.sin(floatAnimation.value * math.pi * 2 + i) * 0.035, child: _LetterFriend(letter: letters[i], index: i)),
                ),
              ),
          if (complete)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: planeAnimation,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(planeAnimation.value);
                    return Stack(children: [
                      Positioned(
                        left: -90 + (width + 180) * t,
                        top: height * 0.30 - math.sin(t * math.pi) * height * 0.20,
                        child: Transform.rotate(angle: -0.10, child: _Airplane3D(size: 82)),
                      ),
                      Positioned(left: width * 0.22, top: height * 0.12, child: Icon(Icons.star_rounded, size: 28 + 12 * t, color: const Color(0xFFFFC857))),
                    ]);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _successPanel() => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF9FE1BD), width: 2)),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.stars_rounded, color: Color(0xFFEBAE35), size: 30),
            SizedBox(width: 8),
            Flexible(child: Text('BRAVO! AVIONUL ZBOARĂ!', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF25845B), fontWeight: FontWeight.w900, fontSize: 17))),
            SizedBox(width: 8),
            Icon(Icons.celebration_rounded, color: Color(0xFFFF765F), size: 27),
          ],
        ),
      );

  Widget _mainButton(String label, IconData icon, VoidCallback action) => Material(
        color: teal,
        borderRadius: BorderRadius.circular(28),
        elevation: 5,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: action,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: Colors.white, size: 26),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
            ]),
          ),
        ),
      );
}

class _Robo3D extends StatelessWidget {
  const _Robo3D({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => RoboSpriteSheet(size: size);
}

class RoboSpriteSheet extends StatefulWidget {
  const RoboSpriteSheet({super.key, required this.size});
  final double size;

  @override
  State<RoboSpriteSheet> createState() => _RoboSpriteSheetState();
}

class _RoboSpriteSheetState extends State<RoboSpriteSheet>
    with SingleTickerProviderStateMixin {
  static const int frameCount = 12;
  ui.Image? sprite;
  late final AnimationController animation;

  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1080),
    )..repeat();
    _loadSprite();
  }

  Future<void> _loadSprite() async {
    try {
      final data = await rootBundle.load('assets/robo_wave.png');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final decoded = frame.image;
      codec.dispose();
      if (!mounted) {
        decoded.dispose();
        return;
      }
      setState(() => sprite = decoded);
    } catch (_) {
      // The bundled still render remains a safe fallback if the sprite is absent.
    }
  }

  @override
  void dispose() {
    animation.dispose();
    sprite?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.size * 1.55;
    return SizedBox(
      width: side,
      height: side,
      child: sprite == null
          ? Image.asset('assets/robo.png', fit: BoxFit.contain)
          : AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final frame = (animation.value * frameCount)
                    .floor()
                    .clamp(0, frameCount - 1);
                return CustomPaint(
                  painter: _RoboSpritePainter(sprite!, frame),
                  size: Size(side, side),
                );
              },
            ),
    );
  }
}

class _RoboSpritePainter extends CustomPainter {
  const _RoboSpritePainter(this.image, this.frame);
  final ui.Image image;
  final int frame;

  @override
  void paint(Canvas canvas, Size size) {
    const columns = 4;
    const rows = 3;
    final cellWidth = image.width / columns;
    final cellHeight = image.height / rows;
    final source = Rect.fromLTWH(
      (frame % columns) * cellWidth,
      (frame ~/ columns) * cellHeight,
      cellWidth,
      cellHeight,
    );
    final destination = Offset.zero & size;
    final paint = Paint()
      ..filterQuality = FilterQuality.high
      ..isAntiAlias = true;
    canvas.drawImageRect(image, source, destination, paint);
  }

  @override
  bool shouldRepaint(covariant _RoboSpritePainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.frame != frame;
}

class _Airplane3D extends StatelessWidget {
  const _Airplane3D({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.7,
        height: size * 1.2,
        child: Image.asset(
          'assets/airplane.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => const Icon(Icons.flight_rounded, size: 70, color: Color(0xFF2878A8)),
        ),
      );
}

class _LetterFriend extends StatelessWidget {
  const _LetterFriend({required this.letter, required this.index});
  final String letter;
  final int index;

  static const palettes = [
    [Color(0xFFFF9677), Color(0xFFE85C54)],
    [Color(0xFFFFD66E), Color(0xFFF2A83B)],
    [Color(0xFF83D8D1), Color(0xFF20AAA6)],
    [Color(0xFF9FC6FF), Color(0xFF5C91D9)],
    [Color(0xFFC7A8F5), Color(0xFF9670D2)],
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 96,
        height: 104,
        child: Image.asset(
          'assets/letter_${letter.toLowerCase()}.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: palettes[index % palettes.length]),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [BoxShadow(color: Color(0x55315B78), blurRadius: 15, offset: Offset(0, 8))],
            ),
            child: Text(letter, style: const TextStyle(fontSize: 64, color: Colors.white, fontWeight: FontWeight.w900)),
          ),
        ),
      );
}

class _RoboBuddy extends StatelessWidget {
  const _RoboBuddy({required this.size, this.compact = false});
  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.18,
        height: size * 1.12,
        child: Stack(alignment: Alignment.center, children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: size * 0.84,
              height: size * 0.84,
              decoration: BoxDecoration(color: const Color(0xFF19B9B2), borderRadius: BorderRadius.circular(size * 0.30), border: Border.all(color: Colors.white, width: compact ? 2 : 4), boxShadow: const [BoxShadow(color: Color(0x33315B78), blurRadius: 12, offset: Offset(0, 5))]),
            ),
          ),
          Positioned(
            top: size * 0.04,
            child: Container(
              width: size * 0.88,
              height: size * 0.70,
              decoration: BoxDecoration(color: const Color(0xFFF7FCFF), borderRadius: BorderRadius.circular(size * 0.34), border: Border.all(color: const Color(0xFFB9E9E8), width: compact ? 2 : 3)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [_roboEye(size * (compact ? 0.08 : 0.12)), SizedBox(width: size * 0.13), _roboEye(size * (compact ? 0.08 : 0.12))]),
                SizedBox(height: size * 0.045),
                Container(width: size * 0.23, height: size * 0.07, decoration: BoxDecoration(color: const Color(0xFFFF8B79), borderRadius: BorderRadius.circular(20))),
              ]),
            ),
          ),
          Positioned(right: 0, top: size * 0.25, child: Transform.rotate(angle: -0.55, child: Container(width: size * 0.22, height: size * 0.12, decoration: BoxDecoration(color: const Color(0xFFF7FCFF), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFB9E9E8), width: 2))))),
          Positioned(top: 0, child: Container(width: size * 0.16, height: size * 0.11, decoration: BoxDecoration(color: const Color(0xFFFFB64D), borderRadius: BorderRadius.circular(12)))),
          Positioned(bottom: size * 0.10, child: Icon(Icons.favorite_rounded, color: const Color(0xFFFFA45B), size: size * 0.17)),
        ]),
      );

  Widget _roboEye(double eyeSize) => Container(
        width: eyeSize,
        height: eyeSize * 1.25,
        decoration: BoxDecoration(color: const Color(0xFF277EBB), borderRadius: BorderRadius.circular(eyeSize), boxShadow: const [BoxShadow(color: Color(0x553A9BE0), blurRadius: 5)]),
      );
}

class _MiniAirplane extends StatelessWidget {
  const _MiniAirplane();
  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 62,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.cloud_rounded, color: Colors.white, size: 33),
          SizedBox(width: 8),
          Icon(Icons.flight_rounded, color: Color(0xFF2878A8), size: 62),
          SizedBox(width: 8),
          Icon(Icons.cloud_rounded, color: Colors.white, size: 38),
        ]),
      );
}

class _SkyDecorations extends StatelessWidget {
  const _SkyDecorations();
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Stack(children: [
          Positioned(top: 110, right: -14, child: Icon(Icons.wb_sunny_rounded, size: 92, color: const Color(0xFFFFD56D).withValues(alpha: 0.62))),
          Positioned(top: 210, left: -22, child: Icon(Icons.cloud_rounded, size: 94, color: Colors.white.withValues(alpha: 0.48))),
          Positioned(bottom: 75, right: -25, child: Icon(Icons.cloud_rounded, size: 110, color: Colors.white.withValues(alpha: 0.45))),
        ]),
      );
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/profile_choices.dart';

/// A full-screen, tap-through celebration played when the user changes
/// their vibe. Every scene runs on one 3-second controller and eases in
/// and out through [_envelope], so nothing pops or hard-cuts.
///
/// Honors the OS reduced-motion setting by skipping straight to [onDone].
class VibeCelebration extends StatefulWidget {
  const VibeCelebration({
    super.key,
    required this.tribe,
    required this.onDone,
  });

  /// The vibe label just picked (drives which scene plays).
  final String tribe;
  final VoidCallback onDone;

  @override
  State<VibeCelebration> createState() => _VibeCelebrationState();
}

class _VibeCelebrationState extends State<VibeCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduced motion: no fireworks, just get out of the way.
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
    } else {
      _controller.forward().whenComplete(widget.onDone);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return Stack(
                fit: StackFit.expand,
                children: _scene(context, _controller.value, size),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _scene(BuildContext context, double t, Size size) {
    switch (widget.tribe) {
      case 'Single and rocking':
        return [_confetti(context, t)];
      case 'Someone special on standby':
        return [_emojiRain(t, const ['💗', '💘', '💕'], count: 18)];
      case 'About to be hitched':
        return _ringScene(t, size);
      case 'Newly formed Tag Team':
        return _handsScene(t, size);
      case 'Prime Minister of the Household':
        return _fridgeScene(context, t, size);
      case 'Awaiting a Small Member':
        return _riserScene(t, size, emoji: '🍼');
      case 'Separated but a Beast':
        return _beastScene(t, size);
      case 'Family Feud':
        return _laundryChairScene(t, size);
      case "Still rolling at mid 30's":
        return _cheersScene(t, size);
      case 'Age is just a Number':
        return _ageScene(t, size);
      default:
        return [_emojiRain(t, [emojiForTribe(widget.tribe)], count: 12)];
    }
  }

  // ── Scene builders ─────────────────────────────────────────────────────

  Widget _confetti(BuildContext context, double t) => CustomPaint(
        painter: _ConfettiPainter(
          t: t,
          colors: const [
            accentColor,
            accent2Color,
            leafColor,
            berryColor,
            ochreColor,
            slateBlueColor,
          ],
        ),
      );

  Widget _emojiRain(double t, List<String> emojis, {required int count}) =>
      CustomPaint(painter: _EmojiRainPainter(t: t, emojis: emojis, count: count));

  /// 💍 rises to centre, sparkles, then dips back below the fold.
  List<Widget> _ringScene(double t, Size size) {
    final centerY = _riseHoldSink(t, size,
        holdY: size.height * 0.42, enterEnd: 0.30, exitStart: 0.72);
    final env = _envelope(t);
    return [
      _emojiAt('💍', 72, Offset(size.width / 2, centerY), opacity: env),
      // Sparkles pulse one after another around the ring while it holds.
      for (final (dx, dy, start) in const [
        (-36.0, -34.0, 0.32),
        (38.0, -24.0, 0.46),
        (0.0, -56.0, 0.58),
      ])
        () {
          final p = _phase(t, start, start + 0.18);
          final pulse = math.sin(p * math.pi);
          return _emojiAt(
            '✨',
            26,
            Offset(size.width / 2 + dx, centerY + dy),
            scale: 0.6 + 0.6 * pulse,
            opacity: pulse * env,
          );
        }(),
    ];
  }

  /// 🫱 and 🫲 slide together, clasp into 🤝, then sink off the page.
  List<Widget> _handsScene(double t, Size size) {
    final env = _envelope(t);
    final meet = Curves.easeOutCubic.transform(_phase(t, 0, 0.38));
    final handsFade = 1 - _phase(t, 0.36, 0.42);
    final clasp = Curves.easeOutBack.transform(_phase(t, 0.38, 0.52));
    final sink = Curves.easeInCubic.transform(_phase(t, 0.70, 1));
    final y = size.height * 0.45 + sink * (size.height * 0.65);
    // A gentle heartbeat while the clasp holds.
    final pulse = 1 + 0.06 * math.sin(_phase(t, 0.52, 0.70) * math.pi * 2);
    return [
      if (handsFade > 0) ...[
        _emojiAt('🫱', 56,
            Offset(_lerp(-60, size.width / 2 - 30, meet), y),
            opacity: env * handsFade),
        _emojiAt('🫲', 56,
            Offset(_lerp(size.width + 60, size.width / 2 + 30, meet), y),
            opacity: env * handsFade),
      ],
      if (clasp > 0)
        _emojiAt('🤝', 76, Offset(size.width / 2, y),
            scale: clasp * pulse, opacity: env),
    ];
  }

  /// A fridge slides up and sticky notes pop onto its door one by one.
  List<Widget> _fridgeScene(BuildContext context, double t, Size size) {
    final scheme = Theme.of(context).colorScheme;
    final env = _envelope(t);
    final rise = Curves.easeOutCubic.transform(_phase(t, 0, 0.28));
    final centerY = _lerp(size.height + 140, size.height * 0.46, rise);
    const fridgeW = 130.0, fridgeH = 200.0;

    Widget note(double dx, double dy, Color color, double rot, double start) {
      final pop = Curves.easeOutBack.transform(_phase(t, start, start + 0.12));
      if (pop <= 0) return const SizedBox.shrink();
      return Positioned(
        left: size.width / 2 + dx - 17,
        top: centerY + dy - 17,
        child: Transform.rotate(
          angle: rot,
          child: Transform.scale(
            scale: pop,
            child: Opacity(
              opacity: env,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(1, 2)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return [
      Positioned(
        left: size.width / 2 - fridgeW / 2,
        top: centerY - fridgeH / 2,
        child: Opacity(
          opacity: env,
          child: Container(
            width: fridgeW,
            height: fridgeH,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.outline, width: 2),
            ),
            child: Stack(
              children: [
                // Freezer divider.
                Positioned(
                  left: 0,
                  right: 0,
                  top: fridgeH * 0.32,
                  child: Container(height: 2, color: scheme.outline),
                ),
                // Door handles.
                Positioned(
                  right: 12,
                  top: fridgeH * 0.12,
                  child: _handle(scheme),
                ),
                Positioned(
                  right: 12,
                  top: fridgeH * 0.40,
                  child: _handle(scheme),
                ),
              ],
            ),
          ),
        ),
      ),
      note(-30, -10, const Color(0xFFFFF59D), -0.12, 0.32),
      note(24, 6, const Color(0xFFF8BBD0), 0.10, 0.44),
      note(-18, 44, const Color(0xFFC8E6C9), 0.06, 0.56),
      note(30, 58, const Color(0xFFB3E5FC), -0.08, 0.68),
    ];
  }

  Widget _handle(ColorScheme scheme) => Container(
        width: 6,
        height: 28,
        decoration: BoxDecoration(
          color: scheme.outline,
          borderRadius: BorderRadius.circular(3),
        ),
      );

  /// Generic hero: rises from the bottom, bobs in the centre for a beat,
  /// then settles away to the lower edge. Used for 🍼.
  List<Widget> _riserScene(double t, Size size, {required String emoji}) {
    final env = _envelope(t);
    final centerY = _riseHoldSink(t, size,
        holdY: size.height * 0.44, enterEnd: 0.30, exitStart: 0.70);
    final bob = math.sin(_phase(t, 0.30, 0.70) * math.pi * 3) * 7;
    return [
      _emojiAt(emoji, 72, Offset(size.width / 2, centerY + bob), opacity: env),
    ];
  }

  /// 🦁 pops in, roars (scale pulses + 💥 bursts), then prowls off below.
  List<Widget> _beastScene(double t, Size size) {
    final env = _envelope(t);
    final enter = Curves.easeOutBack.transform(_phase(t, 0, 0.22));
    final roarPhase = _phase(t, 0.25, 0.72);
    final roar = 1 + 0.13 * math.sin(roarPhase * math.pi * 4).abs();
    final sink = Curves.easeInCubic.transform(_phase(t, 0.75, 1));
    final y = size.height * 0.45 + sink * (size.height * 0.65);
    return [
      _emojiAt('🦁', 80, Offset(size.width / 2, y),
          scale: enter * roar, opacity: env),
      for (final (dx, dy, start) in const [
        (-56.0, -20.0, 0.28),
        (58.0, -26.0, 0.50),
      ])
        () {
          final p = _phase(t, start, start + 0.16);
          final pulse = math.sin(p * math.pi);
          return _emojiAt('💥', 30, Offset(size.width / 2 + dx, y + dy),
              scale: 0.5 + 0.7 * pulse, opacity: pulse * env);
        }(),
    ];
  }

  /// 🪑 rises, then the whole family's laundry lands on it one size at a
  /// time: a shirt and pants, a dress, then baby clothes and socks.
  List<Widget> _laundryChairScene(double t, Size size) {
    final env = _envelope(t);
    final chairRise = Curves.easeOutCubic.transform(_phase(t, 0, 0.18));
    final chair = Offset(
      size.width / 2,
      _lerp(size.height + 80, size.height * 0.52, chairRise),
    );
    // (emoji, fontSize, start time, final tilt) — landing height climbs as
    // the pile grows.
    const items = [
      ('👔', 40.0, 0.20, -0.12), // male shirt
      ('👖', 40.0, 0.34, 0.10), //  pants
      ('👗', 44.0, 0.48, -0.08), // western dress
      ('👕', 22.0, 0.62, 0.14), //  baby-sized tee
      ('🧦', 20.0, 0.74, -0.16), // socks
    ];
    return [
      _emojiAt('🪑', 64, chair, opacity: env),
      for (var i = 0; i < items.length; i++)
        () {
          final (emoji, fontSize, start, tilt) = items[i];
          final p = Curves.easeOutCubic.transform(_phase(t, start, start + 0.14));
          if (p <= 0) return const SizedBox.shrink();
          final fromLeft = i.isEven;
          final startPos = Offset(
            fromLeft ? -50 : size.width + 50,
            chair.dy - 170 - i * 8,
          );
          final land = Offset(
            chair.dx + (fromLeft ? -6 : 8),
            chair.dy - 32 - i * 15,
          );
          // Arc in, with a little lob at the top of the throw.
          final pos = Offset(
            _lerp(startPos.dx, land.dx, p),
            _lerp(startPos.dy, land.dy, p) - math.sin(p * math.pi) * 46,
          );
          return _emojiAt(emoji, fontSize, pos, angle: tilt * p, opacity: env);
        }(),
    ];
  }

  /// Two tall jugs slide in, clink with a little recoil, and stars burst
  /// from the point of contact.
  List<Widget> _cheersScene(double t, Size size) {
    final env = _envelope(t);
    final meet = Curves.easeOutCubic.transform(_phase(t, 0, 0.35));
    final recoil = math.sin(_phase(t, 0.35, 0.52) * math.pi);
    final sink = Curves.easeInCubic.transform(_phase(t, 0.80, 1));
    final y = size.height * 0.48 + sink * (size.height * 0.5);
    final tilt = 0.32 * meet - 0.10 * recoil;
    final gap = 30 + 8 * recoil; // the jugs bounce apart a touch after the clink
    final clinkPoint = Offset(size.width / 2, y - 52);
    return [
      _emojiAt('🍺', 64, Offset(_lerp(-60, size.width / 2 - gap, meet), y),
          angle: tilt, opacity: env),
      // Mirrored so the second jug faces its partner.
      _emojiAt('🍺', 64,
          Offset(_lerp(size.width + 60, size.width / 2 + gap, meet), y),
          angle: -tilt, flipX: true, opacity: env),
      for (final (dx, dy, star, start) in const [
        (-32.0, -6.0, '⭐', 0.38),
        (28.0, -18.0, '✨', 0.46),
        (0.0, -34.0, '⭐', 0.54),
        (44.0, 2.0, '✨', 0.62),
      ])
        () {
          final p = _phase(t, start, start + 0.20);
          final pulse = math.sin(p * math.pi);
          // Stars drift outward from the clink as they pulse.
          return _emojiAt(star, 24,
              clinkPoint + Offset(dx, dy) * (1 + 0.5 * p),
              scale: 0.5 + 0.8 * pulse, opacity: pulse * env);
        }(),
    ];
  }

  /// The walking stick rises, snaps in two — halves tumbling away — and
  /// roller skates take its place with a comic-style caption.
  List<Widget> _ageScene(double t, Size size) {
    final env = _envelope(t);
    final c = Offset(size.width / 2, size.height * 0.42);
    final rise = Curves.easeOutCubic.transform(_phase(t, 0, 0.20));
    final caneY = _lerp(size.height + 80, c.dy, rise);
    final snapped = t >= 0.28;
    final fall = Curves.easeIn.transform(_phase(t, 0.28, 0.55));
    final halvesFade = 1 - _phase(t, 0.50, 0.60);
    final burst = math.sin(_phase(t, 0.26, 0.40) * math.pi);
    final skatePop = Curves.easeOutBack.transform(_phase(t, 0.50, 0.64));
    final skateBob = math.sin(_phase(t, 0.64, 0.95) * math.pi * 2) * 5;
    final labelPop = Curves.easeOutBack.transform(_phase(t, 0.62, 0.76));
    const caneSize = 76.0;
    final halfDy = caneSize * 0.30;
    return [
      if (!snapped) _emojiAt('🦯', caneSize, Offset(c.dx, caneY), opacity: env),
      if (snapped && halvesFade > 0) ...[
        // The two broken halves tumble apart under gravity.
        _halfEmojiAt('🦯', caneSize,
            top: true,
            center: Offset(
              c.dx - 52 * fall,
              c.dy - halfDy - 8 * fall + 130 * fall * fall,
            ),
            angle: -0.9 * fall,
            opacity: env * halvesFade),
        _halfEmojiAt('🦯', caneSize,
            top: false,
            center: Offset(
              c.dx + 48 * fall,
              c.dy + halfDy + 24 * fall + 150 * fall * fall,
            ),
            angle: 0.7 * fall,
            opacity: env * halvesFade),
      ],
      if (burst > 0)
        _emojiAt('💥', 40, c, scale: 0.5 + 0.8 * burst, opacity: burst * env),
      if (skatePop > 0)
        _emojiAt('🛼', 72, Offset(c.dx, size.height * 0.50 + skateBob),
            scale: skatePop, opacity: env),
      if (labelPop > 0) _comicLabel(size, labelPop, env),
    ];
  }

  /// The comic-style caption under the skates: black-outlined yellow burst,
  /// slightly cocked, popping in with a bounce.
  Widget _comicLabel(Size size, double pop, double env) {
    return Positioned(
      left: size.width / 2,
      top: size.height * 0.50 + 74,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Opacity(
          opacity: env,
          child: Transform.rotate(
            angle: -0.06,
            child: Transform.scale(
              scale: pop,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE14D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.black, width: 2.5),
                  boxShadow: const [
                    BoxShadow(color: Colors.black38, offset: Offset(2, 3)),
                  ],
                ),
                child: const Text(
                  'TIME TO TRY THESE!',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    fontSize: 15,
                    letterSpacing: 0.4,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Shared helpers ─────────────────────────────────────────────────────

  Widget _emojiAt(String emoji, double fontSize, Offset center,
      {double scale = 1, double opacity = 1, double angle = 0, bool flipX = false}) {
    if (opacity <= 0 || scale <= 0) return const SizedBox.shrink();
    Widget glyph = Text(emoji, style: TextStyle(fontSize: fontSize));
    if (flipX) glyph = Transform.flip(flipX: true, child: glyph);
    return Positioned(
      left: center.dx,
      top: center.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(scale: scale, child: glyph),
          ),
        ),
      ),
    );
  }

  /// Top or bottom half of an emoji glyph — how a single 🦯 "snaps" into
  /// two tumbling pieces without needing broken-cane artwork.
  Widget _halfEmojiAt(String emoji, double fontSize,
      {required bool top,
      required Offset center,
      double angle = 0,
      double opacity = 1}) {
    if (opacity <= 0) return const SizedBox.shrink();
    return Positioned(
      left: center.dx,
      top: center.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: angle,
            child: ClipRect(
              child: Align(
                alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
                heightFactor: 0.5,
                child: Text(emoji, style: TextStyle(fontSize: fontSize)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Vertical path shared by hero scenes: below the fold → [holdY] → gone
  /// again below the fold.
  double _riseHoldSink(double t, Size size,
      {required double holdY, required double enterEnd, required double exitStart}) {
    final rise = Curves.easeOutCubic.transform(_phase(t, 0, enterEnd));
    final sink = Curves.easeInCubic.transform(_phase(t, exitStart, 1));
    return _lerp(size.height + 80, holdY, rise) + sink * (size.height * 0.75);
  }
}

/// 0→1 progress of [t] through the window [a, b].
double _phase(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// Smooth global fade-in/out so every scene appears and disappears softly.
double _envelope(double t) => t < 0.10
    ? Curves.easeOut.transform(t / 0.10)
    : t > 0.88
        ? Curves.easeIn.transform(((1 - t) / 0.12).clamp(0.0, 1.0))
        : 1.0;

/// Bottom-to-top confetti blast. Each particle's randomness is seeded by
/// its index, so positions are deterministic across frames.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.t, required this.colors});

  final double t;
  final List<Color> colors;
  static const _count = 64;

  @override
  void paint(Canvas canvas, Size size) {
    final env = _envelope(t);
    for (var i = 0; i < _count; i++) {
      final rng = math.Random(i * 997 + 13);
      final delay = rng.nextDouble() * 0.25;
      final local = _phase(t, delay, 1);
      if (local <= 0) continue;
      final rise = Curves.easeOutCubic.transform(local);
      final x = size.width * rng.nextDouble() +
          math.sin(local * math.pi * (2 + rng.nextDouble() * 3) + i) * 30;
      final y = size.height + 20 - rise * (size.height + 140);
      final angle = local * math.pi * (2 + rng.nextDouble() * 4) * (rng.nextBool() ? 1 : -1);
      final fadeTop = local > 0.8 ? (1 - local) / 0.2 : 1.0;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: env * fadeTop);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: 6 + rng.nextDouble() * 6,
            height: 10 + rng.nextDouble() * 6,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Emoji particles bubbling from the bottom edge to the top, with a wobble.
class _EmojiRainPainter extends CustomPainter {
  _EmojiRainPainter({required this.t, required this.emojis, required this.count});

  final double t;
  final List<String> emojis;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final env = _envelope(t);
    for (var i = 0; i < count; i++) {
      final rng = math.Random(i * 613 + 7);
      final delay = (i / count) * 0.45;
      final local = _phase(t, delay, 1);
      if (local <= 0) continue;
      final rise = Curves.easeOut.transform(local);
      final x = size.width * rng.nextDouble() +
          math.sin(local * math.pi * 2 * (1 + rng.nextDouble()) + i) * 24;
      final y = size.height + 30 - rise * (size.height + 90);
      final scale = 0.75 + rng.nextDouble() * 0.6;
      final fadeTop = local > 0.75 ? (1 - local) / 0.25 : 1.0;
      final opacity = (env * fadeTop).clamp(0.0, 1.0);
      if (opacity <= 0.01) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: emojis[i % emojis.length],
          style: TextStyle(
            fontSize: 26 * scale,
            color: Colors.white.withValues(alpha: opacity),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.saveLayer(
        Rect.fromCenter(center: Offset(x, y), width: tp.width + 12, height: tp.height + 12),
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
      tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_EmojiRainPainter old) => old.t != t;
}

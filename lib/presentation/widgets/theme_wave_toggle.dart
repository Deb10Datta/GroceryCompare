import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A "THEME :" label next to a little living seascape.
///
/// Light mode is a sun riding high over rolling tides; tapping it sets the
/// sun, rolls the sky over to night and lifts a moon above the same waves.
/// Two clocks drive it: [_tide] loops forever so the water is always
/// moving, and [_dayNight] eases once per tap so the handover is smooth.
class ThemeWaveToggle extends StatefulWidget {
  const ThemeWaveToggle({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  final bool isDark;
  final ValueChanged<bool> onToggle;

  @override
  State<ThemeWaveToggle> createState() => _ThemeWaveToggleState();
}

class _ThemeWaveToggleState extends State<ThemeWaveToggle>
    with TickerProviderStateMixin {
  late final AnimationController _tide;
  late final AnimationController _dayNight;
  late final Animation<double> _night;
  bool _focused = false;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _tide = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    _dayNight = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
      value: widget.isDark ? 1 : 0,
    );
    _night = CurvedAnimation(parent: _dayNight, curve: Curves.easeInOutCubic);
    // _tide starts in didChangeDependencies, once we know the OS's
    // reduced-motion preference.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the OS accessibility setting: with animations disabled the
    // tides hold still and day/night snaps instead of easing.
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _tide.stop();
    } else if (!_tide.isAnimating) {
      _tide.repeat();
    }
  }

  @override
  void didUpdateWidget(ThemeWaveToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The theme can also flip from outside this widget (OS brightness while
    // the stored preference is still `system`), so follow the flag rather
    // than only reacting to our own taps.
    if (widget.isDark != oldWidget.isDark) {
      if (_reducedMotion) {
        _dayNight.value = widget.isDark ? 1 : 0;
      } else {
        widget.isDark ? _dayNight.forward() : _dayNight.reverse();
      }
    }
  }

  void _handleToggle() => widget.onToggle(!widget.isDark);

  @override
  void dispose() {
    _tide.dispose();
    _dayNight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Same rule the old switch outline used: black on the cream scaffold,
    // the bright orange accent on the near-black one.
    final borderColor = widget.isDark ? scheme.primary : Colors.black;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'THEME :',
          // Match the dashboard's section headers (Instrument Serif
          // titleLarge) rather than a one-off style.
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          toggled: widget.isDark,
          label: widget.isDark ? 'Night theme' : 'Day theme',
          child: Tooltip(
            message: widget.isDark
                ? 'Night theme · tap for day'
                : 'Day theme · tap for night',
            // Restores what the old Material Switch gave for free and a bare
            // GestureDetector doesn't: tab focus, Enter/Space activation,
            // and a visible focus ring.
            child: FocusableActionDetector(
              mouseCursor: SystemMouseCursors.click,
              onShowFocusHighlight: (focused) =>
                  setState(() => _focused = focused),
              actions: {
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (_) {
                    _handleToggle();
                    return null;
                  },
                ),
              },
              child: GestureDetector(
                onTap: _handleToggle,
                child: Container(
                  width: 84,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: borderColor, width: 2.5),
                    // Keyboard-focus ring: a solid halo in the border colour.
                    boxShadow: _focused
                        ? [
                            BoxShadow(
                              color: borderColor.withValues(alpha: 0.35),
                              spreadRadius: 3.5,
                            ),
                          ]
                        : null,
                  ),
                  // The painter repaints every frame while the tides roll;
                  // the boundary keeps that off the rest of the app bar.
                  child: RepaintBoundary(
                    child: ClipRRect(
                      // Inset by the border so the painted sky doesn't bleed
                      // over the outline's inner edge.
                      borderRadius: BorderRadius.circular(16.5),
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_tide, _night]),
                        builder: (context, _) => CustomPaint(
                          painter: _SeascapePainter(
                            tide: _tide.value,
                            night: _night.value,
                          ),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class _SeascapePainter extends CustomPainter {
  _SeascapePainter({required this.tide, required this.night});

  /// Loops 0→1 forever; drives the horizontal drift of the water.
  final double tide;

  /// 0 = full day, 1 = full night. Everything else lerps off this.
  final double night;

  // Sky
  static const _dayTop = Color(0xFF7EC8F2);
  static const _dayBottom = Color(0xFFFFD9A8);
  static const _nightTop = Color(0xFF070B1F);
  static const _nightBottom = Color(0xFF1D2B52);

  // Water — back layer then front layer.
  static const _dayWaveBack = Color(0xFF2E86C1);
  static const _dayWaveFront = Color(0xFF17608F);
  static const _nightWaveBack = Color(0xFF1B3563);
  static const _nightWaveFront = Color(0xFF0D1D3D);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizon = h * 0.60;

    // ── Sky ──────────────────────────────────────────────────────────────
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(_dayTop, _nightTop, night)!,
          Color.lerp(_dayBottom, _nightBottom, night)!,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    // ── Stars (night only) ───────────────────────────────────────────────
    if (night > 0.05) {
      final twinkle = math.sin(tide * 2 * math.pi);
      for (var i = 0; i < _stars.length; i++) {
        final star = _stars[i];
        // Each star breathes on its own offset so they don't pulse in unison.
        final phase = math.sin(tide * 2 * math.pi + i * 1.7);
        final opacity = night * (0.55 + 0.45 * phase).clamp(0.0, 1.0);
        canvas.drawCircle(
          Offset(star.dx * w, star.dy * horizon),
          (0.9 + 0.35 * twinkle).clamp(0.6, 1.4),
          Paint()..color = Colors.white.withValues(alpha: opacity),
        );
      }
    }

    // ── Sun and moon ─────────────────────────────────────────────────────
    // Both ride the same rise/set arc. The sun starts at its peak and sets
    // to the right as night falls; the moon climbs in from the left to take
    // its place. Anything at or below the horizon is hidden by the water,
    // which is painted afterwards.
    final radius = h * 0.145;
    _drawSun(canvas, size, horizon, radius, 0.5 + 0.5 * night, 1 - night);
    _drawMoon(canvas, size, horizon, radius, 0.5 * night, night);

    // ── Water ────────────────────────────────────────────────────────────
    _drawWave(
      canvas,
      size,
      baseY: horizon + h * 0.06,
      amplitude: h * 0.075,
      phase: tide * 2 * math.pi,
      cycles: 1.35,
      color: Color.lerp(_dayWaveBack, _nightWaveBack, night)!
          .withValues(alpha: 0.92),
    );
    _drawWave(
      canvas,
      size,
      baseY: horizon + h * 0.17,
      amplitude: h * 0.095,
      // Drifts the other way and a touch faster, so the two layers part and
      // overlap instead of moving as one block.
      phase: -tide * 2 * math.pi * 1.45 + 1.1,
      cycles: 1.05,
      color: Color.lerp(_dayWaveFront, _nightWaveFront, night)!,
    );
  }

  /// Position along a rise-and-set arc. [t] runs 0 (just clearing the
  /// horizon on the left) → 0.5 (peak) → 1 (setting on the right).
  Offset _arcPosition(Size size, double horizon, double t) {
    final angle = math.pi * t;
    return Offset(
      size.width / 2 - (size.width * 0.36) * math.cos(angle),
      horizon - (horizon * 0.66) * math.sin(angle),
    );
  }

  void _drawSun(
    Canvas canvas,
    Size size,
    double horizon,
    double radius,
    double t,
    double strength,
  ) {
    if (strength <= 0.01) return;
    final center = _arcPosition(size, horizon, t);
    final core = Color.lerp(const Color(0xFFFF7A1A), const Color(0xFFFFD24A),
        0.55)!;
    canvas.drawCircle(
      center,
      radius * 2.1,
      Paint()
        ..color = const Color(0xFFFFC46B).withValues(alpha: 0.30 * strength),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = core.withValues(alpha: strength),
    );
  }

  void _drawMoon(
    Canvas canvas,
    Size size,
    double horizon,
    double radius,
    double t,
    double strength,
  ) {
    if (strength <= 0.01) return;
    final center = _arcPosition(size, horizon, t);
    // Soft halo. The dark limb catches a little of it, like earthshine.
    canvas.drawCircle(
      center,
      radius * 2.0,
      Paint()
        ..color = const Color(0xFFCFE0FF).withValues(alpha: 0.16 * strength),
    );
    // Crescent = the moon disc with an offset disc bitten out of it, so the
    // night sky shows through the concave edge instead of a flat full moon.
    final disc = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final bite = Path()
      ..addOval(
        Rect.fromCircle(
          center: center.translate(radius * 0.6, -radius * 0.32),
          radius: radius * 0.92,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, disc, bite),
      Paint()..color = const Color(0xFFF2F1E4).withValues(alpha: strength),
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required double baseY,
    required double amplitude,
    required double phase,
    required double cycles,
    required Color color,
  }) {
    final path = Path()..moveTo(0, size.height);
    // 2px steps keep the curve smooth at this width without a per-pixel loop.
    for (var x = 0.0; x <= size.width; x += 2) {
      final y = baseY +
          amplitude * math.sin((x / size.width) * cycles * 2 * math.pi + phase);
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SeascapePainter old) =>
      old.tide != tide || old.night != night;
}

/// Fixed star positions as fractions of (width, horizon), so they stay put
/// between frames instead of scattering on every repaint.
const List<Offset> _stars = [
  Offset(0.12, 0.30),
  Offset(0.26, 0.62),
  Offset(0.44, 0.22),
  Offset(0.61, 0.52),
  Offset(0.76, 0.28),
  Offset(0.89, 0.58),
];

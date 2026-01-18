import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Sets the Status Bar icons (Wifi/Battery) to white
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // For Android (white icons)
    statusBarBrightness: Brightness.dark,      // For iOS (white icons)
  ));

  runApp(const MaterialApp(
    home: LoadingCollection(),
    debugShowCheckedModeBanner: false,
  ));
}

class LoadingCollection extends StatelessWidget {
  const LoadingCollection({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure white status bar icons
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light, // White icons on Android
      statusBarBrightness: Brightness.dark,      // White icons on iOS
    ));

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Premium Dark Slate
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Animation 1: Dots
              Expanded(
                flex: 1,
                child: _buildSection(
                  'Pulse Dots',
                  const DotLoader(),
                ),
              ),

              // Animation 2: Line
              Expanded(
                flex: 1,
                child: _buildSection(
                  'Wave Progress',
                  const LineLoader(),
                ),
              ),

              // Animation 3: Circle
              Expanded(
                flex: 1,
                child: _buildSection(
                  'Orbit Spinner',
                  const CircleLoader(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String label, Widget child) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10, width: 0.5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          child,
          const SizedBox(height: 20),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// --- 1. DOT LOADER (Morphing Color Wave with Elastic Bounce) ---
class DotLoader extends StatefulWidget {
  const DotLoader({super.key});
  @override
  State<DotLoader> createState() => _DotLoaderState();
}

class _DotLoaderState extends State<DotLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Wave colors that cycle through each dot
  final List<Color> waveColors = [
    const Color(0xFF38BDF8), // Sky blue
    const Color(0xFF818CF8), // Indigo
    const Color(0xFFC084FC), // Purple
    const Color(0xFFFB7185), // Pink
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getColorAtProgress(double progress) {
    final colorIndex = (progress * waveColors.length).floor() % waveColors.length;
    final nextColorIndex = (colorIndex + 1) % waveColors.length;
    final t = (progress * waveColors.length) % 1.0;
    return Color.lerp(waveColors[colorIndex], waveColors[nextColorIndex], t)!;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Staggered wave with elastic bounce
            double delay = index * 0.12;
            double progress = (_controller.value - delay) % 1.0;

            // Elastic bounce effect
            double elasticT = progress * 2;
            double bounce;
            if (elasticT < 1) {
              bounce = math.sin(elasticT * math.pi) * math.pow(1 - elasticT * 0.3, 2);
            } else {
              bounce = math.sin((elasticT - 1) * math.pi * 2) * 0.3 * (2 - elasticT);
            }

            double scale = 0.6 + (bounce.abs() * 0.5);
            double yOffset = -bounce * 25;

            // Color wave cycling through dots
            double colorProgress = (_controller.value + index * 0.15) % 1.0;
            Color dotColor = _getColorAtProgress(colorProgress);
            Color glowColor = _getColorAtProgress((colorProgress + 0.1) % 1.0);

            return Transform.translate(
              offset: Offset(0, yOffset),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.9),
                        dotColor,
                        dotColor.withValues(alpha: 0.8),
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: glowColor.withValues(alpha: 0.4 + bounce.abs() * 0.4),
                        blurRadius: 16 + bounce.abs() * 12,
                        spreadRadius: 2 + bounce.abs() * 4,
                      ),
                      BoxShadow(
                        color: dotColor.withValues(alpha: 0.6),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

// --- 2. LINE LOADER (Liquid Wave with Floating Particles) ---
class LineLoader extends StatefulWidget {
  const LineLoader({super.key});
  @override
  State<LineLoader> createState() => _LineLoaderState();
}

class _LineLoaderState extends State<LineLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double trackWidth = 240;

    return SizedBox(
      width: trackWidth,
      height: 40,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size(trackWidth, 40),
            painter: _LiquidLinePainter(_controller.value),
          );
        },
      ),
    );
  }
}

class _LiquidLinePainter extends CustomPainter {
  final double progress;

  _LiquidLinePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    const trackHeight = 12.0;
    const trackRadius = 6.0;

    // Draw track background
    final trackRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width / 2, centerY), width: size.width - 20, height: trackHeight),
      const Radius.circular(trackRadius),
    );
    final trackPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(trackRect, trackPaint);

    // Liquid bar position
    final barWidth = 100.0;
    final barX = -barWidth + (progress * (size.width + barWidth));

    // Wave distortion
    final wavePath = Path();
    final waveAmplitude = 2.0 + math.sin(progress * math.pi * 2) * 1.5;

    wavePath.moveTo(barX, centerY + trackHeight / 2);
    for (double x = barX; x <= barX + barWidth; x += 2) {
      final waveOffset = math.sin((x / 15) + progress * math.pi * 4) * waveAmplitude;
      if (x == barX) {
        wavePath.moveTo(x, centerY + trackHeight / 2 + waveOffset);
      } else {
        wavePath.lineTo(x, centerY + trackHeight / 2 + waveOffset);
      }
    }
    for (double x = barX + barWidth; x >= barX; x -= 2) {
      final waveOffset = math.sin((x / 15) + progress * math.pi * 4 + math.pi) * waveAmplitude;
      wavePath.lineTo(x, centerY - trackHeight / 2 + waveOffset);
    }
    wavePath.close();

    // Clip to track bounds
    canvas.save();
    canvas.clipRRect(trackRect);

    // Draw liquid with gradient
    final liquidPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF06B6D4),
          const Color(0xFF818CF8),
          const Color(0xFFC084FC),
          const Color(0xFFF472B6),
        ],
        stops: const [0.0, 0.33, 0.66, 1.0],
      ).createShader(Rect.fromLTWH(barX, centerY - trackHeight / 2, barWidth, trackHeight));
    canvas.drawPath(wavePath, liquidPaint);

    // Glow effect
    final glowPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF818CF8).withValues(alpha: 0.0),
          const Color(0xFFC084FC).withValues(alpha: 0.6),
          const Color(0xFFF472B6).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(barX, centerY - trackHeight / 2, barWidth, trackHeight))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(wavePath, glowPaint);

    canvas.restore();

    // Floating particles
    final particlePaint = Paint()..style = PaintingStyle.fill;
    final random = math.Random(42);
    for (int i = 0; i < 8; i++) {
      final particleProgress = (progress + i * 0.125) % 1.0;
      final px = -20 + particleProgress * (size.width + 40);
      final baseY = centerY + (random.nextDouble() - 0.5) * 30;
      final py = baseY + math.sin(particleProgress * math.pi * 3 + i) * 8;
      final particleSize = 2.0 + random.nextDouble() * 2;
      final alpha = math.sin(particleProgress * math.pi) * 0.7;

      if (alpha > 0.1) {
        particlePaint.color = Color.lerp(
          const Color(0xFF818CF8),
          const Color(0xFFF472B6),
          random.nextDouble(),
        )!.withValues(alpha: alpha);
        canvas.drawCircle(Offset(px, py), particleSize, particlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidLinePainter oldDelegate) => oldDelegate.progress != progress;
}

// --- 3. CIRCLE LOADER (Orbital Rings with Pulsing Core) ---
class CircleLoader extends StatefulWidget {
  const CircleLoader({super.key});
  @override
  State<CircleLoader> createState() => _CircleLoaderState();
}

class _CircleLoaderState extends State<CircleLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(80, 80),
          painter: _OrbitalPainter(_controller.value),
        );
      },
    );
  }
}

class _OrbitalPainter extends CustomPainter {
  final double progress;

  _OrbitalPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Pulsing core
    final coreRadius = 8.0 + math.sin(progress * math.pi * 4) * 3;
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFFFF),
          const Color(0xFFFB7185),
          const Color(0xFFFB7185).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius * 2));

    canvas.drawCircle(center, coreRadius, corePaint);

    // Core glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFB7185).withValues(alpha: 0.3 + math.sin(progress * math.pi * 4) * 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, coreRadius + 4, glowPaint);

    // Orbital rings
    _drawOrbitalRing(canvas, center, 24, progress, const Color(0xFFFB7185), 3.0);
    _drawOrbitalRing(canvas, center, 32, -progress * 0.7, const Color(0xFFC084FC), 2.5);
    _drawOrbitalRing(canvas, center, 38, progress * 0.5, const Color(0xFF818CF8), 2.0);

    // Orbiting particles
    _drawOrbitingParticle(canvas, center, 24, progress * 2, const Color(0xFFFB7185), 4.0);
    _drawOrbitingParticle(canvas, center, 24, progress * 2 + math.pi, const Color(0xFFFB7185), 3.0);
    _drawOrbitingParticle(canvas, center, 32, -progress * 1.4, const Color(0xFFC084FC), 3.5);
    _drawOrbitingParticle(canvas, center, 38, progress, const Color(0xFF818CF8), 3.0);
  }

  void _drawOrbitalRing(Canvas canvas, Offset center, double radius, double rotation, Color color, double strokeWidth) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Create fading arc effect
    final startAngle = rotation * math.pi * 2 - math.pi / 2;

    paint.shader = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + math.pi * 0.8,
      colors: [
        color.withValues(alpha: 0.0),
        color.withValues(alpha: 0.8),
        color.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.5, 1.0],
      transform: GradientRotation(startAngle),
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  void _drawOrbitingParticle(Canvas canvas, Offset center, double orbitRadius, double angle, Color color, double size) {
    final particleX = center.dx + math.cos(angle * math.pi * 2 - math.pi / 2) * orbitRadius;
    final particleY = center.dy + math.sin(angle * math.pi * 2 - math.pi / 2) * orbitRadius;

    // Particle glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(particleX, particleY), size + 2, glowPaint);

    // Particle core
    final particlePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          color,
        ],
      ).createShader(Rect.fromCircle(center: Offset(particleX, particleY), radius: size));
    canvas.drawCircle(Offset(particleX, particleY), size, particlePaint);
  }

  @override
  bool shouldRepaint(covariant _OrbitalPainter oldDelegate) => oldDelegate.progress != progress;
}
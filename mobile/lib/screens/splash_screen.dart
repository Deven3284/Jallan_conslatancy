import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../utils/page_transitions.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Entrance animations
  late final AnimationController _entranceController;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  // Bottom section animations
  late final AnimationController _bottomController;
  late final Animation<double> _bottomFade;
  late final Animation<Offset> _bottomSlide;

  // Progress animation
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();

    // ── Logo + header animation (starts immediately — no await) ──
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _logoFade = CurvedAnimation(
        parent: _entranceController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut));
    _logoScale = Tween<double>(begin: 0.80, end: 1.0).animate(
      CurvedAnimation(
          parent: _entranceController,
          curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack)),
    );
    _textFade = CurvedAnimation(
        parent: _entranceController, curve: const Interval(0.3, 1.0, curve: Curves.easeOut));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(
          parent: _entranceController,
          curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic)),
    );

    // ── Bottom "Client Portal" section ──
    _bottomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _bottomFade = CurvedAnimation(parent: _bottomController, curve: Curves.easeOut);
    _bottomSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _bottomController, curve: Curves.easeOutCubic),
    );

    // Progress bar animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    // Start immediately — no pre-loading wait
    _runSequence();
  }

  Future<void> _runSequence() async {
    // Start entrance animation right away (no white screen)
    _entranceController.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _bottomController.forward();
    _progressController.forward();

    // Pre-cache image in background while splash is visible
    precacheImage(const AssetImage('assets/images/jc_logo.png'), context);

    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;

    // ignore: use_build_context_synchronously
    Navigator.pushReplacement(context, fadeSlideRoute(const LoginScreen()));
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _bottomController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── City Skyline Background ──────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: size.height * 0.22,
            child: SizedBox(
              height: size.height * 0.30,
              child: CustomPaint(
                painter: _CitySkylinePainter(),
              ),
            ),
          ),

          // ── Road / Perspective lines ─────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: size.height * 0.22,
            child: SizedBox(
              height: size.height * 0.14,
              child: CustomPaint(
                painter: _RoadPainter(),
              ),
            ),
          ),

          // ── Main Content ─────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // ── Logo + Company ───────────────────────────
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Column(
                      children: [
                        // Logo image
                        Image.asset(
                          'assets/images/jc_logo.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 16),
                        // Company name
                        FadeTransition(
                          opacity: _textFade,
                          child: SlideTransition(
                            position: _textSlide,
                            child: Column(
                              children: [
                                Text(
                                  'JALLAN CONSULTANCY',
                                  style: GoogleFonts.poppins(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // "—— Success through Strategy ——"
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 1,
                                      color: Colors.white38,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: Text(
                                        'Success through Strategy',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w300,
                                          color: Colors.white60,
                                          letterSpacing: 0.5,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 40,
                                      height: 1,
                                      color: Colors.white38,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ── Bottom: Progress Bar ─────────────
                FadeTransition(
                  opacity: _bottomFade,
                  child: SlideTransition(
                    position: _bottomSlide,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 64, left: 40, right: 40),
                      child: AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          final percent = (_progressController.value * 100).toInt();
                          return Column(
                            children: [
                              Text(
                                '$percent%',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Loading bar
                              Container(
                                height: 4,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Stack(
                                  children: [
                                    FractionallySizedBox(
                                      widthFactor: _progressController.value,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── City Skyline Painter ────────────────────────────────────────
class _CitySkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFF2A2A2A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Building data: [x_fraction, width_fraction, height_fraction]
    final buildings = [
      // Left side
      [0.00, 0.06, 0.60],
      [0.06, 0.04, 0.45],
      [0.10, 0.07, 0.70],
      [0.17, 0.05, 0.50],
      [0.22, 0.09, 0.80], // tall center-left
      [0.31, 0.04, 0.55],
      [0.35, 0.06, 0.65],
      [0.41, 0.05, 0.40],
      // Center
      [0.46, 0.08, 0.90], // tallest
      [0.54, 0.06, 0.75],
      [0.60, 0.05, 0.55],
      // Right side
      [0.65, 0.08, 0.70],
      [0.73, 0.04, 0.45],
      [0.77, 0.06, 0.60],
      [0.83, 0.05, 0.50],
      [0.88, 0.07, 0.65],
      [0.95, 0.05, 0.40],
    ];

    for (final b in buildings) {
      final x = b[0] * size.width;
      final w = b[1] * size.width;
      final h = b[2] * size.height;
      final y = size.height - h;

      final rect = Rect.fromLTWH(x, y, w, h);
      canvas.drawRect(rect, paint);
      canvas.drawRect(rect, outlinePaint);

      // Draw windows
      _drawWindows(canvas, x, y, w, h);
    }
  }

  void _drawWindows(Canvas canvas, double x, double y, double w, double h) {
    final windowPaint = Paint()
      ..color = const Color(0xFF2E2E2E)
      ..style = PaintingStyle.fill;

    const windowW = 3.0;
    const windowH = 3.0;
    const gapX = 5.0;
    const gapY = 6.0;

    final cols = ((w - gapX) / (windowW + gapX)).floor();
    final rows = ((h - gapY) / (windowH + gapY)).floor();

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final wx = x + gapX + c * (windowW + gapX);
        final wy = y + gapY + r * (windowH + gapY);
        canvas.drawRect(Rect.fromLTWH(wx, wy, windowW, windowH), windowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Road / Perspective Lines Painter ───────────────────────────
class _RoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFF111111)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = const Color(0xFF1E1E1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Road surface
    final roadPath = Path()
      ..moveTo(size.width * 0.15, 0)
      ..lineTo(size.width * 0.85, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(roadPath, roadPaint);

    // Perspective lines
    final vanishX = size.width * 0.5;
    const vanishY = 0.0;

    for (int i = 1; i <= 4; i++) {
      final fraction = i / 5.0;
      final startX = fraction * size.width;
      canvas.drawLine(
        Offset(vanishX + (startX - vanishX) * 0.1, vanishY),
        Offset(startX, size.height),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
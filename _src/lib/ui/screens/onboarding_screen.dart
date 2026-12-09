import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _SlideData {
  final String image;
  final String badgeKey;
  final String titleKey;
  final String descKey;
  final IconData badgeIcon;
  final Color accent;
  final Color softBg;
  final List<Color> cardGradient;

  const _SlideData({
    required this.image,
    required this.badgeKey,
    required this.titleKey,
    required this.descKey,
    required this.badgeIcon,
    required this.accent,
    required this.softBg,
    required this.cardGradient,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _slides = [
    _SlideData(
      image: 'assets/branding/onb_welcome.jpg',
      badgeKey: 'onb.b1',
      titleKey: 'onb.t1',
      descKey: 'onb.d1',
      badgeIcon: Icons.waving_hand_rounded,
      accent: Color(0xFF2F6B4C),
      softBg: Color(0xFFDEEFE4),
      cardGradient: [Color(0xFFD5F0DF), Color(0xFFA9D9BA)],
    ),
    _SlideData(
      image: 'assets/branding/onb_scan.jpg',
      badgeKey: 'onb.b2',
      titleKey: 'onb.t2',
      descKey: 'onb.d2',
      badgeIcon: Icons.auto_awesome,
      accent: Color(0xFF1F7A5C),
      softBg: Color(0xFFD7F2E7),
      cardGradient: [Color(0xFFCFF0E1), Color(0xFF9AD5BC)],
    ),
    _SlideData(
      image: 'assets/branding/onb_redbook.jpg',
      badgeKey: 'onb.b3',
      titleKey: 'onb.t3',
      descKey: 'onb.d3',
      badgeIcon: Icons.shield_outlined,
      accent: Color(0xFFC63637),
      softBg: Color(0xFFFCE6E6),
      cardGradient: [Color(0xFFFDF0D5), Color(0xFFF6D5A7)],
    ),
    _SlideData(
      image: 'assets/branding/onb_diary.jpg',
      badgeKey: 'onb.b4',
      titleKey: 'onb.t4',
      descKey: 'onb.d4',
      badgeIcon: Icons.auto_stories_outlined,
      accent: Color(0xFF35794E),
      softBg: Color(0xFFE1F2E4),
      cardGradient: [Color(0xFFDCF0DF), Color(0xFFB3DCBA)],
    ),
  ];

  late final PageController _pageController = PageController();
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  int _step = 0;
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.hasClients && _pageController.page != null) {
        setState(() => _page = _pageController.page!);
      }
    });
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      _ambient.repeat();
    } else {
      _ambient.value = 0.25;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ambient.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AppState>().finishOnboarding();
  }

  void _next() {
    if (_step < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutBack,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final slide = _slides[_step];
    final muted = onSurfaceMuted(context);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [
                    slide.accent.withValues(alpha: .18),
                    C.bgDark,
                    C.bgDark,
                  ]
                : [
                    slide.softBg.withValues(alpha: .85),
                    C.bg,
                    Colors.white,
                  ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              children: [
                // Жоғарғы панель: QUNAR логотипі + тіл + Өткізіп жіберу
                Row(
                  children: [
                    const QunarBrand(logoSize: 36, fontSize: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          InkWell(
                            onTap: () {
                              final nextLang = Lang.values[
                                  (s.lang.index + 1) % Lang.values.length];
                              s.setLang(nextLang);
                            },
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: dark ? C.cardDark : Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: dark ? C.lineDark : C.line),
                              ),
                              child: Text(
                                s.lang.code.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: dark ? C.textDark : C.greenInk,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: const Size(0, 36),
                              ),
                              onPressed: _finish,
                              child: Text(
                                tr('onb.skip'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Мультяшный анимациялық сахна (PageView + қалқымалы кейіпкер + жарқылдар)
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _step = i),
                    itemBuilder: (context, index) {
                      final item = _slides[index];
                      final delta = (index - _page).clamp(-1.0, 1.0);
                      final scale = 1.0 - (delta.abs() * 0.12);
                      final tilt = delta * 0.06;

                      return AnimatedBuilder(
                        animation: _ambient,
                        builder: (context, child) {
                          final phase = _ambient.value * 2 * math.pi;
                          final bobY = math.sin(phase + index) * 8.0;
                          final pulse = 1.0 + math.sin(phase * 2) * 0.015;

                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _CartoonSparklesPainter(
                                    progress: _ambient.value,
                                    accent: item.accent,
                                    dark: dark,
                                  ),
                                ),
                              ),
                              Transform.translate(
                                offset: Offset(0, bobY),
                                child: Transform.rotate(
                                  angle: tilt,
                                  child: Transform.scale(
                                    scale: scale * pulse,
                                    child: child,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(36),
                            gradient: LinearGradient(
                              colors: item.cardGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: .85),
                              width: 4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: item.accent.withValues(alpha: .22),
                                blurRadius: 30,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                item.image,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Icon(
                                    item.badgeIcon,
                                    size: 96,
                                    color: item.accent,
                                  ),
                                ),
                              ),
                              // Жоғарғы сол жақтағы мультяшный «белгі-көпіршік»
                              Positioned(
                                top: 14,
                                left: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color:
                                        Colors.white.withValues(alpha: .92),
                                    borderRadius: BorderRadius.circular(999),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: .08),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(item.badgeIcon,
                                          size: 15, color: item.accent),
                                      const SizedBox(width: 6),
                                      Text(
                                        tr(item.badgeKey),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: item.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),

                // Слайд индикаторлары
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutBack,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 9,
                      width: i == _step ? 30 : 9,
                      decoration: BoxDecoration(
                        color: i == _step
                            ? slide.accent
                            : (dark ? C.surface2Dark : C.line),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Анимациямен ауысатын тақырып пен сипаттама
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 340),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.16),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey('text-$_step-${s.lang.code}'),
                    children: [
                      Text(
                        tr(slide.titleKey),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.4,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(slide.descKey),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: muted,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Негізгі батырма (түсі слайдқа қарай жұмсақ өзгереді)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: slide.accent.withValues(alpha: .30),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: FilledButton.icon(
                    key: const Key('onboarding_next_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: slide.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _next,
                    icon: Icon(
                      _step == _slides.length - 1
                          ? Icons.rocket_launch_rounded
                          : Icons.arrow_forward_rounded,
                      size: 20,
                    ),
                    label: Text(
                      tr(_step == _slides.length - 1 ? 'onb.start' : 'onb.next'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Мультяшный фондық бөлшектер: қалқып жүрген жапырақшалар, жұлдызшалар және жұмсақ шеңберлер.
class _CartoonSparklesPainter extends CustomPainter {
  final double progress;
  final Color accent;
  final bool dark;

  const _CartoonSparklesPainter({
    required this.progress,
    required this.accent,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;
    final spots = [
      (0.10, 0.14, 7.0, 0.0, true),
      (0.90, 0.18, 9.0, 1.4, false),
      (0.08, 0.80, 8.5, 2.5, false),
      (0.92, 0.76, 7.5, 3.8, true),
      (0.18, 0.46, 5.5, 4.9, true),
      (0.85, 0.48, 6.0, 0.8, true),
    ];

    for (final s in spots) {
      final dx = s.$1 * size.width + math.cos(t + s.$4) * 8;
      final dy = s.$2 * size.height + math.sin(t + s.$4) * 10;
      final alpha = (0.28 + 0.22 * math.sin(t * 2 + s.$4)).clamp(0.08, 0.55);
      final paint = Paint()
        ..color = (s.$5 ? const Color(0xFFE0A42A) : accent)
            .withValues(alpha: dark ? alpha * 0.9 : alpha)
        ..style = PaintingStyle.fill;

      if (s.$5) {
        _drawSparkleStar(canvas, Offset(dx, dy), s.$3, paint);
      } else {
        _drawCartoonLeaf(canvas, Offset(dx, dy), s.$3, t * 0.5 + s.$4, paint);
      }
    }
  }

  void _drawSparkleStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawCartoonLeaf(
      Canvas canvas, Offset c, double r, double angle, Paint paint) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(r * 0.95, 0, 0, r)
      ..quadraticBezierTo(-r * 0.95, 0, 0, -r)
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CartoonSparklesPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accent != accent ||
      oldDelegate.dark != dark;
}

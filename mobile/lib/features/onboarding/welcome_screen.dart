import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/gitako_wordmark.dart';
import '../../shared/widgets/primary_button.dart';

/// Welcome carousel matching /screens_download/onboarding_splash_done/_ Welcome.png.
/// Three pages introducing the OS, finishing by routing to the (future) farm
/// setup flow.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _ctrl = PageController();
  int _index = 0;

  static const _pages = [
    _Page(
      pill: 'Welcome',
      title: 'Run your whole farm\nfrom your phone.',
      body:
          'Plan a season, do the work, record what happened, see how it went — one loop, every enterprise.',
      illustration: _IllustrationKind.field,
    ),
    _Page(
      pill: 'Offline-first',
      title: 'Works without a signal.',
      body:
          "Log activities in the field. Gitako saves them locally and syncs when you're back online.",
      illustration: _IllustrationKind.cloud,
    ),
    _Page(
      pill: 'Your records',
      title: 'Build your operational\ntrack record.',
      body: 'Use it for credit, insurance, or growth — your data, your decision.',
      illustration: _IllustrationKind.growth,
    ),
  ];

  void _next() {
    if (_index < _pages.length - 1) {
      _ctrl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    } else {
      context.go('/onboarding/account-type');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GitakoSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const GitakoWordmark(),
                  TextButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Skip',
                        style: TextStyle(color: GitakoColors.textSecondary, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: GitakoSpacing.md),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _PageContent(page: _pages[i]),
                ),
              ),
              Row(
                children: List.generate(_pages.length, (i) {
                  final active = i == _index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 6),
                    width: active ? 22 : 8,
                    height: 4,
                    decoration: BoxDecoration(
                      color: active ? GitakoColors.brandDeep : GitakoColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              const SizedBox(height: GitakoSpacing.lg),
              PrimaryButton(
                label: _index == _pages.length - 1 ? 'Get started' : 'Continue',
                onPressed: _next,
              ),
              const SizedBox(height: GitakoSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}

enum _IllustrationKind { field, cloud, growth }

class _Page {
  const _Page({
    required this.pill,
    required this.title,
    required this.body,
    required this.illustration,
  });

  final String pill;
  final String title;
  final String body;
  final _IllustrationKind illustration;
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.page});
  final _Page page;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: _Illustration(kind: page.illustration),
        ),
        const SizedBox(height: GitakoSpacing.lg),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: GitakoColors.brandSoft,
            borderRadius: BorderRadius.circular(40),
          ),
          child: Text(
            page.pill,
            style: const TextStyle(
                color: GitakoColors.brandDeep, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: GitakoSpacing.md),
        Text(page.title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, height: 1.2)),
        const SizedBox(height: GitakoSpacing.sm),
        Text(page.body,
            style: const TextStyle(color: GitakoColors.textSecondary, fontSize: 14, height: 1.4)),
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.kind});
  final _IllustrationKind kind;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: GitakoColors.brandSoft,
        borderRadius: BorderRadius.circular(GitakoRadius.lg),
      ),
      child: CustomPaint(painter: _FieldPainter(kind: kind), size: Size.infinite),
    );
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({required this.kind});
  final _IllustrationKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final earth = Paint()..color = const Color(0xFFE5DDC7);
    final crop = Paint()
      ..color = GitakoColors.brandDeep
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final sun = Paint()..color = const Color(0xFFD8A35E);

    final horizonY = size.height * 0.45;
    final earthPath = Path()
      ..moveTo(0, horizonY)
      ..lineTo(size.width, horizonY)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(earthPath, earth);

    // crop rows
    for (var y = horizonY + 12; y < size.height; y += 12) {
      final delta = (y - horizonY) / (size.height - horizonY);
      final inset = (1 - delta) * size.width * 0.2;
      canvas.drawLine(Offset(inset, y), Offset(size.width - inset, y), crop);
    }

    if (kind == _IllustrationKind.field || kind == _IllustrationKind.growth) {
      canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.22),
        size.width * 0.07,
        sun,
      );
    }

    // central card
    final cardWidth = size.width * 0.42;
    final cardHeight = size.height * 0.6;
    final cardRect = Rect.fromCenter(
      center: Offset(size.width * 0.42, horizonY - 4),
      width: cardWidth,
      height: cardHeight,
    );
    final cardPaint = Paint()..color = Colors.white;
    final cardBorder = Paint()
      ..color = GitakoColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rrect = RRect.fromRectAndRadius(cardRect, const Radius.circular(8));
    canvas.drawRRect(rrect, cardPaint);
    canvas.drawRRect(rrect, cardBorder);

    final headerPaint = Paint()..color = GitakoColors.brandDeep;
    canvas.drawRect(
      Rect.fromLTWH(cardRect.left + 8, cardRect.top + 8, cardWidth - 16, 6),
      headerPaint,
    );
    final innerPaint = Paint()..color = GitakoColors.brandSoft;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cardRect.left + 8, cardRect.top + 22, cardWidth - 16, cardHeight * 0.35),
        const Radius.circular(4),
      ),
      innerPaint,
    );

    final checkBg = Paint()..color = GitakoColors.brandDeep;
    final checkCenter = Offset(cardRect.right - 16, cardRect.bottom - 16);
    canvas.drawCircle(checkCenter, 10, checkBg);
    final checkLine = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(checkCenter.dx - 4, checkCenter.dy),
      Offset(checkCenter.dx - 1, checkCenter.dy + 3),
      checkLine,
    );
    canvas.drawLine(
      Offset(checkCenter.dx - 1, checkCenter.dy + 3),
      Offset(checkCenter.dx + 5, checkCenter.dy - 4),
      checkLine,
    );
  }

  @override
  bool shouldRepaint(covariant _FieldPainter old) => old.kind != kind;
}

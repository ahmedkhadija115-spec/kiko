import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class KikoLogo extends StatelessWidget {
  const KikoLogo({super.key, this.compact = false, this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 42,
          height: 42,
          child: CustomPaint(painter: _LogoPainter()),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'KIKO',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                  height: 1,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'CARE',
                style: TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Semantics(
      label: 'KIKO CARE home',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(padding: const EdgeInsets.all(4), child: logo),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final background = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.royal, AppColors.teal],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      background,
    );

    final heart = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * .18, size.height * .50)
      ..lineTo(size.width * .34, size.height * .50)
      ..lineTo(size.width * .42, size.height * .34)
      ..lineTo(size.width * .54, size.height * .66)
      ..lineTo(size.width * .63, size.height * .50)
      ..lineTo(size.width * .82, size.height * .50);
    canvas.drawPath(path, heart);

    final cross = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * .75, size.height * .25),
          width: size.width * .18,
          height: size.height * .07,
        ),
        const Radius.circular(3),
      ),
      cross,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * .75, size.height * .25),
          width: size.width * .07,
          height: size.height * .18,
        ),
        const Radius.circular(3),
      ),
      cross,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const Color _busDark = Color(0xFF1C75BC);
const Color _busLight = Color(0xFF27AAE1);

/// Hiệu ứng loading: xe buýt chạy ngang màn hình, bên dưới là 3 chấm nảy.
class BusLoading extends StatefulWidget {
  const BusLoading({super.key});

  @override
  State<BusLoading> createState() => _BusLoadingState();
}

class _BusLoadingState extends State<BusLoading>
    with SingleTickerProviderStateMixin {
  // Bắt đầu từ 0.2 để xe đã ở trong màn hình ngay khung hình đầu tiên.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
    value: 0.2,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      child: RepaintBoundary(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 70,
              child: CustomPaint(painter: _BusPainter(_controller)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: 48,
              height: 20,
              child: CustomPaint(painter: _DotsPainter(_controller)),
            ),
          ],
        ),
      ),
    );
  }
}

// Mọi chuyển động phụ đều lặp số nguyên lần trong một vòng của controller,
// nhờ vậy không bị giật khi vòng lặp quay về đầu.
class _BusPainter extends CustomPainter {
  _BusPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  static const double _busWidth = 104;
  static const double _bodyHeight = 44;
  static const double _wheelRadius = 8.5;
  static const double _speedLineSpace = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final roadY = size.height - 3;
    canvas.clipRect(Offset.zero & size);

    _paintRoad(canvas, size, roadY, t);

    final distance = t * (size.width + _busWidth + _speedLineSpace);
    canvas.save();
    canvas.translate(distance - _busWidth, 0);
    _paintSpeedLines(canvas, roadY, t);

    final bob = math.sin(t * 2 * math.pi * 8) * 1.2;
    canvas.save();
    canvas.translate(0, roadY - _wheelRadius - _bodyHeight + 1 + bob);
    _paintBody(canvas);
    canvas.restore();

    for (final x in const [25.0, 80.0]) {
      _paintWheel(
        canvas,
        Offset(x, roadY - _wheelRadius - 1),
        distance / _wheelRadius,
      );
    }
    canvas.restore();
  }

  void _paintRoad(Canvas canvas, Size size, double y, double t) {
    const dash = 16.0;
    const period = 28.0;
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var x = -((t * 6) % 1) * period; x < size.width; x += period) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
    }
  }

  void _paintSpeedLines(Canvas canvas, double roadY, double t) {
    final paint = Paint()
      ..color = _busLight.withValues(alpha: 0.45)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final wave = 0.5 + 0.5 * math.sin(2 * math.pi * (t * 5 + i / 3));
      final y = roadY - 44 + i * 13;
      canvas.drawLine(Offset(-8 - 10 - 12 * wave, y), Offset(-8, y), paint);
    }
  }

  void _paintBody(Canvas canvas) {
    const rect = Rect.fromLTWH(0, 0, _busWidth, _bodyHeight);
    final body = RRect.fromRectAndCorners(
      rect,
      topLeft: const Radius.circular(9),
      topRight: const Radius.circular(14),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(7),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [_busDark, _busLight],
        ).createShader(rect),
    );

    final white = Paint()..color = Colors.white;
    // 4 cửa sổ hành khách.
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(8 + i * 18.5, 8, 14.5, 14),
          const Radius.circular(3),
        ),
        white,
      );
    }
    // Kính lái ở đầu xe, bên phải.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(84, 8, 20, 18),
        topLeft: const Radius.circular(3),
        bottomLeft: const Radius.circular(3),
        topRight: const Radius.circular(6),
      ),
      white,
    );
    // Sọc thân xe và đèn pha.
    canvas.drawRect(
      const Rect.fromLTWH(0, 28, 78, 2),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(97, 31, 7, 5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFDE68A),
    );
  }

  void _paintWheel(Canvas canvas, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      _wheelRadius + 2,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset.zero,
      _wheelRadius,
      Paint()..color = const Color(0xFF2F2F2F),
    );
    canvas.rotate(angle);
    final spoke = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(const Offset(-4.5, 0), const Offset(4.5, 0), spoke);
      canvas.rotate(math.pi / 3);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BusPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.progress) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 3.5;
    for (var i = 0; i < 3; i++) {
      final phase = (progress.value * 3 - i * 0.16) % 1;
      // Nảy trong nửa đầu chu kỳ, nửa sau đứng yên.
      final jump = phase < 0.5 ? math.sin(phase * 2 * math.pi) : 0.0;
      canvas.drawCircle(
        Offset(
          size.width / 2 + (i - 1) * 16,
          size.height - radius - jump * 10,
        ),
        radius,
        Paint()..color = _busLight.withValues(alpha: 0.45 + 0.55 * jump),
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

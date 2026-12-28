import 'package:flutter/material.dart';

import 'theme.dart';

class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.labels,
    this.prefix = '',
    this.maxBarHeight = 70,
    this.barWidth = 27,
    this.color = const Color(0xFF545E63),
  });

  final List<int> values;
  final List<String> labels;
  final String prefix;
  final double maxBarHeight;
  final double barWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final top = values.fold(1, (a, b) => a > b ? a : b);
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      for (var i = 0; i < values.length; i++)
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$prefix${values[i]}', style: ts(10, color: C.text, weight: 700)),
            const SizedBox(height: 4),
            Container(
              width: barWidth,
              height: maxBarHeight * values[i] / top,
              decoration: BoxDecoration(
                color: i == values.length - 1 ? C.green : color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 9),
            FittedBox(fit: BoxFit.scaleDown, child: Text(labels[i], maxLines: 1, style: ts(10, color: C.faint))),
          ]),
        ),
    ]);
  }
}

class LineChart extends StatelessWidget {
  const LineChart({super.key, required this.values, required this.min, required this.max, required this.ticks, this.height = 128});

  final List<double> values;
  final double min;
  final double max;

  /// Подписи сетки снизу вверх, равномерно от [min] до [max].
  final List<int> ticks;
  final double height;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(double.infinity, height), painter: _LinePainter(values, min, max, ticks));
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.min, this.max, this.ticks);

  final List<double> values;
  final double min;
  final double max;
  final List<int> ticks;

  static const left = 25.0;
  static const pad = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final right = size.width - pad;
    final bottom = size.height - pad;
    double y(double v) => bottom - (v - min) / (max - min) * (bottom - pad);
    double x(int i) => values.length < 2 ? right : left + (right - left) * i / (values.length - 1);

    final grid = Paint()
      ..color = C.track
      ..strokeWidth = 1;
    for (final t in ticks) {
      final ty = y(t.toDouble());
      for (var gx = left; gx < right; gx += 8) {
        canvas.drawLine(Offset(gx, ty), Offset(gx + 4, ty), grid);
      }
      final label = TextPainter(
        text: TextSpan(text: '$t', style: ts(10, color: C.faint)),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(0, ty - label.height / 2));
      label.dispose();
    }

    final line = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      line.lineTo(x(i), y(values[i]));
    }
    final area = Path.from(line)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = C.green.withAlpha(28));
    canvas.drawPath(
      line,
      Paint()
        ..color = C.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
    final end = Offset(right, y(values.last));
    canvas.drawCircle(end, 4.5, Paint()..color = C.card);
    canvas.drawCircle(end, 3, Paint()..color = C.green);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.values != values;
}

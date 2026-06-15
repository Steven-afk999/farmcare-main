import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';

class KontrolSuhuScreen extends StatelessWidget {
  const KontrolSuhuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final sensor = state.latestSensor;

        return Scaffold(
          backgroundColor: Colors.white,

          // APPBAR BACK BUTTON
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 26,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: const Text(
              'Controlling Suhu',
              style: TextStyle(
                color: Colors.black,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    children: [
                      Center(
                        child: Container(
                          width: 270,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4FE66C),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _GaugeItem(
                                  title: 'Suhu saat ini',
                                  valueText:
                                      '${sensor.suhu.toStringAsFixed(0)}°C',
                                  minText: '10°C',
                                  maxText: '60°C',
                                  percentage: _normalize(
                                    sensor.suhu,
                                    min: 10,
                                    max: 60,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: _GaugeItem(
                                  title: 'Kelembapan',
                                  valueText:
                                      '${sensor.kelembaban.toStringAsFixed(0)}%',
                                  minText: '0%',
                                  maxText: '100%',
                                  percentage:
                                      (sensor.kelembaban / 100).clamp(0.0, 1.0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 90),

                      _ControlRow(
                        icon: Icons.lightbulb_outline,
                        label: 'Lampu',
                        value: state.lampuActive,
                        onChanged: (v) {
                          state.toggleLampu(v);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Lampu Pemanas ${v ? 'diaktifkan' : 'dimatikan'}',
                              ),
                              backgroundColor: const Color(0xFF3FB458),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 30),

                      _ControlRow(
                        icon: Icons.water_drop_outlined,
                        label: 'Mist Nozzle',
                        value: state.mistNozzleActive,
                        onChanged: (v) {
                          state.toggleMistNozzle(v);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Mist Nozzle ${v ? 'diaktifkan' : 'dimatikan'}',
                              ),
                              backgroundColor: const Color(0xFF3FB458),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static double _normalize(
    double value, {
    required double min,
    required double max,
  }) {
    if (max <= min) return 0;
    final result = (value - min) / (max - min);
    return result.clamp(0.0, 1.0);
  }
}

class _GaugeItem extends StatelessWidget {
  final String title;
  final String valueText;
  final String minText;
  final String maxText;
  final double percentage;

  const _GaugeItem({
    required this.title,
    required this.valueText,
    required this.minText,
    required this.maxText,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPaint(
          size: const Size(92, 52),
          painter: _SemiCircleGaugePainter(
            percentage: percentage,
          ),
          child: SizedBox(
            width: 92,
            height: 52,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  valueText,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),

        SizedBox(
          width: 92,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                minText,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                maxText,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 5),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _SemiCircleGaugePainter extends CustomPainter {
  final double percentage;

  _SemiCircleGaugePainter({
    required this.percentage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 17.0;

    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final backgroundPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final progressPaint = Paint()
      ..color = const Color(0xFF3FB458)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      backgroundPaint,
    );

    canvas.drawArc(
      rect,
      math.pi,
      math.pi * percentage,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SemiCircleGaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage;
  }
}

class _ControlRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ControlRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Icon(
              icon,
              color: Colors.black,
              size: 40,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 1,
                  color: const Color(0xFFE0E0E0),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF30C85A),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFA5A9C8),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
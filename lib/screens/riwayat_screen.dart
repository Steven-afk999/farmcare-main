import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../services/app_state.dart';
import '../models/models.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          selectedIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });

    _tabController.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: 27,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Riwayat',
          style: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                children: [
                  Expanded(
                    child: _TabButton(
                      title: 'Suhu',
                      isActive: selectedIndex == 0,
                      onTap: () => _changeTab(0),
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    child: _TabButton(
                      title: 'Pakan',
                      isActive: selectedIndex == 1,
                      onTap: () => _changeTab(1),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: const [
                  _SuhuHistory(),
                  _PakanHistory(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? const Color(0xFF4FE66C) : const Color(0xFFCFE8D4),
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SuhuHistory extends StatelessWidget {
  const _SuhuHistory();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final chartData = state.sensorHistory
            .take(24)
            .map((s) => s.suhu)
            .toList()
            .reversed
            .toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: const Color(0xFFDADADA),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: 'Hari Ini',
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: Colors.black54,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Hari Ini',
                        child: Text(
                          'Hari Ini',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              height: 180,
              width: double.infinity,
              child: CustomPaint(
                painter: _FigmaLineChartPainter(
                  data: chartData.isEmpty
                      ? [
                          20,
                          25,
                          26,
                          26.3,
                          27,
                          28.5,
                          25,
                          25.3,
                          29,
                          30,
                          30.5,
                          31,
                          31.5,
                          31,
                          29.8,
                          29.8,
                          28.7,
                          28.4,
                          27,
                          26,
                          24,
                          25,
                        ]
                      : chartData,
                  minY: 15,
                  maxY: 35,
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (state.tempHistory.isNotEmpty)
              ...state.tempHistory.map(
                (h) => _TempCard(history: h),
              ),
          ],
        );
      },
    );
  }
}

class _PakanHistory extends StatelessWidget {
  const _PakanHistory();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          children: [
            if (state.feedingHistory.isEmpty)
              const Column(
                children: [
                  _FeedCardDummy(
                    kandang: 'Kandang Barat',
                    title: 'Stok Hampir Habis',
                    description:
                        'Stok pakan pada mesin kandang barat hampir habis',
                    date: '15 Oct 2025, 12:45',
                    isWarning: true,
                  ),
                  SizedBox(height: 20),
                  _FeedCardDummy(
                    kandang: 'Kandang Utara',
                    title: '07.00',
                    description:
                        'Takaran : 500 gram\nStatus: Sudah Diberikan',
                    date: '15 Oct 2025, 12:45',
                  ),
                  SizedBox(height: 20),
                  _FeedCardDummy(
                    kandang: 'Kandang Barat',
                    title: '07.00',
                    description:
                        'Takaran: 500 gram\nStatus: Sudah Diberikan',
                    date: '15 Oct 2025, 12:45',
                  ),
                ],
              )
            else
              ...state.feedingHistory.map(
                (h) => _FeedHistoryCard(history: h),
              ),
          ],
        );
      },
    );
  }
}

class _TempCard extends StatelessWidget {
  final TemperatureHistory history;

  const _TempCard({
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF35E553),
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 4,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.device_thermostat,
            color: Colors.black,
            size: 42,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  history.kandang,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  history.aksi,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${history.suhu.toStringAsFixed(1)}°C  •  ${history.kelembaban.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Text(
            DateFormat('dd MMM yyyy, HH:mm').format(history.waktu),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedHistoryCard extends StatelessWidget {
  final FeedingHistory history;

  const _FeedHistoryCard({
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF35E553),
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 4,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 34,
            child: Icon(
              Icons.spa_outlined,
              color: Colors.black,
              size: 38,
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  history.scheduleName,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  history.isManual ? 'Manual' : history.scheduleName,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Takaran: ${history.jumlah.toInt()} gram\nStatus: ${history.status}',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 11,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.topRight,
            child: Text(
              DateFormat('dd MMM yyyy, HH:mm').format(history.waktu),
              style: const TextStyle(
                color: Colors.black,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedCardDummy extends StatelessWidget {
  final String kandang;
  final String title;
  final String description;
  final String date;
  final bool isWarning;

  const _FeedCardDummy({
    required this.kandang,
    required this.title,
    required this.description,
    required this.date,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isWarning ? 88 : 92,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
      decoration: BoxDecoration(
        color: const Color(0xFF35E553),
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 4,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 34,
            child: Icon(
              Icons.spa_outlined,
              color: Colors.black,
              size: 38,
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kandang,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 11,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.topRight,
            child: Text(
              date,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FigmaLineChartPainter extends CustomPainter {
  final List<double> data;
  final double minY;
  final double maxY;

  _FigmaLineChartPainter({
    required this.data,
    required this.minY,
    required this.maxY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartLeft = 42.0;
    final chartRight = size.width - 8;
    final chartTop = 4.0;
    final chartBottom = size.height - 28;
    final chartWidth = chartRight - chartLeft;
    final chartHeight = chartBottom - chartTop;

    final gridPaint = Paint()
      ..color = const Color(0xFFDDE8FF)
      ..strokeWidth = 1;

    final dashedPaint = Paint()
      ..color = const Color(0xFFDDE8FF)
      ..strokeWidth = 1;

    const labelStyle = TextStyle(
      color: Color(0xFF7EA0E7),
      fontSize: 11,
    );

    final yLabels = [35, 30, 25];

    for (final yValue in yLabels) {
      final y = chartTop + (maxY - yValue) / (maxY - minY) * chartHeight;

      _drawDashedLine(
        canvas,
        Offset(chartLeft, y),
        Offset(chartRight, y),
        dashedPaint,
      );

      _drawText(
        canvas,
        yValue.toString(),
        Offset(20, y - 7),
        labelStyle,
      );
    }

    final xPositions = [
      {'label': '01.00', 'value': 0.00},
      {'label': '05.00', 'value': 0.22},
      {'label': '09.00', 'value': 0.44},
      {'label': '13.00', 'value': 0.66},
      {'label': '17.00', 'value': 0.84},
      {'label': '21.00', 'value': 1.00},
    ];

    for (final item in xPositions) {
      final x = chartLeft + (item['value'] as double) * chartWidth;

      _drawDashedLine(
        canvas,
        Offset(x, chartTop),
        Offset(x, chartBottom),
        gridPaint,
      );

      _drawText(
        canvas,
        item['label'] as String,
        Offset(x - 16, chartBottom + 8),
        labelStyle,
      );
    }

    if (data.length < 2) return;

    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final x = chartLeft + (i / (data.length - 1)) * chartWidth;
      final normalised = (data[i] - minY) / (maxY - minY);
      final y = chartBottom - normalised.clamp(0.0, 1.0) * chartHeight;

      points.add(Offset(x, y));
    }

    final fillPath = Path();
    fillPath.moveTo(points.first.dx, chartBottom);

    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }

    fillPath.lineTo(points.last.dx, chartBottom);
    fillPath.close();

    final fillPaint = Paint()
      ..color = const Color(0xFFBFD3FF).withOpacity(0.35)
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    final wavePaint = Paint()
      ..color = const Color(0xFFDFE9FF).withOpacity(0.75)
      ..style = PaintingStyle.fill;

    final wavePath = Path();
    wavePath.moveTo(chartLeft, chartBottom);

    for (double x = chartLeft; x <= chartRight; x++) {
      final t = (x - chartLeft) / chartWidth;
      final y = chartTop +
          chartHeight *
              (0.55 +
                  0.25 * math.sin(t * math.pi * 8) +
                  0.08 * math.sin(t * math.pi * 15));

      wavePath.lineTo(x, y.clamp(chartTop + 15, chartBottom));
    }

    wavePath.lineTo(chartRight, chartBottom);
    wavePath.close();

    canvas.drawPath(wavePath, wavePaint);

    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];

      final controlPoint1 = Offset(
        previous.dx + (current.dx - previous.dx) / 2,
        previous.dy,
      );

      final controlPoint2 = Offset(
        previous.dx + (current.dx - previous.dx) / 2,
        current.dy,
      );

      linePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        current.dx,
        current.dy,
      );
    }

    final linePaint = Paint()
      ..color = const Color(0xFF1C33FF)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
  ) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;

    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final distance = math.sqrt(dx * dx + dy * dy);

    if (distance == 0) return;

    final direction = Offset(dx / distance, dy / distance);

    double currentDistance = 0;

    while (currentDistance < distance) {
      final from = start + direction * currentDistance;
      final to = start + direction * math.min(currentDistance + dashWidth, distance);

      canvas.drawLine(from, to, paint);

      currentDistance += dashWidth + dashSpace;
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style,
  ) {
    final span = TextSpan(
      text: text,
      style: style,
    );

    final painter = TextPainter(
      text: span,
      textDirection: ui.TextDirection.ltr,
    );

    painter.layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _FigmaLineChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.minY != minY ||
        oldDelegate.maxY != maxY;
  }
}
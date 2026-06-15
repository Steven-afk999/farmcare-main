import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/app_state.dart';

class KontrolPakanScreen extends StatelessWidget {
  const KontrolPakanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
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
              'Controlling Pakan',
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 34, 18, 28),
                          decoration: BoxDecoration(
                            color: const Color(0xFF064F18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Stock',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),

                              const SizedBox(height: 10),

                              _StockBar(
                                percentage: state.feedPercentage,
                              ),

                              const SizedBox(height: 34),

                              Row(
                                children: [
                                  const Text(
                                    'Jadwal Pakan',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      _showAddScheduleDialog(context, state);
                                    },
                                    child: const Icon(
                                      Icons.add_circle_outline,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 26),

                              if (state.schedules.isEmpty)
                                const Center(
                                  child: Text(
                                    '- Belum Ada Jadwal -',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: state.schedules.map((s) {
                                    return _ScheduleItem(
                                      schedule: s,
                                      onTap: () {
                                        _showEditDialog(context, state, s);
                                      },
                                      onDelete: () {
                                        _confirmDelete(context, state, s);
                                      },
                                      onToggle: (v) {
                                        state.toggleSchedule(s.id, v);
                                      },
                                    );
                                  }).toList(),
                                ),

                              const SizedBox(height: 36),

                              const Text(
                                'Takaran',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),

                              const SizedBox(height: 10),

                              _TakaranBox(
                                value: state.takaran,
                                onTap: () {
                                  _showTakaranDialog(context, state);
                                },
                              ),

                              const SizedBox(height: 60),
                            ],
                          ),
                        ),

                        const SizedBox(height: 74),

                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: state.feedPercentage > 0
                                ? () {
                                    state.berikanPakanManual();

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Pakan diberikan: ${state.takaran.toInt()} gram',
                                        ),
                                        backgroundColor:
                                            const Color(0xFF3FB458),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3FB458),
                              disabledBackgroundColor: Colors.grey.shade300,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            child: const Text(
                              'Simpan',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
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
    );
  }

  void _showAddScheduleDialog(BuildContext context, AppState state) {
    _showScheduleDialog(context, state, null);
  }

  void _showEditDialog(
    BuildContext context,
    AppState state,
    FeedingSchedule s,
  ) {
    _showScheduleDialog(context, state, s);
  }

  void _showScheduleDialog(
    BuildContext context,
    AppState state,
    FeedingSchedule? existing,
  ) {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final waktuCtrl = TextEditingController(text: existing?.waktu ?? '06:00');
    double jumlah = existing?.jumlahPakan ?? 30;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              existing == null ? 'Tambah Jadwal' : 'Edit Jadwal',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nama:',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    hintText: 'Beri nama jadwal',
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Waktu:',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: waktuCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'HH:MM',
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    suffixIcon: const Icon(Icons.access_time),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  keyboardType: TextInputType.datetime,
                  onTap: () async {
                    final parts = waktuCtrl.text.split(':');

                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: TimeOfDay(
                        hour: int.tryParse(
                              parts.isNotEmpty ? parts[0] : '6',
                            ) ??
                            6,
                        minute: int.tryParse(
                              parts.length > 1 ? parts[1] : '0',
                            ) ??
                            0,
                      ),
                    );

                    if (picked != null) {
                      waktuCtrl.text =
                          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                    }
                  },
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    const Text(
                      'Jumlah pakan:',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${jumlah.toInt()} gram',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

                Slider(
                  value: jumlah,
                  min: 10,
                  max: 200,
                  divisions: 19,
                  label: '${jumlah.toInt()} g',
                  activeColor: const Color(0xFF3FB458),
                  onChanged: (v) {
                    setState(() {
                      jumlah = v;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                },
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (namaCtrl.text.isEmpty) return;

                  if (existing == null) {
                    state.addSchedule(
                      FeedingSchedule(
                        id: DateTime.now()
                            .millisecondsSinceEpoch
                            .toString(),
                        nama: namaCtrl.text,
                        waktu: waktuCtrl.text,
                        jumlahPakan: jumlah,
                      ),
                    );
                  } else {
                    existing.nama = namaCtrl.text;
                    existing.waktu = waktuCtrl.text;
                    existing.jumlahPakan = jumlah;
                    state.updateSchedule(existing);
                  }

                  Navigator.pop(ctx);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        existing == null
                            ? 'Jadwal berhasil ditambahkan'
                            : 'Jadwal berhasil diperbarui',
                      ),
                      backgroundColor: const Color(0xFF3FB458),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3FB458),
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  existing == null ? 'Tambah' : 'Simpan',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    AppState state,
    FeedingSchedule s,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin Menghapus Jadwal Pemberian Pakan "${s.nama}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text(
                'Tidak',
                style: TextStyle(
                  color: Colors.black54,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                state.removeSchedule(s.id);
                Navigator.pop(ctx);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _showTakaranDialog(BuildContext context, AppState state) {
    double jumlah = state.takaran;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Ubah Takaran',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${jumlah.toInt()} Gram',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Slider(
                    value: jumlah,
                    min: 10,
                    max: 200,
                    divisions: 19,
                    label: '${jumlah.toInt()} g',
                    activeColor: const Color(0xFF3FB458),
                    onChanged: (v) {
                      setState(() {
                        jumlah = v;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Batal',
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    state.setTakaran(jumlah);
                    Navigator.pop(ctx);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Takaran diubah menjadi ${jumlah.toInt()} gram',
                        ),
                        backgroundColor: const Color(0xFF3FB458),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3FB458),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StockBar extends StatelessWidget {
  final double percentage;

  const _StockBar({
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final safePercentage = percentage.clamp(0.0, 1.0);

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 18,
            width: double.infinity,
            child: Stack(
              children: [
                Container(
                  color: Colors.black,
                ),
                FractionallySizedBox(
                  widthFactor: safePercentage,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF4DEB69),
                          Color(0xFF47E763),
                          Color(0xFF1F8D35),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 4),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 52),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Low',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
              Text(
                'Midle',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
              Text(
                'High',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TakaranBox extends StatelessWidget {
  final double value;
  final VoidCallback onTap;

  const _TakaranBox({
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Text(
                '${value.toInt()} Gram',
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.edit_outlined,
                color: Colors.black,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleItem extends StatelessWidget {
  final FeedingSchedule schedule;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  const _ScheduleItem({
    required this.schedule,
    required this.onTap,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withOpacity(0.18),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onTap,
            child: const Icon(
              Icons.schedule,
              color: Colors.white,
              size: 22,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.nama,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${schedule.waktu}  •  ${schedule.jumlahPakan.toInt()} gram',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Switch(
            value: schedule.isActive,
            onChanged: onToggle,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF3FB458),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),

          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
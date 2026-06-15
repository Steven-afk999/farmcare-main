
class SensorData {
  final double suhu;
  final double kelembaban;
  final DateTime waktu;

  SensorData({
    required this.suhu,
    required this.kelembaban,
    required this.waktu,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      suhu: (json['suhu'] as num).toDouble(),
      kelembaban: (json['kelembaban'] as num).toDouble(),
      waktu: DateTime.parse(json['waktu']),
    );
  }

  Map<String, dynamic> toJson() => {
        'suhu': suhu,
        'kelembaban': kelembaban,
        'waktu': waktu.toIso8601String(),
      };

  String get statusSuhu {
    if (suhu < 25) return 'Dingin';
    if (suhu <= 32) return 'Normal';
    return 'Panas';
  }

  String get statusKelembaban {
    if (kelembaban < 50) return 'Kering';
    if (kelembaban <= 80) return 'Normal';
    return 'Lembab';
  }

  bool get isNormal => statusSuhu == 'Normal' && statusKelembaban == 'Normal';
}

class FeedingSchedule {
  final String id;
  String nama;
  String waktu; // Format HH:mm
  double jumlahPakan; // dalam gram
  bool isActive;

  FeedingSchedule({
    required this.id,
    required this.nama,
    required this.waktu,
    required this.jumlahPakan,
    this.isActive = true,
  });

  factory FeedingSchedule.fromJson(Map<String, dynamic> json) {
    return FeedingSchedule(
      id: json['id'],
      nama: json['nama'],
      waktu: json['waktu'],
      jumlahPakan: (json['jumlah_pakan'] as num).toDouble(),
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'waktu': waktu,
        'jumlah_pakan': jumlahPakan,
        'is_active': isActive,
      };
}

class FeedingHistory {
  final String id;
  final String scheduleId;
  final String scheduleName;
  final double jumlah;
  final String status;
  final DateTime waktu;
  final bool isManual;

  FeedingHistory({
    required this.id,
    required this.scheduleId,
    required this.scheduleName,
    required this.jumlah,
    required this.status,
    required this.waktu,
    this.isManual = false,
  });
}

class TemperatureHistory {
  final String kandang;
  final double suhu;
  final double kelembaban;
  final DateTime waktu;
  final String aksi;

  TemperatureHistory({
    required this.kandang,
    required this.suhu,
    required this.kelembaban,
    required this.waktu,
    required this.aksi,
  });
}

class AppNotification {
  final String id;
  final String pesan;
  final String tipe; // 'pakan' | 'suhu' | 'info'
  final DateTime waktu;
  bool isRead;

  AppNotification({
    required this.id,
    required this.pesan,
    required this.tipe,
    required this.waktu,
    this.isRead = false,
  });
}

enum FeedStatus { penuh, setengah, habis }

extension FeedStatusExt on FeedStatus {
  String get label {
    switch (this) {
      case FeedStatus.penuh:
        return 'Penuh';
      case FeedStatus.setengah:
        return 'Setengah';
      case FeedStatus.habis:
        return 'Habis';
    }
  }

  double get percentage {
    switch (this) {
      case FeedStatus.penuh:
        return 1.0;
      case FeedStatus.setengah:
        return 0.5;
      case FeedStatus.habis:
        return 0.0;
    }
  }
}
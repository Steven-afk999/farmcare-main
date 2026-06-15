import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  // ── Sensor data ──────────────────────────────────────────
  SensorData _latestSensor = SensorData(
    suhu: 28.5,
    kelembaban: 65.0,
    waktu: DateTime.now(),
  );
  List<SensorData> _sensorHistory = [];

  // ── Feed ──────────────────────────────────────────────────
  FeedStatus _feedStatus = FeedStatus.penuh;
  double _feedPercentage = 0.85;
  double _takaran = 30.0; // gram

  // ── Schedules ─────────────────────────────────────────────
  List<FeedingSchedule> _schedules = [
    FeedingSchedule(
        id: '1', nama: 'Pakan Pagi', waktu: '06:00', jumlahPakan: 30),
    FeedingSchedule(
        id: '2', nama: 'Pakan Siang', waktu: '13:00', jumlahPakan: 50),
    FeedingSchedule(
        id: '3', nama: 'Pakan Sore', waktu: '17:00', jumlahPakan: 30),
  ];

  // ── History ───────────────────────────────────────────────
  List<FeedingHistory> _feedingHistory = [];
  List<TemperatureHistory> _tempHistory = [];

  // ── Notifications ─────────────────────────────────────────
  List<AppNotification> _notifications = [];

  // ── Actuator state ────────────────────────────────────────
  bool _lampuActive = false;
  bool _mistNozzleActive = false;

  // ── IoT connected ─────────────────────────────────────────
  bool _iotConnected = true;

  Timer? _simulationTimer;

  AppState() {
    _initDummyHistory();
    _startSimulation();
  }

  // ── Getters ───────────────────────────────────────────────
  SensorData get latestSensor => _latestSensor;
  List<SensorData> get sensorHistory => _sensorHistory;
  FeedStatus get feedStatus => _feedStatus;
  double get feedPercentage => _feedPercentage;
  double get takaran => _takaran;
  List<FeedingSchedule> get schedules => _schedules;
  List<FeedingHistory> get feedingHistory => _feedingHistory;
  List<TemperatureHistory> get tempHistory => _tempHistory;
  List<AppNotification> get notifications => _notifications;
  bool get lampuActive => _lampuActive;
  bool get mistNozzleActive => _mistNozzleActive;
  bool get iotConnected => _iotConnected;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // ── Init dummy history ────────────────────────────────────
  void _initDummyHistory() {
    final rand = Random();
    final now = DateTime.now();

    for (int i = 23; i >= 0; i--) {
      _sensorHistory.add(SensorData(
        suhu: 26.0 + rand.nextDouble() * 8,
        kelembaban: 55.0 + rand.nextDouble() * 30,
        waktu: now.subtract(Duration(hours: i)),
      ));
    }

    _feedingHistory = [
      FeedingHistory(
        id: 'h1',
        scheduleId: '1',
        scheduleName: 'Pakan Pagi',
        jumlah: 30,
        status: 'Sudah Diberikan',
        waktu: now.subtract(const Duration(hours: 4)),
      ),
      FeedingHistory(
        id: 'h2',
        scheduleId: '2',
        scheduleName: 'Pakan Siang',
        jumlah: 50,
        status: 'Sudah Diberikan',
        waktu: now.subtract(const Duration(hours: 1)),
      ),
    ];

    _tempHistory = [
      TemperatureHistory(
        kandang: 'Kandang Utama',
        suhu: 33.0,
        kelembaban: 70,
        waktu: now.subtract(const Duration(hours: 2)),
        aksi: 'Mist Nozzle Aktif',
      ),
      TemperatureHistory(
        kandang: 'Kandang Utama',
        suhu: 24.0,
        kelembaban: 40,
        waktu: now.subtract(const Duration(hours: 5)),
        aksi: 'Lampu Pemanas Aktif',
      ),
    ];

    _notifications = [
      AppNotification(
        id: 'n1',
        pesan: 'Suhu kandang 33°C – Turunkan suhu kandang Anda',
        tipe: 'suhu',
        waktu: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'n2',
        pesan: 'Pakan ayam Anda habis – Segera isi tempat pakan',
        tipe: 'pakan',
        waktu: now.subtract(const Duration(hours: 6)),
        isRead: true,
      ),
    ];
  }

  // ── Simulation ────────────────────────────────────────────
  void _startSimulation() {
    _simulationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final rand = Random();
      final newSuhu = _latestSensor.suhu + (rand.nextDouble() - 0.5) * 1.5;
      final newKelembaban =
          _latestSensor.kelembaban + (rand.nextDouble() - 0.5) * 2;

      _latestSensor = SensorData(
        suhu: newSuhu.clamp(20.0, 40.0),
        kelembaban: newKelembaban.clamp(30.0, 95.0),
        waktu: DateTime.now(),
      );

      _sensorHistory.add(_latestSensor);
      if (_sensorHistory.length > 50) _sensorHistory.removeAt(0);

      _autoControlActuators();
      notifyListeners();
    });
  }

  void _autoControlActuators() {
    if (_latestSensor.suhu < 25) {
      if (!_lampuActive) {
        _lampuActive = true;
        _addNotification(
          'Suhu kandang ${_latestSensor.suhu.toStringAsFixed(1)}°C – Lampu pemanas diaktifkan',
          'suhu',
        );
        _addTempHistory('Lampu Pemanas Aktif');
      }
      _mistNozzleActive = false;
    } else if (_latestSensor.suhu > 32) {
      if (!_mistNozzleActive) {
        _mistNozzleActive = true;
        _addNotification(
          'Suhu kandang ${_latestSensor.suhu.toStringAsFixed(1)}°C – Mist nozzle diaktifkan',
          'suhu',
        );
        _addTempHistory('Mist Nozzle Aktif');
      }
      _lampuActive = false;
    } else {
      _lampuActive = false;
      _mistNozzleActive = false;
    }
  }

  void _addNotification(String pesan, String tipe) {
    _notifications.insert(
      0,
      AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        pesan: pesan,
        tipe: tipe,
        waktu: DateTime.now(),
      ),
    );
    if (_notifications.length > 20) _notifications.removeLast();
  }

  void _addTempHistory(String aksi) {
    _tempHistory.insert(
      0,
      TemperatureHistory(
        kandang: 'Kandang Utama',
        suhu: _latestSensor.suhu,
        kelembaban: _latestSensor.kelembaban,
        waktu: DateTime.now(),
        aksi: aksi,
      ),
    );
  }

  // ── Public methods ────────────────────────────────────────

  void toggleLampu(bool value) {
    _lampuActive = value;
    if (value) {
      _addTempHistory('Lampu Pemanas Aktif (Manual)');
      _mistNozzleActive = false;
    } else {
      _addTempHistory('Lampu Pemanas Mati (Manual)');
    }
    notifyListeners();
  }

  void toggleMistNozzle(bool value) {
    _mistNozzleActive = value;
    if (value) {
      _addTempHistory('Mist Nozzle Aktif (Manual)');
      _lampuActive = false;
    } else {
      _addTempHistory('Mist Nozzle Mati (Manual)');
    }
    notifyListeners();
  }

  void berikanPakanManual() {
    if (_feedPercentage <= 0.05) {
      _addNotification('Pakan habis! Tidak dapat memberikan pakan.', 'pakan');
      notifyListeners();
      return;
    }
    _feedPercentage = (_feedPercentage - 0.05).clamp(0.0, 1.0);
    _updateFeedStatus();

    _feedingHistory.insert(
      0,
      FeedingHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        scheduleId: 'manual',
        scheduleName: 'Manual',
        jumlah: _takaran,
        status: 'Sudah Diberikan',
        waktu: DateTime.now(),
        isManual: true,
      ),
    );

    if (_feedPercentage < 0.2) {
      _addNotification(
          'Stok pakan hampir habis! Segera isi tempat pakan.', 'pakan');
    }
    notifyListeners();
  }

  void setTakaran(double value) {
    _takaran = value;
    notifyListeners();
  }

  void _updateFeedStatus() {
    if (_feedPercentage > 0.6) {
      _feedStatus = FeedStatus.penuh;
    } else if (_feedPercentage > 0.2) {
      _feedStatus = FeedStatus.setengah;
    } else {
      _feedStatus = FeedStatus.habis;
      if (_feedPercentage <= 0) {
        _addNotification('Pakan ayam Anda habis! Segera isi tempat pakan.', 'pakan');
      }
    }
  }

  void addSchedule(FeedingSchedule schedule) {
    _schedules.add(schedule);
    notifyListeners();
  }

  void updateSchedule(FeedingSchedule schedule) {
    final idx = _schedules.indexWhere((s) => s.id == schedule.id);
    if (idx != -1) _schedules[idx] = schedule;
    notifyListeners();
  }

  void removeSchedule(String id) {
    _schedules.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void toggleSchedule(String id, bool value) {
    final idx = _schedules.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _schedules[idx].isActive = value;
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }

  void refillFeed() {
    _feedPercentage = 1.0;
    _feedStatus = FeedStatus.penuh;
    _addNotification('Pakan telah diisi ulang.', 'info');
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
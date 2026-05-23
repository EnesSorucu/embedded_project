import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sensor_data.dart';

class DashboardNotifier extends Notifier<SensorData> {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  StreamSubscription? _subscription;

  @override
  SensorData build() {
    // Uygulama kapanınca stream'i durdurmak için ref.onDispose kullanılabilir
    ref.onDispose(() => _subscription?.cancel());

    // Firebase'i dinlemeye başla
    _initFirebaseListener();

    return SensorData.initial();
  }

  void _initFirebaseListener() {
    _subscription = _db.ref('sensor_data').onValue.listen((event) async {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        state = SensorData.fromMap(data);
      }
    });
  }

  // Röle durumunu Firebase'e gönder
  Future<void> toggleRelay(int index) async {
    List<bool> newRelays = List.from(state.relays);
    newRelays[index] = !newRelays[index];

    // Sadece yerel state'i değil, Firebase'i de güncelle
    // Donanım (ESP) röle durumunu relayAutoModes altından okuduğu için oraya yazıyoruz.
    await _db.ref('sensor_data/relayAutoModes/$index').set(newRelays[index]);
  }
}

final dashboardProvider = NotifierProvider<DashboardNotifier, SensorData>(() {
  return DashboardNotifier();
});

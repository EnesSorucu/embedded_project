class SystemAlert {
  final String title;
  final String message;
  final String action;
  final bool isCritical;

  SystemAlert({
    required this.title,
    required this.message,
    required this.action,
    this.isCritical = false,
  });
}

class SensorData {
  final double temperature;
  final double humidity;
  final double pressure;
  final int lightIntensity;
  final List<bool> relays;
  final List<bool> relayAutoModes;
  final List<String> relayNames;
  final bool isGlobalAutoMode;
  final DateTime lastUpdate;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.pressure,
    required this.lightIntensity,
    required this.relays,
    required this.relayAutoModes,
    required this.relayNames,
    required this.isGlobalAutoMode,
    required this.lastUpdate,
  });

  bool get isTempCritical => temperature >= 35 || temperature <= 5;
  bool get isHumCritical => humidity <= 20 || humidity >= 90;
  bool get isPressureCritical => pressure <= 990;
  bool get isLightCritical => lightIntensity <= 100;

  List<SystemAlert> get activeAlerts {
    List<SystemAlert> alerts = [];
    
    // Sıcaklık Uyarıları
    if (temperature >= 35) {
      alerts.add(SystemAlert(
        title: "Kritik Yüksek Sıcaklık",
        message: "Sıcaklık 35°C'yi aştı. Bitkilerde ısı stresi başlar, stomalar kapanır ve fotosentez durur. Yapraklarda yanıklar ve verim kaybı oluşabilir.",
        action: "Aksiyon: Havalandırmayı ve Soğutma Fanı'nı tam kapasite açın. Terleme arttığı için Su Pompası ile toprağı sulayın.",
        isCritical: true,
      ));
    } else if (temperature >= 30) {
      alerts.add(SystemAlert(
        title: "Yüksek Sıcaklık Uyarı",
        message: "Sıcaklık ${temperature.toStringAsFixed(1)}°C seviyesinde. Optimum (18-24°C) aralığının üstünde olduğu için bitki gelişimi yavaşlayabilir.",
        action: "Aksiyon: Serada hava sirkülasyonu sağlamak için Havalandırmayı veya Soğutma Fanı'nı açmayı değerlendirin.",
        isCritical: false,
      ));
    } else if (temperature <= 5) {
      alerts.add(SystemAlert(
        title: "Kritik Don Tehlikesi",
        message: "Sıcaklık ${temperature.toStringAsFixed(1)}°C. Bitki hücre özsuyu donabilir, kalıcı doku hasarı ve ani bitki ölümleri gerçekleşebilir.",
        action: "Aksiyon: Isıtıcı Soba'yı acilen devreye alın. Isı kaybını önlemek için Havalandırmaların tamamen kapalı olduğundan emin olun.",
        isCritical: true,
      ));
    } else if (temperature <= 12) {
      alerts.add(SystemAlert(
        title: "Düşük Sıcaklık Uyarı",
        message: "Sıcaklık ${temperature.toStringAsFixed(1)}°C'ye düştü. Kök gelişimi, su ve besin alımı (özellikle Fosfor) yavaşlar.",
        action: "Aksiyon: Isıtıcı Soba'yı düşük seviyede çalıştırarak sıcaklığı optimum aralığa (18°C+) çekin.",
        isCritical: false,
      ));
    }

    // Nem Uyarıları
    if (humidity <= 20) {
      alerts.add(SystemAlert(
        title: "Kritik Kuruluk",
        message: "Bağıl nem %${humidity.toStringAsFixed(1)} seviyesine indi. Aşırı terleme sebebiyle bitki solgunluğa (wilting) girer ve kurumaya başlar.",
        action: "Aksiyon: Su Pompası'nı acilen devreye alarak kök bölgesini sulayın. Mümkünse ortamı nemlendirin.",
        isCritical: true,
      ));
    } else if (humidity <= 35) {
      alerts.add(SystemAlert(
        title: "Düşük Nem Uyarı",
        message: "Nem azalıyor (%${humidity.toStringAsFixed(1)}). Toprak kurumaya başlamış olabilir, bitki strese girebilir.",
        action: "Aksiyon: Su Pompası'nı çalıştırarak toprağın nem dengesini yeniden sağlayın.",
        isCritical: false,
      ));
    } else if (humidity >= 90) {
      alerts.add(SystemAlert(
        title: "Kritik Yüksek Nem",
        message: "Bağıl nem %${humidity.toStringAsFixed(1)}. Terleme durduğu için kalsiyum alınamaz. Botrytis (Kurşuni Küf) ve diğer mantari hastalıklar hızla yayılır!",
        action: "Aksiyon: Havalandırmayı acilen maksimum seviyede açın. Bağıl nemi düşürmek için Isıtıcı Soba'yı kısa süreli çalıştırıp içeriyi havalandırın.",
        isCritical: true,
      ));
    } else if (humidity >= 80) {
      alerts.add(SystemAlert(
        title: "Yüksek Nem Uyarı",
        message: "Nem sınırın üstünde (%${humidity.toStringAsFixed(1)}). Sera içinde durgun ve ıslak hava birikiyor, hastalık riski artıyor.",
        action: "Aksiyon: Havalandırmayı açarak içerideki durgun ve nemli havayı dışarı atın.",
        isCritical: false,
      ));
    }
    
    // Basınç Uyarıları
    if (pressure <= 990) {
      alerts.add(SystemAlert(
        title: "Fırtına / Şiddetli Rüzgar Uyarı",
        message: "Alçak basınç sistemi yaklaşıyor (${pressure.toStringAsFixed(1)} hPa). Şiddetli fırtına seranın yapısal bütünlüğüne zarar verebilir.",
        action: "Aksiyon: Tüm Havalandırma kapaklarını sıkıca kapatın. Seranın mekanik güvenliğini kontrol edin.",
        isCritical: true,
      ));
    } else if (pressure <= 1000) {
      alerts.add(SystemAlert(
        title: "Düşük Basınç / Yağış Uyarı",
        message: "Yağışlı ve kapalı bir hava kütlesi bekleniyor (${pressure.toStringAsFixed(1)} hPa).",
        action: "Aksiyon: Doğal güneş ışığı azalacağı için fotosentezi desteklemek adına Sera Işığı'nı açmaya hazırlıklı olun.",
        isCritical: false,
      ));
    } else if (pressure >= 1020) {
      alerts.add(SystemAlert(
        title: "Yüksek Basınç / Açık Hava",
        message: "Yüksek basınç (${pressure.toStringAsFixed(1)} hPa) açık ve kuru bir havaya işaret eder.",
        action: "Aksiyon: Gece ani sıcaklık düşüşüne (Ayaz) karşı Isıtıcıyı, gündüz kurumaya karşı Su Pompası'nı hazır tutun.",
        isCritical: false,
      ));
    }
    
    // Işık (LDR) Uyarıları (0 - 1024)
    if (lightIntensity <= 100) {
      alerts.add(SystemAlert(
        title: "Kritik Karanlık",
        message: "Işık seviyesi (LDR: $lightIntensity) fotosentez eşiğinin çok altında. Gelişim tamamen durur.",
        action: "Aksiyon: Gelişimin durmaması için Sera Işığı'nı acilen açarak yapay aydınlatma sağlayın.",
        isCritical: true,
      ));
    } else if (lightIntensity <= 300) {
      alerts.add(SystemAlert(
        title: "Düşük Işık / Etiyolasyon Riski",
        message: "Işık yetersiz (LDR: $lightIntensity). Bitki güneşe ulaşmak için ince ve zayıf sürgünler (etiyolasyon) verebilir.",
        action: "Aksiyon: Sera Işığı'nı açarak günlük gerekli ışıklanma süresini tamamlayın.",
        isCritical: false,
      ));
    } else if (lightIntensity >= 950) {
      alerts.add(SystemAlert(
        title: "Aşırı Işık / UV Stresi",
        message: "Güneş ışığı aşırı yoğun (LDR: $lightIntensity). Klorofil parçalanması ve yaprak yanıkları yaşanabilir.",
        action: "Aksiyon: Seranın üzerine gölgeleme perdesi çekin. Ortamı serinletmek için Havalandırma veya Soğutma Fanı'nı açın.",
        isCritical: false,
      ));
    }
    
    return alerts;
  }

  // Firebase'den gelen listeleri güvenli bir şekilde 8 elemanlı bool listesine çevirmek için
  static List<bool> _parseBoolList(dynamic data) {
    List<bool> result = List.generate(8, (_) => false);
    if (data is List) {
      for (int i = 0; i < data.length && i < 8; i++) {
        if (data[i] == true) result[i] = true;
      }
    } else if (data is Map) {
      data.forEach((key, value) {
        int? idx = int.tryParse(key.toString());
        if (idx != null && idx >= 0 && idx < 8) {
          if (value == true) result[idx] = true;
        }
      });
    }
    return result;
  }

  // Firebase'den gelen veriyi modele çevirmek için
  factory SensorData.fromMap(Map<dynamic, dynamic> map) {
    return SensorData(
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      humidity: (map['humidity'] ?? 0.0).toDouble(),
      pressure: (map['pressure'] ?? 0.0).toDouble(),
      lightIntensity: (map['light'] ?? map['lightIntensity'] ?? 0).toInt(),
      relays: _parseBoolList(map['relayAutoModes'] ?? map['relays']),
      relayAutoModes: List.generate(8, (_) => false), // Artık kullanılmıyor, UI çökmemesi için boş liste
      relayNames: ["Su Pompası", "Soğutma Fanı", "Isıtıcı Soba", "Sera Işığı", "Havalandırma", "Gübreleme", "İlaçlama", "Yedek"],
      isGlobalAutoMode: false,
      lastUpdate: DateTime.now(), // Genellikle server timestamp kullanılır
    );
  }

  factory SensorData.initial() {
    return SensorData(
      temperature: 0.0,
      humidity: 0.0,
      pressure: 0.0,
      lightIntensity: 0,
      relays: List.generate(8, (index) => false),
      relayAutoModes: List.generate(8, (index) => false),
      relayNames: ["Su Pompası", "Soğutma Fanı", "Isıtıcı Soba", "Sera Işığı", "Havalandırma", "Gübreleme", "İlaçlama", "Yedek"],
      isGlobalAutoMode: false,
      lastUpdate: DateTime.now(),
    );
  }

  SensorData copyWith({
    double? temperature,
    double? humidity,
    double? pressure,
    int? lightIntensity,
    List<bool>? relays,
    List<bool>? relayAutoModes,
    List<String>? relayNames,
    bool? isGlobalAutoMode,
    DateTime? lastUpdate,
  }) {
    return SensorData(
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      pressure: pressure ?? this.pressure,
      lightIntensity: lightIntensity ?? this.lightIntensity,
      relays: relays ?? this.relays,
      relayAutoModes: relayAutoModes ?? this.relayAutoModes,
      relayNames: relayNames ?? this.relayNames,
      isGlobalAutoMode: isGlobalAutoMode ?? this.isGlobalAutoMode,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}

# 🌾 Akıllı Tarım İzleme ve Uzaktan Kontrol Sistemi

Bu proje, internet erişiminin kısıtlı olduğu geniş tarım arazilerinde çevresel verilerin toplanması, LoRa teknolojisi ile uzak mesafelere iletilmesi ve bir mobil uygulama üzerinden izlenip yönetilmesini sağlayan uçtan uca bir IoT çözümüdür.

---

## 🚀 Proje Mimarisi

Sistem, "Saha" ve "Merkez" olmak üzere iki ana birimden oluşur:

### 1. Saha Birimi (Tarladaki Nöbetçi)
İnternet bağlantısının olmadığı noktada sensör verilerini toplar ve telsiz sinyali olarak gönderir.
* [cite_start]**Kontrolcü:** **Arduino Nano**[cite: 2].
* [cite_start]**Haberleşme:** **Ra-02 433MHz LoRaWAN Modülü**[cite: 13].
* **Çevresel Sensörler:**
    * [cite_start]**BME280:** Sıcaklık, Nem ve Basınç ölçümü[cite: 12].
    * [cite_start]**LDR:** Gün ışığı şiddeti takibi[cite: 3].
* [cite_start]**Zamanlama:** **DS3231 Hassas RTC** (Veri zaman damgası için)[cite: 12].
* [cite_start]**Güvenlik:** **8 Kanal Lojik Gerilim Seviyesi Dönüştürücü** (5V-3.3V koruması)[cite: 13].
* [cite_start]**Kontrol Birimi:** **8'li 5V Röle Kartı** (Su motoru ve lamba yönetimi)[cite: 14].

### 2. Merkez Birimi (Evdeki Köprü)
Tarladan gelen veriyi yakalayarak internet dünyasına (Bulut/Mobil Uygulama) aktarır.
* [cite_start]**Kontrolcü:** **NodeMCU (ESP8266)** - Dahili Wi-Fi desteği ile[cite: 8].
* [cite_start]**Haberleşme:** İkinci bir **Ra-02 433MHz LoRa Modülü**[cite: 13].

---

## 🛠️ Teknik İşleyiş

1.  **Veri Paketleme:** Saha birimindeki Arduino Nano, sensörlerden gelen analog ve dijital verileri RTC'den aldığı zaman bilgisiyle birleştirir.
2.  **LoRa İletimi:** Veriler, Ra-02 modülü aracılığıyla 433MHz frekans bandında, yüksek engelleri aşabilen uzun menzilli telsiz dalgaları olarak yayınlanır.
3.  **Gateway (Ağ Geçidi):** Evdeki NodeMCU, gelen telsiz paketlerini çözer ve Wi-Fi üzerinden belirlenen bulut sunucusuna iletir.
4.  **Görselleştirme:** Mobil uygulama, buluttaki verileri çekerek kullanıcıya grafiksel bir dashboard sunar ve kullanıcıdan gelen komutları tarlaya geri gönderir.

---

## 📦 Temel Donanım Listesi

| Malzeme | Sayfa No | Görevi |
| :--- | :---: | :--- |
| [cite_start]Arduino Nano Clon [cite: 2] | 1 | Saha Birimi Ana İşlemcisi |
| [cite_start]NodeMCU ESP8266 [cite: 8] | 2 | Wi-Fi ve Bulut Entegrasyonu |
| [cite_start]Ra-02 LoRa Modülü [cite: 13] | 4 | Uzun Mesafe Kablosuz Haberleşme |
| [cite_start]BME280 Sensörü [cite: 12] | 3 | Hava Durumu Analizi |
| [cite_start]8'li 5V Röle Kartı [cite: 14] | 5 | Fiziksel Sistem Kontrolü |
| [cite_start]Unit UT33D+ Multimetre [cite: 13] | 4 | Devre Test ve Hata Ayıklama |
| [cite_start]Jumper Kablo Setleri [cite: 14, 15] | 5, 6 | Birimler Arası Fiziksel Bağlantı |
| [cite_start]Breadboard Büyük Boy [cite: 3] | 2 | Devre Kurulum ve Prototipleme |

---

> **Not:** Sistem, düşük güç tüketimi (Low Power) odaklı tasarlandığı için saha birimi uygun bir batarya grubuyla uzun süre otonom çalışabilmektedir. [cite_start]Tüm hassas komponentler Lojik Seviye Dönüştürücü [cite: 13] ile yüksek voltaj riskine karşı korunmuştur.
#include <ESP8266WiFi.h>
#include <FirebaseESP8266.h>
#include <Wire.h>
#include <Adafruit_Sensor.h>
#include <Adafruit_BME280.h>
#include <RTClib.h>

// ===== Sizin Entegre Ettiğiniz Bilgiler =====
#define WIFI_SSID ""
#define WIFI_PASSWORD ""
#define FIREBASE_HOST ""
#define FIREBASE_AUTH ""

// Pin Tanımlamaları
const int pompaPin = D5; // Kırmızı LED D5 pininde
const int ldrPin = A0;   // LDR Sinyal bacağı KESİNLİKLE A0 pininde olmalı!

// Sensör Nesneleri
Adafruit_BME280 bme; 
RTC_DS3231 rtc;

// Firebase Bağlantı Nesneleri
FirebaseData firebaseData;
FirebaseConfig config;
FirebaseAuth auth;

void setup() {
  Serial.begin(115200);
  delay(2000);
  Serial.println("\n--- GÜNCEL SİSTEM BAŞLIYOR (LDR + LED + Sensörler) ---");

  // Pin modları
  pinMode(pompaPin, OUTPUT);
  digitalWrite(pompaPin, LOW); 

  // I2C Haberleşmesini Başlat
  Wire.begin();

  // BME280 Kontrolü
  if (!bme.begin(0x76)) { 
    Serial.println("UYARI: BME280 sensörü bulunamadı!");
  }

  // Saat Modülü Kontrolü
  if (!rtc.begin()) {
    Serial.println("UYARI: Saat modülü bulunamadı!");
  }
  
  if (rtc.lostPower()) {
    rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
  }

  // Wi-Fi Bağlantısı
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("Telefona bağlanılıyor");
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("\nBAŞARILI: İnternete bağlanıldı!");

  // Firebase Kurulumu
  config.host = FIREBASE_HOST;
  config.signer.tokens.legacy_token = FIREBASE_AUTH;
  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
  Serial.println("BAŞARILI: Firebase hattı aktif.");
}

void loop() {
  // 1. Sensörlerden ve LDR'den Verileri Oku
  float sicaklik = bme.readTemperature();
  float nem = bme.readHumidity();
  float basinc = bme.readPressure() / 100.0F; 
  
  // LDR'den ışık değerini A0 üzerinden okuyoruz (0 - 1023 arası)
  int ldrDegeri = analogRead(ldrPin); 
  
  // Gerçek Zamanı Oku
  DateTime simdi = rtc.now();
  String zamanDamgasi = String(simdi.day()) + "/" + String(simdi.month()) + "/" + String(simdi.year()) + 
                        " " + String(simdi.hour()) + ":" + String(simdi.minute()) + ":" + String(simdi.second());

  // 2. Seri Port Ekranına Yazdır
  Serial.println("\n--- OKUNAN ANLIK VERİLER ---");
  Serial.print("Sıcaklık: "); Serial.print(sicaklik); Serial.println(" *C");
  Serial.print("Nem: %"); Serial.println(nem);
  Serial.print("Işık Şiddeti (LDR): "); Serial.println(ldrDegeri); // LDR'yi buradan takip et!

  // 3. Verileri Firebase'e Gönder ve Komut Al
  if (WiFi.status() == WL_CONNECTED) {
    
    // Verileri senin ekranındaki sensor_data altına gönderiyoruz
    Firebase.setFloat(firebaseData, "/sensor_data/temperature", sicaklik);
    Firebase.setFloat(firebaseData, "/sensor_data/humidity", nem);
    Firebase.setFloat(firebaseData, "/sensor_data/pressure", basinc); 
    Firebase.setInt(firebaseData, "/sensor_data/lightIntensity", ldrDegeri); // Firebase'deki lightIntensity güncellenecek
    Firebase.setString(firebaseData, "/sensor_data/lastUpdate", zamanDamgasi); 
    Serial.println("DURUM: LDR ve Sensör verileri Firebase'e gönderildi!");

    // === relayAutoModes/0 Klasörüne Göre LED Kontrolü ===
    if (Firebase.getBool(firebaseData, "/sensor_data/relayAutoModes/0")) {
      if (firebaseData.dataType() == "boolean") {
        bool otomatikModDurumu = firebaseData.boolData();
        
        if (otomatikModDurumu == true) {
          digitalWrite(pompaPin, HIGH); 
          Serial.println("DURUM: relayAutoModes/0 = true -> LED YANDI!");
        } else {
          digitalWrite(pompaPin, LOW);  
          Serial.println("DURUM: relayAutoModes/0 = false -> LED SÖNDÜ!");
        }
      }
    } else {
      Serial.println("UYARI: Firebase'den relayAutoModes/0 okunamadı!");
    }

  } else {
    Serial.println("HATA: İnternet bağlantısı koptu!");
  }

  delay(4000); 
}
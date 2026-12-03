# AirScope — Pemantau Kualitas Udara (Flutter)

Aplikasi Flutter pemantau kualitas udara (**Air Quality Index / AQI**), konsentrasi polutan, cuaca, tren 24 jam, dan rekomendasi kesehatan berbasis data simulasi lokal (tanpa memerlukan API key).

## Fitur Utama

- **Beranda (Dashboard AQI)**:
  - Radial **AQI Gauge** animasi dengan warna & status dinamis (*Baik*, *Sedang*, *Tidak Sehat (Sensitif)*, *Tidak Sehat*, *Sangat Tidak Sehat*, *Berbahaya*).
  - Ringkasan cuaca (suhu `°C`/`°F`, kelembapan, kecepatan angin, indeks UV).
  - Grafik interaktif **Tren AQI 24 Jam** (ketuk atau geser grafik untuk memeriksa nilai tiap jam).
  - Grid **6 Polutan Utama** (`PM2.5`, `PM10`, `O₃`, `NO₂`, `SO₂`, `CO`) lengkap dengan modal detail sumber & dampak kesehatan.
  - **Rekomendasi Kesehatan** yang menyesuaikan kategori AQI aktif.
  - Simulasi pembaruan sensor (*pull-to-refresh* atau tombol refresh).
- **Lokasi & Perbandingan**:
  - Daftar stasiun kota di Indonesia (Jakarta Pusat, Bandung, Surabaya, Yogyakarta, Denpasar, Medan).
  - Pencarian kota/stasiun, filter favorit, serta fitur **Tambah Kota** simulasi baru.
- **Panduan**:
  - Referensi skala AQI lengkap beserta penjelasan setiap polutan.
- **Pengaturan**:
  - Pengaturan tema (**Sistem**, **Terang**, **Gelap**).
  - Pergantian satuan suhu (`°C` / `°F`).
  - Slider **Ambang Peringatan AQI** dengan banner peringatan otomatis di Beranda.

## Struktur Folder

- `lib/main.dart` — Entry point & navigasi utama (`NavigationBar` + `IndexedStack`).
- `lib/theme/app_theme.dart` — Konfigurasi tema Material 3 terang & gelap.
- `lib/models/air_quality_models.dart` — Model data `CityAirQuality`, `Pollutant`, `WeatherInfo`, `AqiLevel`.
- `lib/data/mock_air_data.dart` — Dataset simulasi 6 kota Indonesia & generator rekomendasi kesehatan.
- `lib/state/air_scope_controller.dart` — State management dengan `ChangeNotifier`.
- `lib/widgets/` — Widget custom `AqiGauge`, `HourlyTrendChart`, dan `PollutantCard`.
- `lib/screens/` — Halaman `DashboardScreen`, `LocationsScreen`, `GuideScreen`, dan `SettingsScreen`.
- `test/widget_test.dart` — Unit test & widget test.

## Cara Menjalankan

> Catatan: Pastikan Flutter SDK sudah terpasang di perangkat Anda. Jika folder platform (`android/`, `ios/`, `web/`, `windows/`) belum tersedia, jalankan `flutter create .` terlebih dahulu di direktori proyek ini.

```bash
flutter create .
flutter pub get
flutter test
flutter run
```

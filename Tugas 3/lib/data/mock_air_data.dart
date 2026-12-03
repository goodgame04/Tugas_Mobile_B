import 'dart:math';

import 'package:flutter/material.dart';

import '../models/air_quality_models.dart';

class MockAirData {
  static List<Pollutant> buildPollutants({
    required double pm25,
    required double pm10,
    required double o3,
    required double no2,
    required double so2,
    required double co,
  }) {
    return [
      Pollutant(
        code: 'PM2.5',
        name: 'Partikulat Halus 2.5 µm',
        value: pm25,
        unit: 'µg/m³',
        safeLimit: 35.4,
        description:
            'Partikel mikroskopis berdiameter kurang dari 2,5 mikrometer yang mampu menembus jauh ke dalam paru-paru dan aliran darah.',
        sources: 'Emisi kendaraan bermotor, pembakaran biomassa, PLTU, dan debu industri.',
        healthImpact:
            'Dapat memicu iritasi saluran napas, asma, serta meningkatkan risiko gangguan kardiovaskular.',
      ),
      Pollutant(
        code: 'PM10',
        name: 'Partikulat Kasar 10 µm',
        value: pm10,
        unit: 'µg/m³',
        safeLimit: 54.0,
        description:
            'Partikel debu dan serbuk halus berdiameter hingga 10 mikrometer yang mudah terhirup ke saluran pernapasan atas.',
        sources: 'Debu jalan raya, aktivitas konstruksi, pembakaran terbuka, dan serbuk sari.',
        healthImpact:
            'Menyebabkan iritasi hidung, tenggorokan, mata pedih, dan memperburuk alergi pernapasan.',
      ),
      Pollutant(
        code: 'O₃',
        name: 'Ozon Permukaan',
        value: o3,
        unit: 'ppb',
        safeLimit: 70.0,
        description:
            'Gas reaktif yang terbentuk di permukaan bumi akibat reaksi sinar matahari dengan polutan NOx dan VOC.',
        sources: 'Reaksi fotokimia asap kendaraan dan uap pelarut industri di bawah terik matahari.',
        healthImpact:
            'Dapat menurunkan fungsi paru-paru, memicu nyeri dada, dan mengiritasi jaringan pernapasan.',
      ),
      Pollutant(
        code: 'NO₂',
        name: 'Nitrogen Dioksida',
        value: no2,
        unit: 'ppb',
        safeLimit: 53.0,
        description:
            'Gas berwarna cokelat kemerahan berbau tajam yang menjadi indikator utama kepadatan lalu lintas.',
        sources: 'Pembakaran bahan bakar fosil pada kendaraan, generator, dan pembangkit listrik.',
        healthImpact:
            'Meningkatkan peradangan saluran napas dan menurunkan daya tahan paru terhadap infeksi.',
      ),
      Pollutant(
        code: 'SO₂',
        name: 'Sulfur Dioksida',
        value: so2,
        unit: 'ppb',
        safeLimit: 35.0,
        description:
            'Gas tidak berwarna dengan bau menyengat yang berasal dari pembakaran bahan bakar mengandung belerang.',
        sources: 'Industri peleburan logam, pembangkit listrik berbahan bakar batu bara, dan aktivitas vulkanik.',
        healthImpact:
            'Memicu penyempitan saluran bronkus secara cepat, terutama pada penderita asma.',
      ),
      Pollutant(
        code: 'CO',
        name: 'Karbon Monoksida',
        value: co,
        unit: 'ppm',
        safeLimit: 4.4,
        description:
            'Gas beracun tidak berwarna dan tidak berbau akibat pembakaran bahan bakar yang tidak sempurna.',
        sources: 'Knalpot kendaraan di kemacetan, kompor gas tanpa ventilasi, dan kebakaran hutan.',
        healthImpact:
            'Mengurangi kapasitas darah mengikat oksigen, memicu pusing, lelah, dan sesak napas.',
      ),
    ];
  }

  static List<HourlyAqiPoint> buildHourlyTrend(int baseAqi, int seed) {
    final rng = Random(seed);
    final labels = ['00', '03', '06', '09', '12', '15', '18', '21', 'Skrg'];
    final offsets = [-14, -18, -6, 12, 8, 16, 14, -4, 0];

    return List.generate(labels.length, (i) {
      final jitter = i == labels.length - 1 ? 0 : rng.nextInt(11) - 5;
      final val = (baseAqi + offsets[i] + jitter).clamp(12, 320);
      return HourlyAqiPoint(hourLabel: labels[i], aqi: val);
    });
  }

  static List<CityAirQuality> initialCities() {
    final now = DateTime.now();
    return [
      CityAirQuality(
        id: 'jakarta',
        cityName: 'Jakarta Pusat',
        region: 'DKI Jakarta',
        stationName: 'Stasiun Bundaran HI',
        aqi: 128,
        dominantPollutant: 'PM2.5',
        updatedAt: now,
        isFavorite: true,
        weather: const WeatherInfo(
          temperatureC: 31.4,
          humidityPercent: 68,
          windSpeedKmh: 11.2,
          windDirection: 'Barat Laut',
          uvIndex: 7,
          condition: 'Cerah Berawan',
        ),
        pollutants: buildPollutants(
          pm25: 46.2,
          pm10: 68.5,
          o3: 54.0,
          no2: 38.4,
          so2: 14.2,
          co: 1.8,
        ),
        hourlyTrend: buildHourlyTrend(128, 101),
      ),
      CityAirQuality(
        id: 'bandung',
        cityName: 'Bandung',
        region: 'Jawa Barat',
        stationName: 'Stasiun Dago Pakar',
        aqi: 64,
        dominantPollutant: 'PM2.5',
        updatedAt: now,
        isFavorite: true,
        weather: const WeatherInfo(
          temperatureC: 24.8,
          humidityPercent: 76,
          windSpeedKmh: 9.5,
          windDirection: 'Timur',
          uvIndex: 5,
          condition: 'Sejuk Berawan',
        ),
        pollutants: buildPollutants(
          pm25: 18.6,
          pm10: 32.0,
          o3: 41.0,
          no2: 22.5,
          so2: 7.4,
          co: 0.9,
        ),
        hourlyTrend: buildHourlyTrend(64, 202),
      ),
      CityAirQuality(
        id: 'surabaya',
        cityName: 'Surabaya',
        region: 'Jawa Timur',
        stationName: 'Stasiun Tunjungan',
        aqi: 94,
        dominantPollutant: 'PM10',
        updatedAt: now,
        weather: const WeatherInfo(
          temperatureC: 33.1,
          humidityPercent: 61,
          windSpeedKmh: 16.4,
          windDirection: 'Tenggara',
          uvIndex: 8,
          condition: 'Cerah Terik',
        ),
        pollutants: buildPollutants(
          pm25: 31.8,
          pm10: 56.2,
          o3: 58.3,
          no2: 31.0,
          so2: 16.8,
          co: 1.4,
        ),
        hourlyTrend: buildHourlyTrend(94, 303),
      ),
      CityAirQuality(
        id: 'yogyakarta',
        cityName: 'Yogyakarta',
        region: 'DI Yogyakarta',
        stationName: 'Stasiun Malioboro',
        aqi: 44,
        dominantPollutant: 'O₃',
        updatedAt: now,
        isFavorite: true,
        weather: const WeatherInfo(
          temperatureC: 28.2,
          humidityPercent: 72,
          windSpeedKmh: 12.8,
          windDirection: 'Selatan',
          uvIndex: 6,
          condition: 'Cerah',
        ),
        pollutants: buildPollutants(
          pm25: 10.5,
          pm10: 21.4,
          o3: 34.2,
          no2: 14.1,
          so2: 5.2,
          co: 0.6,
        ),
        hourlyTrend: buildHourlyTrend(44, 404),
      ),
      CityAirQuality(
        id: 'denpasar',
        cityName: 'Denpasar',
        region: 'Bali',
        stationName: 'Stasiun Sanur Pesisir',
        aqi: 32,
        dominantPollutant: 'O₃',
        updatedAt: now,
        weather: const WeatherInfo(
          temperatureC: 29.6,
          humidityPercent: 74,
          windSpeedKmh: 19.3,
          windDirection: 'Tenggara',
          uvIndex: 8,
          condition: 'Angin Laut Segar',
        ),
        pollutants: buildPollutants(
          pm25: 7.8,
          pm10: 17.2,
          o3: 28.5,
          no2: 9.4,
          so2: 3.6,
          co: 0.4,
        ),
        hourlyTrend: buildHourlyTrend(32, 505),
      ),
      CityAirQuality(
        id: 'medan',
        cityName: 'Medan',
        region: 'Sumatera Utara',
        stationName: 'Stasiun Lapangan Merdeka',
        aqi: 158,
        dominantPollutant: 'PM2.5',
        updatedAt: now,
        weather: const WeatherInfo(
          temperatureC: 30.7,
          humidityPercent: 79,
          windSpeedKmh: 6.4,
          windDirection: 'Utara',
          uvIndex: 5,
          condition: 'Berkabut Tipis',
        ),
        pollutants: buildPollutants(
          pm25: 68.4,
          pm10: 94.1,
          o3: 61.5,
          no2: 44.0,
          so2: 19.5,
          co: 2.3,
        ),
        hourlyTrend: buildHourlyTrend(158, 606),
      ),
    ];
  }

  static List<HealthRecommendation> recommendationsFor(AqiLevel level) {
    switch (level) {
      case AqiLevel.good:
        return const [
          HealthRecommendation(
            title: 'Olahraga Luar Ruangan',
            detail: 'Waktu terbaik untuk lari pagi, bersepeda, atau aktivitas outdoor tanpa hambatan.',
            icon: Icons.directions_run_rounded,
            accentColor: Color(0xFF10B981),
          ),
          HealthRecommendation(
            title: 'Ventilasi Alami',
            detail: 'Buka jendela rumah dan kantor untuk sirkulasi udara segar alami.',
            icon: Icons.window_rounded,
            accentColor: Color(0xFF0EA5E9),
          ),
          HealthRecommendation(
            title: 'Tanpa Masker Khusus',
            detail: 'Masker polusi tidak diperlukan untuk aktivitas harian normal.',
            icon: Icons.verified_user_rounded,
            accentColor: Color(0xFF10B981),
          ),
        ];
      case AqiLevel.moderate:
        return const [
          HealthRecommendation(
            title: 'Aktivitas Terukur',
            detail: 'Aktivitas luar ruangan tetap aman, namun kurangi intensitas berat bagi yang sangat sensitif.',
            icon: Icons.directions_walk_rounded,
            accentColor: Color(0xFFF59E0B),
          ),
          HealthRecommendation(
            title: 'Kelompok Sensitif',
            detail: 'Penderita asma atau alergi debu sebaiknya membawa obat pereda saat bepergian.',
            icon: Icons.medical_services_outlined,
            accentColor: Color(0xFFF97316),
          ),
          HealthRecommendation(
            title: 'Pantau Jam Padat',
            detail: 'Hindari berolahraga di tepi jalan raya saat jam sibuk pagi dan sore.',
            icon: Icons.schedule_rounded,
            accentColor: Color(0xFF0EA5E9),
          ),
        ];
      case AqiLevel.unhealthySensitive:
        return const [
          HealthRecommendation(
            title: 'Gunakan Masker KN95',
            detail: 'Anak-anak, lansia, dan ibu hamil disarankan memakai masker filtrasi saat keluar rumah.',
            icon: Icons.masks_rounded,
            accentColor: Color(0xFFF97316),
          ),
          HealthRecommendation(
            title: 'Kurangi Aktivitas Luar',
            detail: 'Pindahkan jadwal olahraga intensif ke dalam ruangan atau pusat kebugaran.',
            icon: Icons.fitness_center_rounded,
            accentColor: Color(0xFFF59E0B),
          ),
          HealthRecommendation(
            title: 'Tutup Celah Ruangan',
            detail: 'Tutup jendela saat udara luar terasa berdebu dan nyalakan air purifier bila tersedia.',
            icon: Icons.air_rounded,
            accentColor: Color(0xFF0EA5E9),
          ),
        ];
      case AqiLevel.unhealthy:
      case AqiLevel.veryUnhealthy:
      case AqiLevel.hazardous:
        return const [
          HealthRecommendation(
            title: 'Wajib Masker Filtrasi',
            detail: 'Gunakan masker N95/KN95 yang rapat di wajah setiap kali beraktivitas di luar.',
            icon: Icons.masks_rounded,
            accentColor: Color(0xFFEF4444),
          ),
          HealthRecommendation(
            title: 'Tetap di Dalam Ruangan',
            detail: 'Tunda seluruh aktivitas fisik luar ruangan dan jaga hidrasi tubuh dengan baik.',
            icon: Icons.home_rounded,
            accentColor: Color(0xFFA855F7),
          ),
          HealthRecommendation(
            title: 'Nyalakan Air Purifier',
            detail: 'Tutup rapat pintu dan jendela serta aktifkan penyaring udara HEPA di ruang tidur.',
            icon: Icons.cleaning_services_rounded,
            accentColor: Color(0xFF0EA5E9),
          ),
        ];
    }
  }
}

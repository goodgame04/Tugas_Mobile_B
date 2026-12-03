import 'package:flutter/material.dart';

/// Kategori standar Indeks Kualitas Udara (AQI).
enum AqiLevel {
  good,
  moderate,
  unhealthySensitive,
  unhealthy,
  veryUnhealthy,
  hazardous,
}

extension AqiLevelX on AqiLevel {
  String get label {
    switch (this) {
      case AqiLevel.good:
        return 'Baik';
      case AqiLevel.moderate:
        return 'Sedang';
      case AqiLevel.unhealthySensitive:
        return 'Tidak Sehat (Sensitif)';
      case AqiLevel.unhealthy:
        return 'Tidak Sehat';
      case AqiLevel.veryUnhealthy:
        return 'Sangat Tidak Sehat';
      case AqiLevel.hazardous:
        return 'Berbahaya';
    }
  }

  String get shortLabel {
    switch (this) {
      case AqiLevel.good:
        return 'Baik';
      case AqiLevel.moderate:
        return 'Sedang';
      case AqiLevel.unhealthySensitive:
        return 'Sensitif';
      case AqiLevel.unhealthy:
        return 'Tidak Sehat';
      case AqiLevel.veryUnhealthy:
        return 'Sangat Buruk';
      case AqiLevel.hazardous:
        return 'Berbahaya';
    }
  }

  String get rangeText {
    switch (this) {
      case AqiLevel.good:
        return '0 - 50';
      case AqiLevel.moderate:
        return '51 - 100';
      case AqiLevel.unhealthySensitive:
        return '101 - 150';
      case AqiLevel.unhealthy:
        return '151 - 200';
      case AqiLevel.veryUnhealthy:
        return '201 - 300';
      case AqiLevel.hazardous:
        return '301+';
    }
  }

  String get summary {
    switch (this) {
      case AqiLevel.good:
        return 'Kualitas udara sangat bersih dan ideal untuk semua aktivitas luar ruangan.';
      case AqiLevel.moderate:
        return 'Kualitas udara dapat diterima. Kelompok sangat sensitif sebaiknya membatasi aktivitas berat di luar.';
      case AqiLevel.unhealthySensitive:
        return 'Anak-anak, lansia, dan penderita gangguan pernapasan dapat mulai terdampak.';
      case AqiLevel.unhealthy:
        return 'Setiap orang berisiko mengalami gangguan kesehatan; kelompok sensitif berisiko lebih serius.';
      case AqiLevel.veryUnhealthy:
        return 'Peringatan kesehatan: seluruh populasi berisiko tinggi terdampak kualitas udara buruk.';
      case AqiLevel.hazardous:
        return 'Kondisi darurat kesehatan! Hindari seluruh aktivitas di luar ruangan.';
    }
  }

  Color get color {
    switch (this) {
      case AqiLevel.good:
        return const Color(0xFF10B981);
      case AqiLevel.moderate:
        return const Color(0xFFF59E0B);
      case AqiLevel.unhealthySensitive:
        return const Color(0xFFF97316);
      case AqiLevel.unhealthy:
        return const Color(0xFFEF4444);
      case AqiLevel.veryUnhealthy:
        return const Color(0xFFA855F7);
      case AqiLevel.hazardous:
        return const Color(0xFF991B1B);
    }
  }

  IconData get icon {
    switch (this) {
      case AqiLevel.good:
        return Icons.eco_rounded;
      case AqiLevel.moderate:
        return Icons.air_rounded;
      case AqiLevel.unhealthySensitive:
        return Icons.masks_rounded;
      case AqiLevel.unhealthy:
        return Icons.warning_amber_rounded;
      case AqiLevel.veryUnhealthy:
        return Icons.health_and_safety_rounded;
      case AqiLevel.hazardous:
        return Icons.dangerous_rounded;
    }
  }
}

AqiLevel aqiLevelFromValue(int aqi) {
  if (aqi <= 50) return AqiLevel.good;
  if (aqi <= 100) return AqiLevel.moderate;
  if (aqi <= 150) return AqiLevel.unhealthySensitive;
  if (aqi <= 200) return AqiLevel.unhealthy;
  if (aqi <= 300) return AqiLevel.veryUnhealthy;
  return AqiLevel.hazardous;
}

class Pollutant {
  const Pollutant({
    required this.code,
    required this.name,
    required this.value,
    required this.unit,
    required this.safeLimit,
    required this.description,
    required this.sources,
    required this.healthImpact,
  });

  final String code;
  final String name;
  final double value;
  final String unit;
  final double safeLimit;
  final String description;
  final String sources;
  final String healthImpact;

  double get ratio => (value / safeLimit).clamp(0.0, 2.0);

  Color get statusColor {
    if (value <= safeLimit * 0.5) return const Color(0xFF10B981);
    if (value <= safeLimit) return const Color(0xFFF59E0B);
    if (value <= safeLimit * 1.5) return const Color(0xFFF97316);
    return const Color(0xFFEF4444);
  }

  String get statusLabel {
    if (value <= safeLimit * 0.5) return 'Aman';
    if (value <= safeLimit) return 'Normal';
    if (value <= safeLimit * 1.5) return 'Tinggi';
    return 'Berlebih';
  }

  Pollutant copyWith({double? value}) {
    return Pollutant(
      code: code,
      name: name,
      value: value ?? this.value,
      unit: unit,
      safeLimit: safeLimit,
      description: description,
      sources: sources,
      healthImpact: healthImpact,
    );
  }
}

class HourlyAqiPoint {
  const HourlyAqiPoint({
    required this.hourLabel,
    required this.aqi,
  });

  final String hourLabel;
  final int aqi;
}

class WeatherInfo {
  const WeatherInfo({
    required this.temperatureC,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.windDirection,
    required this.uvIndex,
    required this.condition,
  });

  final double temperatureC;
  final int humidityPercent;
  final double windSpeedKmh;
  final String windDirection;
  final int uvIndex;
  final String condition;

  double temperatureIn(bool useFahrenheit) {
    return useFahrenheit ? (temperatureC * 9 / 5) + 32 : temperatureC;
  }

  WeatherInfo copyWith({
    double? temperatureC,
    int? humidityPercent,
    double? windSpeedKmh,
  }) {
    return WeatherInfo(
      temperatureC: temperatureC ?? this.temperatureC,
      humidityPercent: humidityPercent ?? this.humidityPercent,
      windSpeedKmh: windSpeedKmh ?? this.windSpeedKmh,
      windDirection: windDirection,
      uvIndex: uvIndex,
      condition: condition,
    );
  }
}

class HealthRecommendation {
  const HealthRecommendation({
    required this.title,
    required this.detail,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String detail;
  final IconData icon;
  final Color accentColor;
}

class CityAirQuality {
  const CityAirQuality({
    required this.id,
    required this.cityName,
    required this.region,
    required this.stationName,
    required this.aqi,
    required this.dominantPollutant,
    required this.updatedAt,
    required this.weather,
    required this.pollutants,
    required this.hourlyTrend,
    this.isFavorite = false,
  });

  final String id;
  final String cityName;
  final String region;
  final String stationName;
  final int aqi;
  final String dominantPollutant;
  final DateTime updatedAt;
  final WeatherInfo weather;
  final List<Pollutant> pollutants;
  final List<HourlyAqiPoint> hourlyTrend;
  final bool isFavorite;

  AqiLevel get level => aqiLevelFromValue(aqi);

  CityAirQuality copyWith({
    int? aqi,
    String? dominantPollutant,
    DateTime? updatedAt,
    WeatherInfo? weather,
    List<Pollutant>? pollutants,
    List<HourlyAqiPoint>? hourlyTrend,
    bool? isFavorite,
  }) {
    return CityAirQuality(
      id: id,
      cityName: cityName,
      region: region,
      stationName: stationName,
      aqi: aqi ?? this.aqi,
      dominantPollutant: dominantPollutant ?? this.dominantPollutant,
      updatedAt: updatedAt ?? this.updatedAt,
      weather: weather ?? this.weather,
      pollutants: pollutants ?? this.pollutants,
      hourlyTrend: hourlyTrend ?? this.hourlyTrend,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

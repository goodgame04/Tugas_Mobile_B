import 'dart:math';

import 'package:flutter/material.dart';

import '../data/mock_air_data.dart';
import '../models/air_quality_models.dart';

class AirScopeController extends ChangeNotifier {
  AirScopeController() : _cities = MockAirData.initialCities() {
    _selectedCityId = _cities.first.id;
  }

  final Random _random = Random();
  List<CityAirQuality> _cities;
  late String _selectedCityId;

  ThemeMode _themeMode = ThemeMode.system;
  bool _useFahrenheit = false;
  int _alertThreshold = 100;
  String _searchQuery = '';
  bool _onlyFavorites = false;

  List<CityAirQuality> get cities => List.unmodifiable(_cities);

  CityAirQuality get selectedCity => _cities.firstWhere(
        (c) => c.id == _selectedCityId,
        orElse: () => _cities.first,
      );

  ThemeMode get themeMode => _themeMode;
  bool get useFahrenheit => _useFahrenheit;
  int get alertThreshold => _alertThreshold;
  String get searchQuery => _searchQuery;
  bool get onlyFavorites => _onlyFavorites;

  bool get isSelectedCityAlertActive => selectedCity.aqi >= _alertThreshold;

  List<CityAirQuality> get filteredCities {
    final query = _searchQuery.trim().toLowerCase();
    return _cities.where((city) {
      if (_onlyFavorites && !city.isFavorite) return false;
      if (query.isEmpty) return true;
      return city.cityName.toLowerCase().contains(query) ||
          city.region.toLowerCase().contains(query) ||
          city.stationName.toLowerCase().contains(query);
    }).toList();
  }

  void selectCity(String cityId) {
    if (_selectedCityId == cityId) return;
    _selectedCityId = cityId;
    notifyListeners();
  }

  void toggleFavorite(String cityId) {
    _cities = _cities.map((city) {
      if (city.id != cityId) return city;
      return city.copyWith(isFavorite: !city.isFavorite);
    }).toList();
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setOnlyFavorites(bool value) {
    _onlyFavorites = value;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setUseFahrenheit(bool value) {
    _useFahrenheit = value;
    notifyListeners();
  }

  void setAlertThreshold(int value) {
    _alertThreshold = value.clamp(25, 300);
    notifyListeners();
  }

  /// Mensimulasikan pembaruan data sensor secara real-time.
  Future<void> simulateRefresh({String? targetCityId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final now = DateTime.now();

    _cities = _cities.map((city) {
      if (targetCityId != null && city.id != targetCityId) {
        return city;
      }
      final deltaAqi = _random.nextInt(15) - 7;
      final nextAqi = (city.aqi + deltaAqi).clamp(15, 280);
      final ratio = nextAqi / max(1, city.aqi);

      final updatedPollutants = city.pollutants.map((p) {
        final jitter = 0.94 + (_random.nextDouble() * 0.12);
        final nextVal = double.parse((p.value * ratio * jitter).toStringAsFixed(1));
        return p.copyWith(value: max(0.2, nextVal));
      }).toList();

      final updatedTrend = List<HourlyAqiPoint>.from(city.hourlyTrend);
      if (updatedTrend.isNotEmpty) {
        updatedTrend[updatedTrend.length - 1] = HourlyAqiPoint(
          hourLabel: 'Skrg',
          aqi: nextAqi,
        );
      }

      final tempDelta = (_random.nextDouble() * 0.8) - 0.4;
      final humDelta = _random.nextInt(5) - 2;
      final windDelta = (_random.nextDouble() * 2.0) - 1.0;

      return city.copyWith(
        aqi: nextAqi,
        updatedAt: now,
        pollutants: updatedPollutants,
        hourlyTrend: updatedTrend,
        weather: city.weather.copyWith(
          temperatureC: double.parse(
            (city.weather.temperatureC + tempDelta).clamp(16.0, 39.0).toStringAsFixed(1),
          ),
          humidityPercent: (city.weather.humidityPercent + humDelta).clamp(35, 95),
          windSpeedKmh: double.parse(
            (city.weather.windSpeedKmh + windDelta).clamp(2.0, 35.0).toStringAsFixed(1),
          ),
        ),
      );
    }).toList();

    notifyListeners();
  }

  /// Menambahkan stasiun pemantauan simulasi baru.
  void addCustomCity({
    required String cityName,
    required String region,
    required int aqi,
  }) {
    final cleanName = cityName.trim();
    if (cleanName.isEmpty) return;

    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final scale = (aqi / 100.0).clamp(0.2, 3.0);

    final newCity = CityAirQuality(
      id: id,
      cityName: cleanName,
      region: region.trim().isEmpty ? 'Indonesia' : region.trim(),
      stationName: 'Stasiun Simulasi $cleanName',
      aqi: aqi.clamp(10, 350),
      dominantPollutant: aqi > 60 ? 'PM2.5' : 'O₃',
      updatedAt: DateTime.now(),
      isFavorite: true,
      weather: const WeatherInfo(
        temperatureC: 28.5,
        humidityPercent: 70,
        windSpeedKmh: 10.5,
        windDirection: 'Timur Laut',
        uvIndex: 6,
        condition: 'Cerah Berawan',
      ),
      pollutants: MockAirData.buildPollutants(
        pm25: double.parse((35.0 * scale).toStringAsFixed(1)),
        pm10: double.parse((52.0 * scale).toStringAsFixed(1)),
        o3: double.parse((45.0 * scale).toStringAsFixed(1)),
        no2: double.parse((28.0 * scale).toStringAsFixed(1)),
        so2: double.parse((12.0 * scale).toStringAsFixed(1)),
        co: double.parse((1.3 * scale).toStringAsFixed(1)),
      ),
      hourlyTrend: MockAirData.buildHourlyTrend(aqi, cleanName.hashCode),
    );

    _cities = [newCity, ..._cities];
    _selectedCityId = id;
    notifyListeners();
  }

  void resetData() {
    _cities = MockAirData.initialCities();
    _selectedCityId = _cities.first.id;
    _searchQuery = '';
    _onlyFavorites = false;
    notifyListeners();
  }
}

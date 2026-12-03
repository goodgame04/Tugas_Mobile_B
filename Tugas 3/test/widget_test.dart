import 'package:airscope/main.dart';
import 'package:airscope/models/air_quality_models.dart';
import 'package:airscope/state/air_scope_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AQI Model & Controller', () {
    test('aqiLevelFromValue mengembalikan kategori yang sesuai', () {
      expect(aqiLevelFromValue(25), AqiLevel.good);
      expect(aqiLevelFromValue(75), AqiLevel.moderate);
      expect(aqiLevelFromValue(125), AqiLevel.unhealthySensitive);
      expect(aqiLevelFromValue(175), AqiLevel.unhealthy);
      expect(aqiLevelFromValue(250), AqiLevel.veryUnhealthy);
      expect(aqiLevelFromValue(350), AqiLevel.hazardous);
    });

    test('AirScopeController mengelola pemilihan kota dan favorit', () {
      final controller = AirScopeController();
      expect(controller.cities.length, greaterThanOrEqualTo(6));
      expect(controller.selectedCity.cityName, 'Jakarta Pusat');

      controller.selectCity('denpasar');
      expect(controller.selectedCity.cityName, 'Denpasar');

      final wasFav = controller.selectedCity.isFavorite;
      controller.toggleFavorite('denpasar');
      expect(controller.selectedCity.isFavorite, !wasFav);
    });

    test('addCustomCity menambahkan kota baru dan menjadikannya aktif', () {
      final controller = AirScopeController();
      final initialCount = controller.cities.length;

      controller.addCustomCity(
        cityName: 'Semarang',
        region: 'Jawa Tengah',
        aqi: 82,
      );

      expect(controller.cities.length, initialCount + 1);
      expect(controller.selectedCity.cityName, 'Semarang');
      expect(controller.selectedCity.aqi, 82);
    });
  });

  group('AirScopeApp Widget Tests', () {
    testWidgets('Menampilkan dashboard dan berpindah tab navigasi', (tester) async {
      await tester.pumpWidget(const AirScopeApp());
      await tester.pumpAndSettle();

      expect(find.text('Jakarta Pusat'), findsWidgets);
      expect(find.text('INDEKS AQI'), findsOneWidget);
      expect(find.text('Tren AQI 24 Jam'), findsOneWidget);
      expect(find.text('Rincian Polutan Udara'), findsOneWidget);

      await tester.tap(find.text('Lokasi'));
      await tester.pumpAndSettle();
      expect(find.text('Lokasi & Perbandingan'), findsOneWidget);

      await tester.tap(find.text('Panduan'));
      await tester.pumpAndSettle();
      expect(find.text('Skala Indeks AQI'), findsOneWidget);

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      expect(find.text('Tampilan Tema'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';

import '../models/air_quality_models.dart';
import '../state/air_scope_controller.dart';

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({
    super.key,
    required this.controller,
    required this.onCitySelected,
  });

  final AirScopeController controller;
  final VoidCallback onCitySelected;

  void _showAddCityDialog(BuildContext context) {
    final cityCtrl = TextEditingController();
    final regionCtrl = TextEditingController();
    double simulatedAqi = 75;

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final level = aqiLevelFromValue(simulatedAqi.round());
            return AlertDialog(
              title: const Text('Tambah Stasiun Simulasi'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: cityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kota',
                        hintText: 'Contoh: Semarang',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: regionCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Provinsi / Wilayah',
                        hintText: 'Contoh: Jawa Tengah',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'AQI Awal',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${simulatedAqi.round()} (${level.shortLabel})',
                          style: TextStyle(
                            color: level.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: simulatedAqi,
                      min: 15,
                      max: 250,
                      divisions: 47,
                      activeColor: level.color,
                      onChanged: (value) => setState(() => simulatedAqi = value),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    if (cityCtrl.text.trim().isEmpty) return;
                    controller.addCustomCity(
                      cityName: cityCtrl.text,
                      region: regionCtrl.text,
                      aqi: simulatedAqi.round(),
                    );
                    Navigator.pop(context);
                    onCitySelected();
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cities = controller.filteredCities;
    final tempUnit = controller.useFahrenheit ? '°F' : '°C';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lokasi & Perbandingan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Perbarui Semua Stasiun',
            onPressed: () => controller.simulateRefresh(),
            icon: const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCityDialog(context),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Tambah Kota'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                TextField(
                  onChanged: controller.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari kota, provinsi, atau nama stasiun...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: theme.cardTheme.color,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Semua Lokasi'),
                      selected: !controller.onlyFavorites,
                      onSelected: (_) => controller.setOnlyFavorites(false),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.star_rounded, size: 16),
                      label: const Text('Favorit'),
                      selected: controller.onlyFavorites,
                      onSelected: (_) => controller.setOnlyFavorites(true),
                    ),
                    const Spacer(),
                    Text(
                      '${cities.length} stasiun',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: cities.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Tidak ada stasiun yang cocok dengan pencarian Anda.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: cities.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final city = cities[index];
                      final isSelected = city.id == controller.selectedCity.id;
                      final temp = city.weather
                          .temperatureIn(controller.useFahrenheit)
                          .toStringAsFixed(0);

                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface.withValues(alpha: 0.08),
                            width: isSelected ? 1.8 : 1,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            controller.selectCity(city.id);
                            onCitySelected();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: city.level.color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${city.aqi}',
                                        style: theme.textTheme.titleLarge?.copyWith(
                                          color: city.level.color,
                                          fontWeight: FontWeight.w800,
                                          height: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'AQI',
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: city.level.color,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              city.cityName,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          if (isSelected) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: theme.colorScheme.primary
                                                    .withValues(alpha: 0.14),
                                                borderRadius: BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                'Aktif',
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  color: theme.colorScheme.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${city.stationName} • ${city.region}',
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.62),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            city.level.label,
                                            style: theme.textTheme.labelMedium?.copyWith(
                                              color: city.level.color,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            ' • $temp$tempUnit • ${city.dominantPollutant}',
                                            style: theme.textTheme.labelMedium?.copyWith(
                                              color: theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.65),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => controller.toggleFavorite(city.id),
                                  icon: Icon(
                                    city.isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: city.isFavorite
                                        ? const Color(0xFFF59E0B)
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.45),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

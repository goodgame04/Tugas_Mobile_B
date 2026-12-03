import 'package:flutter/material.dart';

import '../data/mock_air_data.dart';
import '../models/air_quality_models.dart';
import '../state/air_scope_controller.dart';
import '../widgets/aqi_gauge.dart';
import '../widgets/hourly_trend_chart.dart';
import '../widgets/pollutant_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenLocations,
  });

  final AirScopeController controller;
  final VoidCallback onOpenLocations;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    await widget.controller.simulateRefresh(
      targetCityId: widget.controller.selectedCity.id,
    );
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _showQuickCityPicker(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                'Pilih Lokasi Pemantauan',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
            ...widget.controller.cities.map((city) {
              final isSelected = city.id == widget.controller.selectedCity.id;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                selected: isSelected,
                leading: CircleAvatar(
                  backgroundColor: city.level.color.withValues(alpha: 0.16),
                  child: Text(
                    '${city.aqi}',
                    style: TextStyle(
                      color: city.level.color,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                title: Text(
                  city.cityName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${city.stationName} • ${city.region}'),
                trailing: isSelected
                    ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                    : Text(
                        city.level.shortLabel,
                        style: TextStyle(
                          color: city.level.color,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                onTap: () {
                  widget.controller.selectCity(city.id);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final city = widget.controller.selectedCity;
    final level = city.level;
    final temp = city.weather.temperatureIn(widget.controller.useFahrenheit);
    final tempUnit = widget.controller.useFahrenheit ? '°F' : '°C';
    final recommendations = MockAirData.recommendationsFor(level);

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            floating: true,
            titleSpacing: 16,
            title: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _showQuickCityPicker(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: theme.colorScheme.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  city.cityName,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                            ],
                          ),
                          Text(
                            '${city.stationName} • Diperbarui ${_formatTime(city.updatedAt)}',
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Simulasi Perbarui Sensor',
                onPressed: _isRefreshing ? null : _handleRefresh,
                icon: _isRefreshing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
              ),
              IconButton(
                tooltip: city.isFavorite ? 'Hapus dari Favorit' : 'Tandai Favorit',
                onPressed: () => widget.controller.toggleFavorite(city.id),
                icon: Icon(
                  city.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: city.isFavorite ? const Color(0xFFF59E0B) : null,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (widget.controller.isSelectedCityAlertActive)
                  _AlertBanner(
                    aqi: city.aqi,
                    threshold: widget.controller.alertThreshold,
                    level: level,
                  ),
                _HeroAqiCard(
                  city: city,
                  level: level,
                  tempText: '${temp.toStringAsFixed(1)}$tempUnit',
                ),
                const SizedBox(height: 16),
                HourlyTrendChart(
                  points: city.hourlyTrend,
                  accentColor: level.color,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rincian Polutan Udara',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Ketuk kartu untuk detail',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: city.pollutants.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, index) {
                    final pollutant = city.pollutants[index];
                    return PollutantCard(
                      pollutant: pollutant,
                      onTap: () => showPollutantDetailSheet(context, pollutant),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rekomendasi Kesehatan',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onOpenLocations,
                      child: const Text('Bandingkan Kota'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ...recommendations.map(
                  (rec) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: rec.accentColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(rec.icon, color: rec.accentColor),
                        ),
                        title: Text(
                          rec.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            rec.detail,
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.4,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({
    required this.aqi,
    required this.threshold,
    required this.level,
  });

  final int aqi;
  final int threshold;
  final AqiLevel level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: level.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: level.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_rounded, color: level.color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Peringatan Kualitas Udara: AQI saat ini ($aqi) melampaui batas aman Anda ($threshold).',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAqiCard extends StatelessWidget {
  const _HeroAqiCard({
    required this.city,
    required this.level,
    required this.tempText,
  });

  final CityAirQuality city;
  final AqiLevel level;
  final String tempText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              level.color.withValues(alpha: 0.14),
              theme.cardTheme.color ?? theme.colorScheme.surface,
            ],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          children: [
            AqiGauge(aqi: city.aqi, level: level),
            const SizedBox(height: 6),
            Text(
              level.summary,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.4,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Polutan Dominan: ${city.dominantPollutant} • ${city.weather.condition}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _WeatherPill(
                  icon: Icons.thermostat_rounded,
                  label: 'Suhu',
                  value: tempText,
                ),
                _WeatherPill(
                  icon: Icons.water_drop_outlined,
                  label: 'Kelembapan',
                  value: '${city.weather.humidityPercent}%',
                ),
                _WeatherPill(
                  icon: Icons.air_rounded,
                  label: 'Angin',
                  value: '${city.weather.windSpeedKmh} km/j',
                ),
                _WeatherPill(
                  icon: Icons.wb_sunny_outlined,
                  label: 'Indeks UV',
                  value: '${city.weather.uvIndex}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherPill extends StatelessWidget {
  const _WeatherPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
          ),
        ),
      ],
    );
  }
}

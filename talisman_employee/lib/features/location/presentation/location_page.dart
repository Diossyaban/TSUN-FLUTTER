import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/location_service.dart';
import '../../../core/widgets/app_background.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../../core/widgets/page_header.dart';

/// §4.12 — Leaflet/OSM map with the current GPS position.
class LocationPage extends StatefulWidget {
  const LocationPage({super.key});

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  Position? _position;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final position = await LocationService.current();
      if (!mounted) return;
      setState(() {
        _position = position;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      await showAppDialog(
        context,
        title: 'Location Failed',
        message: 'Please enable GPS and allow location access.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;
    final mapHeight =
        (MediaQuery.sizeOf(context).height * 0.72).clamp(320.0, 720.0);
    return Scaffold(
      body: Stack(
        children: [
          GlassPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(
                  title: 'My Location',
                  subtitle: 'Current GPS Position',
                  icon: FontAwesomeIcons.locationDot,
                ),
                Container(
                  height: mapHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.borderStrong),
                    boxShadow: AppShadows.card,
                    color: AppColors.whiteAlpha(0.6),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      if (position != null)
                        FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(
                              position.latitude,
                              position.longitude,
                            ),
                            initialZoom: 17,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'id.co.talisman.employee',
                              maxZoom: 19,
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(
                                    position.latitude,
                                    position.longitude,
                                  ),
                                  width: 190,
                                  height: 96,
                                  alignment: Alignment.topCenter,
                                  child: _MarkerBubble(
                                    lat: position.latitude,
                                    lng: position.longitude,
                                  ),
                                ),
                              ],
                            ),
                            const RichAttributionWidget(
                              attributions: [
                                TextSourceAttribution(
                                  'OpenStreetMap contributors',
                                ),
                              ],
                            ),
                          ],
                        ),
                      if (_loading)
                        Positioned.fill(
                          child: ColoredBox(
                            color: AppColors.whiteAlpha(0.75),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const AppSpinner(),
                                const SizedBox(height: 14),
                                Text(
                                  'Loading location...',
                                  style: AppText.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (!_loading && position == null)
                        Center(
                          child: TextButton(
                            onPressed: _load,
                            child: Text(
                              'Coba Lagi',
                              style: AppText.button
                                  .copyWith(color: AppColors.plum),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.whiteAlpha(0.92),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderStrong),
                            boxShadow: AppShadows.cardMedium,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GPS Coordinates',
                                style: AppText.caption.copyWith(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Formatters.coordinates(
                                  position?.latitude,
                                  position?.longitude,
                                ),
                                style: AppText.body.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const GlassBottomNav(active: NavTab.location),
        ],
      ),
    );
  }
}

class _MarkerBubble extends StatelessWidget {
  const _MarkerBubble({required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderStrong),
            boxShadow: AppShadows.cardMedium,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'You Are Here',
                style: AppText.badge.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                Formatters.coordinates(lat, lng),
                style: AppText.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        const Icon(
          Icons.location_on_rounded,
          color: AppColors.plum,
          size: 30,
        ),
      ],
    );
  }
}

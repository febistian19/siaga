import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Peta lokasi pusat gempa: peta dasar OpenStreetMap dengan cincin dan bintang
/// di titik pusat gempa. Statis (tidak bisa digeser) supaya tidak mengganggu
/// pengguliran halaman.
///
/// Cincin berukuran tetap (piksel), bukan jarak sebenarnya: hanya penanda
/// lokasi, bukan perkiraan area terdampak.
class EpicenterMap extends StatelessWidget {
  const EpicenterMap({
    super.key,
    required this.lat,
    required this.lon,
    required this.accent,
  });

  final double lat;
  final double lon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final point = LatLng(lat, lon);

    return FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 7,
        backgroundColor: s.surfaceContainer,
        interactionOptions:
            const InteractionOptions(flags: InteractiveFlag.none),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // OpenStreetMap mewajibkan aplikasi mengenalkan dirinya.
          userAgentPackageName: 'com.febi.siaga',
        ),
        CircleLayer(
          circles: [
            for (final r in const [48.0, 32.0, 16.0])
              CircleMarker(
                point: point,
                radius: r,
                color: accent.withValues(alpha: 0.16),
                borderColor: accent.withValues(alpha: 0.55),
                borderStrokeWidth: 1.5,
              ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: 28,
              height: 28,
              child: Icon(Symbols.star, fill: 1, size: 24, color: accent),
            ),
          ],
        ),
      ],
    );
  }
}

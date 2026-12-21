import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';

/// Roughly the centre of Sudan, used when there is nothing else to centre on.
const LatLng kSudanCenter = LatLng(15.5007, 32.5599);

const String kOsmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const String kMapUserAgent = 'com.t2h2soft.back_in_249';

TileLayer osmTileLayer() => TileLayer(
      urlTemplate: kOsmTileUrl,
      userAgentPackageName: kMapUserAgent,
    );

/// OpenStreetMap requires visible attribution.
Widget osmAttribution() => SimpleAttributionLayer(
      builder: (context) => Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 12, color: Colors.black87),
        ),
      ),
    );

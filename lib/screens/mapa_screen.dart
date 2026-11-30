import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_scan/models/scan_model.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({Key? key}) : super(key: key);

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  MapType _mapType = MapType.normal;
  
  @override
  Widget build(BuildContext context) {
    final ScanModel scan =
        ModalRoute.of(context)!.settings.arguments as ScanModel;

      final CameraPosition _puntInicial = CameraPosition(
        target: scan.getLangLng(),
        zoom: 20,
        tilt: 50,
      );

    Set<Marker> markers = Set<Marker>();
    markers.add(new Marker(
      markerId: MarkerId('id1'),
      position: scan.getLangLng()
      ));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa'),
        // Botón explícito para volver atrás (AppBar también lo pone automático)
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Botón para centrar la cámara de nuevo en las coordenadas del QR
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () async {
              final GoogleMapController controller = await _controller.future;
              controller.animateCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(
                    target: scan.getLangLng(),
                    zoom: 17.5,
                    tilt: 50,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.deepPurple, width: 3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: GoogleMap(
            myLocationButtonEnabled: false,
            myLocationEnabled: false,
            mapType: _mapType,
            markers: markers,
            initialCameraPosition: _puntInicial,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
          ),
        ),
      ),
      // Botón flotante para alternar entre mapa normal e híbrido (satélite)
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.layers),
        onPressed: () {
          setState(() {
            _mapType = (_mapType == MapType.normal)
                ? MapType.hybrid
                : MapType.normal;
          });
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_scan/models/scan_model.dart';
import 'package:qr_scan/providers/db_provider.dart';
import 'package:qr_scan/providers/scan_list_provider.dart';
import 'package:qr_scan/utils/utils.dart';

class ScanButton extends StatelessWidget {
  const ScanButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      elevation: 0,
      child: Icon(
        Icons.filter_center_focus,
      ),
      onPressed: () async {
        final String? barcodeScanRes = await Navigator.push<String>(
          context,
          MaterialPageRoute(
            builder: (_) => const _ScannerPage(),
          ),
        );

        // Si el usuario vuelve atrás sin escanear nada, no hacemos nada
        if (barcodeScanRes == null || barcodeScanRes.isEmpty) return;

        final scanListProvider =
            Provider.of<ScanListProvider>(context, listen: false);

        final nouScan = await scanListProvider.nouScan(barcodeScanRes);
        if (context.mounted) {
          launchURL(context, nouScan);
        }
      },
    );
  }
}
class _ScannerPage extends StatefulWidget {
  const _ScannerPage();

  @override
  State<_ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<_ScannerPage> {
  bool _yaDetectado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: MobileScanner(
        onDetect: (BarcodeCapture capture) {
          if (_yaDetectado) return;
          final String? code = capture.barcodes.first.rawValue;
          if (code != null) {
            _yaDetectado = true;
            Navigator.pop(context, code);
          }
        },
      ),
    );
  }
}
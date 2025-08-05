import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qrapp/services/qr_service.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  bool isScanning = false;
  final MobileScannerController cameraController = MobileScannerController();

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  cameraController.start(); // Start scanning again
                },
                child: const Text('Tutup'),
              ),
            ],
          ),
    );
  }

  void _handleScan(String code) async {
    if (isScanning) return;

    setState(() {
      isScanning = true;
    });

    final parts = code.split('|');
    if (parts.length != 2) {
      _showDialog('QR Code Tidak Valid', 'Format harus: Nama|NIM');
      setState(() => isScanning = false);
      return;
    }

    final result = await QrService.sendQrData(code);

    if (result == 'success') {
      _showDialog('Sukses', 'Data berhasil dikirim!');
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else if (result == 'duplicate') {
      _showDialog(
        'Sudah Terdaftar',
        'Data dengan NIM ini sudah pernah discan.',
      );
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      _showDialog('Gagal', 'Terjadi kesalahan saat mengirim data.');
    }

    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => isScanning = false);
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () {
              cameraController.toggleTorch();
            },
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () {
              cameraController.switchCamera();
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (BarcodeCapture capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            final String? code = barcode.rawValue;
            if (code != null) {
              _handleScan(code);
              break;
            }
          }
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanQrPage extends StatefulWidget {
  const ScanQrPage({super.key});

  @override
  State<ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<ScanQrPage> {
  // Controller untuk mobile scanner
  final MobileScannerController cameraController = MobileScannerController();
  
  // Variable untuk mencegah scan berulang kali dalam waktu singkat
  bool _isScanCompleted = false;

  @override
  void dispose() {
    // Wajib dispose controller untuk mencegah memori bocor
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // TOMBOL FLASH
          ValueListenableBuilder(
            valueListenable: cameraController,
            builder: (context, state, child) {
              switch (state.torchState) {
                case TorchState.off:
                  return IconButton(
                    icon: const Icon(Icons.flash_off, color: Colors.grey),
                    onPressed: () => cameraController.toggleTorch(),
                  );
                case TorchState.on:
                  return IconButton(
                    icon: const Icon(Icons.flash_on, color: Colors.yellow),
                    onPressed: () => cameraController.toggleTorch(),
                  );
                default:
                  return IconButton(
                    icon: const Icon(Icons.no_flash, color: Colors.grey),
                    onPressed: () {}, 
                  );
              }
            },
          ),
          // TOMBOL GANTI KAMERA (DIPERBAIKI)
          ValueListenableBuilder(
            valueListenable: cameraController,
            builder: (context, state, child) {
              // Perhatikan: propertinya 'cameraDirection', tapi case-nya pakai 'CameraFacing'
              switch (state.cameraDirection) {
                case CameraFacing.front: // Ganti CameraDirection jadi CameraFacing
                  return IconButton(
                    icon: const Icon(Icons.camera_front),
                    onPressed: () => cameraController.switchCamera(),
                  );
                case CameraFacing.back: // Ganti CameraDirection jadi CameraFacing
                  return IconButton(
                    icon: const Icon(Icons.camera_rear),
                    onPressed: () => cameraController.switchCamera(),
                  );
              }
            },
          ),
        ],
      ),
      body: MobileScanner(
        controller: cameraController,
        onDetect: (capture) {
          // Logika ketika QR terdeteksi
          if (!_isScanCompleted) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final String code = barcodes.first.rawValue ?? "Tidak ada data";
              
              setState(() {
                _isScanCompleted = true; // Stop scanning sementara
              });

              // Tampilkan dialog hasil
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hasil Scan'),
                  content: Text(code),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Tutup dialog
                        setState(() {
                          _isScanCompleted = false; // Mulai scan lagi
                        });
                      },
                      child: const Text('Scan Lagi'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Tutup dialog
                        Navigator.of(context).pop(); // Kembali ke menu utama
                      },
                      child: const Text('Selesai'),
                    ),
                  ],
                ),
              );
            }
          }
        },
      ),
    );
  }
}
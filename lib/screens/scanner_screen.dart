import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/db_helper.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool isDetected = false;

  void _onDetect(BarcodeCapture capture) async {
    if (isDetected) return;
    final String code = capture.barcodes.first.rawValue ?? "";
    
    if (code.isNotEmpty) {
      isDetected = true;
      final student = await DBHelper().getStudentByNIM(code);
      if (!mounted) return;

      showModalBottomSheet(
        context: context,
        isDismissible: false,
        builder: (context) => Container(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(student != null ? Icons.check_circle : Icons.error, 
                   color: student != null ? Colors.green : Colors.red, size: 60),
              const SizedBox(height: 10),
              Text(student?.name ?? "Data Tidak Ditemukan", 
                   style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text("NIM: $code"),
              if (student != null) Text("${student.prodi} - Angkatan ${student.angkatan}"),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => isDetected = false);
                }, 
                child: const Text("Scan Lagi")))
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Code")),
      body: MobileScanner(onDetect: _onDetect),
    );
  }
}
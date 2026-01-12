import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/student.dart';
import '../services/db_helper.dart';

class GenerateScreen extends StatefulWidget {
  const GenerateScreen({super.key});

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  final dbHelper = DBHelper();
  Student? selectedStudent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buat QR Code")),
      body: FutureBuilder<List<Student>>(
        future: dbHelper.getStudents(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Tambahkan data mahasiswa terlebih dahulu"));
          
          return Column(
            children: [
              Expanded(
                flex: 1,
                child: ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final s = snapshot.data![index];
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(s.name),
                      subtitle: Text(s.nim),
                      selected: selectedStudent?.nim == s.nim,
                      onTap: () => setState(() => selectedStudent = s),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Expanded(
                flex: 1,
                child: Center(
                  child: selectedStudent == null
                      ? const Text("Klik nama mahasiswa untuk buat QR")
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            QrImageView(data: selectedStudent!.nim, size: 180),
                            const SizedBox(height: 10),
                            Text(selectedStudent!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            Text("NIM: ${selectedStudent!.nim}"),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
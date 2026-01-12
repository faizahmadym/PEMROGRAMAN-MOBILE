import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final dbHelper = DBHelper();
  final nimController = TextEditingController();
  final nameController = TextEditingController();
  
  String selectedProdi = 'Teknik Informatika';
  String selectedAngkatan = '2024';

  @override
  void dispose() {
    nimController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void _saveData() async {
    if (nimController.text.isNotEmpty && nameController.text.isNotEmpty) {
      try {
        await dbHelper.insertStudent(Student(
          nim: nimController.text,
          name: nameController.text,
          prodi: selectedProdi,
          angkatan: selectedAngkatan,
        ));
        
        nimController.clear();
        nameController.clear();
        
        if (!mounted) return;
        Navigator.pop(context); // Tutup dialog
        
        setState(() {}); // Refresh tabel
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data Berhasil Disimpan"),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menyimpan: $e"), backgroundColor: Colors.red),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("NIM dan Nama tidak boleh kosong!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Mahasiswa", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER BIRU SUDAH DIHAPUS DARI SINI
            const Text(
              "Daftar Mahasiswa Terdaftar", 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildTable(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(),
        label: const Text("Tambah Mahasiswa"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTable() {
    return FutureBuilder<List<Student>>(
      future: dbHelper.getStudents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40), 
              child: Column(
                children: [
                  Icon(Icons.folder_open, size: 50, color: Colors.grey),
                  Text("Belum ada data mahasiswa", style: TextStyle(color: Colors.grey)),
                ],
              )
            )
          );
        }
        
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), 
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
              columns: const [
                DataColumn(label: Text('NIM', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Nama', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Prodi', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: snapshot.data!.map((s) => DataRow(cells: [
                DataCell(Text(s.nim)),
                DataCell(Text(s.name)),
                DataCell(Text(s.prodi)),
              ])).toList(),
            ),
          ),
        );
      },
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Input Data Mahasiswa"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nimController, 
                  decoration: const InputDecoration(labelText: "NIM", border: OutlineInputBorder(), hintText: "Masukkan NIM"),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController, 
                  decoration: const InputDecoration(labelText: "Nama Lengkap", border: OutlineInputBorder(), hintText: "Masukkan Nama"),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedProdi,
                  decoration: const InputDecoration(labelText: "Program Studi", border: OutlineInputBorder()),
                  items: ['Teknik Informatika', 'Sistem Informasi', 'Biologi']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) {
                    setDialogState(() => selectedProdi = val!);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedAngkatan,
                  decoration: const InputDecoration(labelText: "Angkatan", border: OutlineInputBorder()),
                  items: ['2021', '2022', '2023', '2024']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) {
                    setDialogState(() => selectedAngkatan = val!);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              onPressed: _saveData, 
              child: const Text("Simpan Data")
            ),
          ],
        ),
      ),
    );
  }
}
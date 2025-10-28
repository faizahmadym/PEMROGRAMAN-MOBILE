import 'package:flutter/material.dart';
import '../services/firestore_service.dart'; // Pastikan path ini benar
import '../models/task.dart';             // Pastikan path ini benar

class HomePage extends StatelessWidget {
  // Membuat instance dari FirestoreService untuk berinteraksi dengan database
  final FirestoreService firestore = FirestoreService();

  HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do List Firestore'),
      ),
      body: StreamBuilder<List<Task>>(
        // Mendengarkan stream data dari FirestoreService
        stream: firestore.getTasks(),
        builder: (context, snapshot) {
          // 1. Tampilkan loading indicator jika data belum siap
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!;

          // 2. Tampilkan pesan jika tidak ada tugas
          if (tasks.isEmpty) {
            return const Center(child: Text('Belum ada tugas.'));
          }

          // 3. Tampilkan daftar tugas jika ada data
          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return CheckboxListTile(
                title: Text(task.title),
                value: task.isDone,
                onChanged: (val) {
                  // Panggil service untuk mengubah status tugas
                  firestore.toggleDone(task.id, val!);
                },
                secondary: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => firestore.deleteTask(task.id), // Panggil service untuk menghapus
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          // Navigasi ke halaman tambah tugas
          Navigator.pushNamed(context, '/add');
        },
      ),
    );
  }
}
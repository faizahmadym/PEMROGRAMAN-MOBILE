import 'package:flutter/material.dart';
import 'pages/map_page.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KulinerHunt', 
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        // Tema Warna Orange
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
        
        // Kustomisasi AppBar default
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
      ),
      // Halaman Utama
      home: const MapPage(),
    );
  }
}
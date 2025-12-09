import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/location_model.dart';

class ApiService {
  // Pastikan URL ini sesuai dengan MockAPI milik Anda/Kelas
  static const String _baseUrl = 'https://69089e042d902d0651b114ba.mockapi.io/api/v1/locations';

  // GET: Ambil daftar tempat makan
  Future<List<LocationModel>> getLocations() async {
    final response = await http.get(Uri.parse(_baseUrl));
    
    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => LocationModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil data kuliner.');
    }
  }

  // POST: Kirim rekomendasi baru
  Future<bool> addLocation(LocationModel model) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(model.toJson()),
    );

    // Status 201 artinya Created (Berhasil dibuat)
    return response.statusCode == 201;
  }
}
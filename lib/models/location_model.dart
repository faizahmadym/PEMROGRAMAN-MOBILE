class LocationModel {
  final String id;
  final String name;      // Nama Warung / Makanan
  final String description;
  final double latitude;
  final double longitude;

  LocationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'].toString(),
      name: json['name'] ?? 'Warung Tanpa Nama',
      description: json['description'] ?? '',
      // Parsing aman: String -> Double agar tidak error jika API mengirim string
      latitude: double.tryParse(json['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description, // Menambahkan description saat kirim ke server
      'latitude': latitude.toString(), // MockAPI kadang butuh string
      'longitude': longitude.toString(),
    };
  }
}
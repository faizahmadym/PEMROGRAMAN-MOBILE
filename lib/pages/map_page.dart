import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// Tetap menyembunyikan Path dari latlong2 agar tidak konflik
import 'package:latlong2/latlong.dart' hide Path;
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import '../models/location_model.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final ApiService _apiService = ApiService();
  final MapController _mapController = MapController();

  // --- KONFIGURASI WARNA & TEMA BARU ---
  final Color _primaryColor = const Color(0xFF4A148C); // Deep Purple
  final Color _accentColor = const Color(0xFF00BFA5);  // Teal Accent
  final Color _markerColor = const Color(0xFF6A1B9A);  // Purple Lighter
  
  // Koordinat Default (Surabaya)
  LatLng _currentCenter = const LatLng(-7.2575, 112.7521);
  List<LocationModel> _locations = []; 
  
  bool _isPickingLocation = false;
  LatLng? _tempLocation;

  @override
  void initState() {
    super.initState();
    _fetchLocations();
    _getCurrentLocation();
  }

  // --- LOGIC UTAMA (Tidak Berubah, hanya UI yang berubah) ---

  Future<void> _fetchLocations() async {
    try {
      final data = await _apiService.getLocations();
      setState(() {
        _locations = data;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
      try {
        Position position = await Geolocator.getCurrentPosition();
        setState(() {
          _currentCenter = LatLng(position.latitude, position.longitude);
        });
        _mapController.move(_currentCenter, 15.0);
      } catch (e) {
        // Silent error
      }
    }
  }

  void _startAddLocationFlow() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Transparan agar bisa bikin floating sheet
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
               BoxShadow(color: _primaryColor.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Tambah Spot Baru", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _primaryColor)),
              const SizedBox(height: 8),
              const Text("Bagaimana Anda ingin menentukan lokasi?", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              _buildOptionButton(
                icon: Icons.gps_fixed, 
                label: "Pakai GPS Saya", 
                color: _accentColor,
                onTap: () async {
                  Navigator.pop(context);
                  _useGPSLocation();
                }
              ),
              const SizedBox(height: 12),
              _buildOptionButton(
                icon: Icons.map_outlined, 
                label: "Pilih Manual di Peta", 
                color: _primaryColor,
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _isPickingLocation = true;
                    _tempLocation = _mapController.camera.center;
                  });
                }
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, size: 16, color: color.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }

  Future<void> _useGPSLocation() async {
    Position position = await Geolocator.getCurrentPosition();
    if (!mounted) return;
    _showInputSheet(LatLng(position.latitude, position.longitude));
  }

  void _showInputSheet(LatLng location) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.0)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 24),
              Text("Detail Lokasi", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _primaryColor)),
              const SizedBox(height: 20),
              
              // Input Styling Modern
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Nama Tempat",
                  filled: true,
                  fillColor: Colors.grey[100],
                  prefixIcon: Icon(Icons.storefront, color: _primaryColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: _primaryColor, width: 2)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: "Deskripsi Singkat",
                  filled: true,
                  fillColor: Colors.grey[100],
                  prefixIcon: Icon(Icons.description_outlined, color: Colors.grey),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: _primaryColor, width: 2)),
                ),
              ),
              const SizedBox(height: 24),
              
              // Tombol Simpan Full Width
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    elevation: 5,
                    shadowColor: _primaryColor.withOpacity(0.4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () async {
                    if (nameController.text.isEmpty) return;
                    Navigator.pop(context);
                    
                    final newLoc = LocationModel(
                      id: '',
                      name: nameController.text,
                      description: descController.text,
                      latitude: location.latitude,
                      longitude: location.longitude,
                    );

                    bool success = await _apiService.addLocation(newLoc);
                    if (success) {
                      _fetchLocations();
                      setState(() {
                        _isPickingLocation = false;
                        _tempLocation = null;
                      });
                      if(mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text("Lokasi berhasil ditambahkan!"), 
                            backgroundColor: _accentColor,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text("SIMPAN SPOT", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Custom Marker List
    List<Marker> markers = _locations.map((loc) {
      return Marker(
        point: LatLng(loc.latitude, loc.longitude),
        width: 120, // Lebih lebar untuk menampilkan nama
        height: 60,
        child: Column(
          children: [
            // Container Nama (Bubble)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _markerColor, width: 1.5),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
              ),
              child: Text(
                loc.name,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _primaryColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Panah Kecil
            ClipPath(
              clipper: _TriangleClipper(),
              child: Container(width: 8, height: 6, color: _markerColor),
            ),
            // Dot di bawah
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(color: _primaryColor, shape: BoxShape.circle),
            )
          ],
        ),
      );
    }).toList();

    // Marker Sementara (Saat Pilih Lokasi)
    if (_isPickingLocation && _tempLocation != null) {
      markers.add(
        Marker(
          point: _tempLocation!,
          width: 60,
          height: 60,
          child: Icon(Icons.location_pin, color: _primaryColor, size: 50),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true, // Membuat peta full screen di belakang AppBar
      appBar: AppBar(
        title: const Text('KulinerHunt', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
        backgroundColor: Colors.white.withOpacity(0.85), // Glassmorphism effect
        foregroundColor: _primaryColor,
        elevation: 0,
        centerTitle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: _primaryColor.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.refresh, size: 20),
            ), 
            onPressed: _fetchLocations
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 14.0,
              onTap: (tapPosition, point) {
                if (_isPickingLocation) {
                  setState(() {
                    _tempLocation = point;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.kuliner.app',
                // Memberikan nuansa warna sedikit berbeda (Opsional)
                tileBuilder: (context, widget, tile) {
                  return ColorFiltered(
                    colorFilter: const ColorFilter.mode(Colors.transparent, BlendMode.saturation),
                    child: widget,
                  );
                },
              ),
              MarkerLayer(markers: markers),
            ],
          ),

          // --- TOMBOL DI BAWAH (Floating Action Button Custom) ---
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: _isPickingLocation 
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FloatingActionButton.extended(
                      heroTag: "cancel",
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                      elevation: 4,
                      onPressed: () {
                        setState(() {
                          _isPickingLocation = false;
                          _tempLocation = null;
                        });
                      },
                      label: const Text("Batal"),
                      icon: const Icon(Icons.close),
                    ),
                    const SizedBox(width: 16),
                    FloatingActionButton.extended(
                      heroTag: "confirm",
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      onPressed: () {
                        if (_tempLocation != null) {
                          _showInputSheet(_tempLocation!);
                        }
                      },
                      label: const Text("Pilih Lokasi"),
                      icon: const Icon(Icons.check_circle),
                    ),
                  ],
                )
              : Align(
                  alignment: Alignment.bottomRight,
                  child: FloatingActionButton.extended(
                    onPressed: _startAddLocationFlow,
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    label: const Text("Tambah Spot", style: TextStyle(fontWeight: FontWeight.bold)),
                    icon: const Icon(Icons.add_location_alt_outlined),
                  ),
                ),
          ),
          
          // Panel Info saat picking mode
          if (_isPickingLocation)
            Positioned(
              top: 110, // Di bawah AppBar
              left: 20,
              right: 20,
              child: FadeTransition(
                opacity: const AlwaysStoppedAnimation(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.touch_app, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text("Ketuk peta untuk menggeser pin", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Clipper untuk panah kecil di bawah label
class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
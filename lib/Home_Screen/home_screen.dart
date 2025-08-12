import 'package:flutter/material.dart';
import 'package:scanner/ar_scanner_screen/ar_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scanner/lidar_screen/lidar_scree.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasLiDAR = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _checkLiDAR();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.camera,
      Permission.microphone,
    ].request();
  }

  Future<void> _checkLiDAR() async {
    // In a real app, you'd check device capabilities
    // For now, we'll assume LiDAR is available on supported devices
    setState(() {
      _hasLiDAR = true; // Assume iPhone 12 Pro+ or iPad Pro
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lidar Scanner'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade900,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.view_in_ar,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 30),
              Text(
                '3D LiDAR Scanner',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Scan objects in full 3D',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 50),
              
              // 3D LiDAR Scan Button
              ElevatedButton.icon(
                onPressed: _hasLiDAR ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LiDARScannerScreen(),
                    ),
                  );
                } : null,
                icon: Icon(Icons.threed_rotation),
                label: Text(
                  '3D Scan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue.shade700,
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 5,
                ),
              ),
              
              // SizedBox(height: 20),
              
              // // Regular AR Scan Button
              // OutlinedButton.icon(
              //   onPressed: () {
              //     Navigator.push(
              //       context,
              //       MaterialPageRoute(
              //         builder: (context) => ARScannerScreen(),
              //       ),
              //     );
              //   },
              //   icon: Icon(Icons.camera_enhance),
              //   label: Text(
              //     'Regular AR Scan',
              //     style: TextStyle(fontSize: 16),
              //   ),
              //   style: OutlinedButton.styleFrom(
              //     foregroundColor: Colors.white,
              //     side: BorderSide(color: Colors.white, width: 2),
              //     padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(25),
              //     ),
              //   ),
              // ),
              
              if (!_hasLiDAR) ...[
                SizedBox(height: 30),
                Container(
                  padding: EdgeInsets.all(15),
                  margin: EdgeInsets.symmetric(horizontal: 30),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'LiDAR requires iPhone 12 Pro+ or iPad Pro',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
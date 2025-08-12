import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class ARScannerScreen extends StatefulWidget {
  @override
  _ARScannerScreenState createState() => _ARScannerScreenState();
}

class _ARScannerScreenState extends State<ARScannerScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isScanning = false;
  String _scanResult = '';

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    // Check camera permission
    final status = await Permission.camera.status;
    if (!status.isGranted) {
      final result = await Permission.camera.request();
      if (!result.isGranted) {
        _showPermissionDialog();
        return;
      }
    }

    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _cameraController!.initialize();
        
        if (mounted) {
          setState(() {
            _isCameraInitialized = true;
          });
        }
      }
    } catch (e) {
      print('Error initializing camera: $e');
      _showErrorDialog('Failed to initialize camera');
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Camera Permission Required'),
        content: Text('This app needs camera access to scan objects using AR.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _startScanning() async {
    if (!_isCameraInitialized) return;

    setState(() {
      _isScanning = true;
      _scanResult = 'Scanning for objects...';
    });

    // Simulate AR scanning process
    await Future.delayed(Duration(seconds: 3));

    // Simulate detection result
    List<String> possibleObjects = [
      'Book detected',
      'Phone detected', 
      'Cup detected',
      'Laptop detected',
      'Plant detected',
      'Object detected'
    ];

    setState(() {
      _isScanning = false;
      _scanResult = possibleObjects[(DateTime.now().millisecondsSinceEpoch % possibleObjects.length)];
    });

    _showResultDialog(_scanResult);
  }

  void _showResultDialog(String result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Scan Result'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 50,
            ),
            SizedBox(height: 10),
            Text(
              result,
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _scanResult = '';
              });
            },
            child: Text('Scan Again'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AR Scanner'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Camera Preview
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 20),
                    Text(
                      'Initializing Camera...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

          // AR Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isScanning ? Colors.green : Colors.white.withOpacity(0.5),
                  width: 2,
                ),
              ),
              child: CustomPaint(
                painter: AROverlayPainter(_isScanning),
              ),
            ),
          ),

          // Bottom Controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                children: [
                  if (_scanResult.isNotEmpty)
                    Container(
                      padding: EdgeInsets.all(15),
                      margin: EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _scanResult,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  
                  GestureDetector(
                    onTap: _isScanning ? null : _startScanning,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _isScanning ? Colors.grey : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                      ),
                      child: _isScanning
                          ? CircularProgressIndicator(
                              color: Colors.blue,
                              strokeWidth: 3,
                            )
                          : Icon(
                              Icons.camera_alt,
                              size: 40,
                              color: Colors.blue.shade600,
                            ),
                    ),
                  ),
                  
                  SizedBox(height: 10),
                  Text(
                    _isScanning ? 'Scanning...' : 'Tap to Scan Object',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AROverlayPainter extends CustomPainter {
  final bool isScanning;

  AROverlayPainter(this.isScanning);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isScanning ? Colors.green.withOpacity(0.3) : Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw corner brackets
    final cornerSize = 30.0;
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final rectSize = 200.0;

    // Top-left corner
    canvas.drawLine(
      Offset(centerX - rectSize/2, centerY - rectSize/2),
      Offset(centerX - rectSize/2 + cornerSize, centerY - rectSize/2),
      paint,
    );
    canvas.drawLine(
      Offset(centerX - rectSize/2, centerY - rectSize/2),
      Offset(centerX - rectSize/2, centerY - rectSize/2 + cornerSize),
      paint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(centerX + rectSize/2, centerY - rectSize/2),
      Offset(centerX + rectSize/2 - cornerSize, centerY - rectSize/2),
      paint,
    );
    canvas.drawLine(
      Offset(centerX + rectSize/2, centerY - rectSize/2),
      Offset(centerX + rectSize/2, centerY - rectSize/2 + cornerSize),
      paint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(centerX - rectSize/2, centerY + rectSize/2),
      Offset(centerX - rectSize/2 + cornerSize, centerY + rectSize/2),
      paint,
    );
    canvas.drawLine(
      Offset(centerX - rectSize/2, centerY + rectSize/2),
      Offset(centerX - rectSize/2, centerY + rectSize/2 - cornerSize),
      paint,
    );

    // Bottom-right corner
    canvas.drawLine(
      Offset(centerX + rectSize/2, centerY + rectSize/2),
      Offset(centerX + rectSize/2 - cornerSize, centerY + rectSize/2),
      paint,
    );
    canvas.drawLine(
      Offset(centerX + rectSize/2, centerY + rectSize/2),
      Offset(centerX + rectSize/2, centerY + rectSize/2 - cornerSize),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:arkit_plugin/arkit_plugin.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:vector_math/vector_math_64.dart' hide Colors;

class LiDARScannerScreen extends StatefulWidget {
  @override
  _LiDARScannerScreenState createState() => _LiDARScannerScreenState();
}

class _LiDARScannerScreenState extends State<LiDARScannerScreen> {
  ARKitController? arkitController;
  bool _isScanning = false;
  bool _showPointCloud = true;
  int _pointCount = 0;
  String _scanningStatus = 'Ready to scan';
  List<ARKitNode> _pointCloudNodes = [];
  List<Vector3> _scannedPoints = [];

  @override
  void dispose() {
    arkitController?.dispose();
    super.dispose();
  }

  void _onARKitViewCreated(ARKitController arkitController) {
    this.arkitController = arkitController;
    
    // Enable LiDAR depth data
    arkitController.onAddNodeForAnchor = _onAddNodeForAnchor;
    
    // Configure AR session for LiDAR scanning
    _configureLiDARSession();
  }

  void _configureLiDARSession() {
    // This would configure the AR session to use LiDAR depth data
    // In a real implementation, you'd set up depth data callbacks
    setState(() {
      _scanningStatus = 'LiDAR initialized - Ready to scan';
    });
  }

  void _onAddNodeForAnchor(ARKitAnchor anchor) {
    // Handle anchor detection (planes, objects, etc.)
    if (anchor is ARKitPlaneAnchor) {
      _addPlaneNode(anchor);
    }
  }

  void _addPlaneNode(ARKitPlaneAnchor anchor) {
    final node = ARKitNode(
      geometry: ARKitPlane(
        width: anchor.extent.x,
        height: anchor.extent.z,
      ),
      position: vector.Vector3(
        anchor.center.x,
        anchor.center.y,
        anchor.center.z,
      ),
      eulerAngles: vector.Vector3(-math.pi / 2, 0, 0),
    );

    arkitController?.add(node, parentNodeName: anchor.nodeName);
  }

  Future<void> _startLiDARScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanningStatus = 'Scanning... Move device slowly';
      _pointCount = 0;
    });

    // Simulate LiDAR point cloud generation
    await _simulateLiDARScan();
  }

  Future<void> _simulateLiDARScan() async {
    // In a real implementation, this would capture actual LiDAR depth data
    // For demo purposes, we'll create a simulated 3D point cloud
    
    for (int frame = 0; frame < 60; frame++) {
      if (!_isScanning) break;

      await Future.delayed(Duration(milliseconds: 100));
      
      // Generate simulated depth points
      List<Vector3> framePoints = _generateSimulatedDepthPoints();
      
      for (Vector3 point in framePoints) {
        _scannedPoints.add(point);
        await _addPointToScene(point);
      }

      setState(() {
        _pointCount = _scannedPoints.length;
        _scanningStatus = 'Scanning... ${_pointCount} points captured';
      });
    }

    setState(() {
      _isScanning = false;
      _scanningStatus = 'Scan complete - ${_pointCount} points captured';
    });
  }

  List<Vector3> _generateSimulatedDepthPoints() {
    List<Vector3> points = [];
    Random random = Random();
    
    // Generate points in a box pattern (simulating scanning an object)
    for (int i = 0; i < 20; i++) {
      double x = (random.nextDouble() - 0.5) * 0.3; // 30cm width
      double y = (random.nextDouble() - 0.5) * 0.3; // 30cm height  
      double z = -0.5 - (random.nextDouble() * 0.2); // 50-70cm away
      
      points.add(Vector3(x, y, z));
    }
    
    return points;
  }

  Future<void> _addPointToScene(Vector3 point) async {
    if (!_showPointCloud) return;

    // Create a small sphere for each LiDAR point
    final sphere = ARKitSphere(
      radius: 0.002, // 2mm radius
      materials: [
        ARKitMaterial(
          diffuse: ARKitMaterialProperty.color(
            _getPointColor(point.z), // Color based on depth
          ),
        ),
      ],
    );
    final pointNode = ARKitNode(
      geometry: sphere,
      position: vector.Vector3(point.x, point.y, point.z),
    );

    arkitController?.add(pointNode);
    _pointCloudNodes.add(pointNode);
  }

  Color _getPointColor(double depth) {
    // Color points based on depth (distance from camera)
    double normalizedDepth = math.max(0, math.min(1, (depth + 1.0) / 2.0));
    
    if (normalizedDepth < 0.33) {
      return Colors.red; // Close objects
    } else if (normalizedDepth < 0.66) {
      return Colors.yellow; // Medium distance
    } else {
      return Colors.green; // Far objects
    }
  }

  void _togglePointCloud() {
    setState(() {
      _showPointCloud = !_showPointCloud;
    });

    // Show/hide all point cloud nodes
    for (ARKitNode node in _pointCloudNodes) {
      // In a real implementation, you'd toggle node visibility
      // For now, we'll just update the flag
    }
  }

  void _clearScan() {
    // Remove all point cloud nodes
    for (ARKitNode node in _pointCloudNodes) {
      arkitController?.remove(node.name);
    }

    setState(() {
      _pointCloudNodes.clear();
      _scannedPoints.clear();
      _pointCount = 0;
      _scanningStatus = 'Scan cleared - Ready to scan';
      _isScanning = false;
    });
  }

  void _generate3DMesh() {
    if (_scannedPoints.isEmpty) {
      _showSnackBar('No points to generate mesh from. Start scanning first.');
      return;
    }

    _showSnackBar('3D mesh generation started...');
    
    // In a real implementation, you would:
    // 1. Apply Poisson reconstruction or Marching Cubes
    // 2. Generate triangular mesh from point cloud
    // 3. Apply texture mapping
    // 4. Export to .obj or .ply file format
    
    Future.delayed(Duration(seconds: 2), () {
      _showSnackBar('3D mesh generated with ${_pointCount} vertices!');
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('3D LiDAR Scanner'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_showPointCloud ? Icons.visibility : Icons.visibility_off),
            onPressed: _togglePointCloud,
            tooltip: 'Toggle Point Cloud',
          ),
          IconButton(
            icon: Icon(Icons.clear),
            onPressed: _clearScan,
            tooltip: 'Clear Scan',
          ),
        ],
      ),
      body: Stack(
        children: [
          // ARKit View
          ARKitSceneView(
            onARKitViewCreated: _onARKitViewCreated,
            enableTapRecognizer: false,
          ),

          // Scanning Status Overlay
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _scanningStatus,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Points: $_pointCount',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scanning Indicator
          if (_isScanning)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),

          // Control Panel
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
                    Colors.black.withOpacity(0.9),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Main Scan Button
                  GestureDetector(
                    onTap: _isScanning ? null : _startLiDARScan,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: _isScanning ? Colors.red : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isScanning ? Icons.stop : Icons.threed_rotation,
                        size: 40,
                        color: _isScanning ? Colors.white : Colors.blue.shade700,
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        icon: Icons.auto_fix_high,
                        label: 'Generate 3D',
                        onPressed: _generate3DMesh,
                        enabled: _pointCount > 0 && !_isScanning,
                      ),
                      _buildActionButton(
                        icon: Icons.save,
                        label: 'Save Scan',
                        onPressed: () => _showSnackBar('Save functionality would be implemented here'),
                        enabled: _pointCount > 0 && !_isScanning,
                      ),
                      _buildActionButton(
                        icon: Icons.share,
                        label: 'Export',
                        onPressed: () => _showSnackBar('Export to .obj, .ply, or .stl format'),
                        enabled: _pointCount > 0 && !_isScanning,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool enabled = true,
  }) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: enabled ? Colors.white.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: enabled ? Colors.white : Colors.grey,
              width: 2,
            ),
          ),
          child: IconButton(
            icon: Icon(icon, color: enabled ? Colors.white : Colors.grey),
            onPressed: enabled ? onPressed : null,
          ),
        ),
        SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: enabled ? Colors.white : Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
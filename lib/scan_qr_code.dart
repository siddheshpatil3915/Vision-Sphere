import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'scan_text_ocr.dart';
import 'package:audioplayers/audioplayers.dart';



class ScanQRCode extends StatefulWidget {
  const ScanQRCode({Key? key}) : super(key: key);

  @override
  State<ScanQRCode> createState() => _ScanQRCodeState();
}

class _ScanQRCodeState extends State<ScanQRCode> with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();

  String? _scannedCode;
  String? _scannedFormat;
  DateTime? _lastScannedAt;
  static const int _duplicateWindowMs = 1200;

  // Session variables
  bool _sessionActive = false;
  String? _sessionFilePath;
  int _sessionIndex = 0;

  // Animation variables
  late AnimationController _scanLineController;
  late Animation<Alignment> _scanLineAnimation;

  @override
  void initState() {
    super.initState();
    // Initialize the scan line animation
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanLineAnimation = AlignmentTween(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).animate(
      CurvedAnimation(
        parent: _scanLineController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    super.dispose();
  }

  // ---------------------- SESSION HELPERS ----------------------
  Future<String> _createSessionFilePath() async {
    final directory = Directory('/storage/emulated/0/Download');

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final now = DateTime.now();
    final fileName =
        "JSW_Scan_${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}.csv";

    final filePath = "${directory.path}/$fileName";

    final file = File(filePath);
    if (!await file.exists()) {
      await file.writeAsString(
        'index,day,date,time,value\n',
        mode: FileMode.write,
        flush: true,
      );
    }

    return filePath;
  }

  Future<void> _startSession() async {
    final path = await _createSessionFilePath();
    final file = File(path);
    await file.writeAsString(
        'index,day,date,time,value\n', mode: FileMode.write, flush: true);

    setState(() {
      _sessionActive = true;
      _sessionFilePath = path;
      _sessionIndex = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('FILE:\n$_sessionFilePath'),
        duration: Duration(seconds: 5),
      ),
    );
  }

  void _stopSession() {
    setState(() {
      _sessionActive = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Session stopped')),
    );
  }

  Future<void> _exportCsvToDownloads() async {
    if (_sessionFilePath == null) return;

    final file = File(_sessionFilePath!);
    if (!file.existsSync()) return;
    try {
      final bytes = await file.readAsBytes();
      final fileName = file.uri.pathSegments.last; 

      const platform = MethodChannel('jsw_csv_export');

      await platform.invokeMethod('saveCsvToDownloads', {
        'fileName': fileName,
        'bytes': bytes,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved $fileName to Downloads!')),
      );
    } catch (e) {
      print("Error saving file: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving to Downloads: $e')),
      );
    }
  }

  Future<void> _appendScanToCsv(String type, String value) async {
    if (_sessionFilePath == null) return;

    final now = DateTime.now();
    final day = _weekdayName(now.weekday);
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.csv';
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    final safe = value.replaceAll('"', '""');
    _sessionIndex++;

    final line = '$_sessionIndex,$day,$date,$time,$type,"$safe"\n';
    final file = File(_sessionFilePath!);
    await file.writeAsString(line, mode: FileMode.append, flush: true);
  }

  String _weekdayName(int weekday) {
    switch (weekday) {
      case DateTime.monday: return 'Monday';
      case DateTime.tuesday: return 'Tuesday';
      case DateTime.wednesday: return 'Wednesday';
      case DateTime.thursday: return 'Thursday';
      case DateTime.friday: return 'Friday';
      case DateTime.saturday: return 'Saturday';
      case DateTime.sunday: return 'Sunday';
      default: return '';
    }
  }

  // ---------------------- UI + SCANNING ----------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); 
          },
        ),
        title: const Text('Scan Code'),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),

      body: Stack(
        children: [
          // 🔹 Dark overlay background
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.55),
            ),
          ),

          // 🔹 Main Content
          Column(
            children: [
              // Top Instruction
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                color: Colors.black,
                child: const Text(
                  'Align QR / Barcode inside the frame',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
              
              // Scanner Area
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    MobileScanner(
                      onDetect: (capture) async {
                        final barcodes = capture.barcodes;
                        if (barcodes.isEmpty) return;

                        final bc = barcodes.first;
                        final raw = bc.rawValue ?? '';
                        if (raw.isEmpty) return;

                        final now = DateTime.now();
                        if (_scannedCode != null &&
                            _scannedCode == raw &&
                            _lastScannedAt != null) {
                          final diff =
                              now.difference(_lastScannedAt!).inMilliseconds;
                          if (diff < _duplicateWindowMs) return;
                        }

                        final fmt = bc.format != null
                            ? bc.format.toString().split('.').last
                            : 'unknown';

                        setState(() {
                          _scannedCode = raw;
                          _scannedFormat = fmt;
                          _lastScannedAt = now;
                        });

                        await _player.play(AssetSource('sounds/scan_beep.mp3'));
                        HapticFeedback.mediumImpact();

                        if (_sessionActive) {
                          await _appendScanToCsv("QR", raw);
                        }
                      },
                    ),

                    // 🔥 GREEN SCAN LINE ANIMATION
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return AnimatedBuilder(
                          animation: _scanLineAnimation,
                          builder: (context, child) {
                            return Align(
                              alignment: _scanLineAnimation.value,
                              child: Container(
                                height: 2,
                                margin: const EdgeInsets.symmetric(horizontal: 30),
                                decoration: BoxDecoration(
                                  color: Colors.greenAccent,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.greenAccent.withOpacity(0.8),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                  ],
                ),
              ),

              // Bottom Info Area
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: (_scannedCode != null)
                      ? SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _sessionActive ? Colors.green : Colors.red,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _sessionActive ? 'SESSION ACTIVE' : 'SESSION STOPPED',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              Text(
                                'Format: ${_scannedFormat ?? "unknown"}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _scannedCode!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : const Center(
                          child: Text(
                            'Align code inside frame',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: const BoxDecoration(
            color: Colors.black,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // START
              ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onPressed: _sessionActive ? null : _startSession,
              ),

              // STOP
              ElevatedButton.icon(
                icon: const Icon(Icons.stop),
                label: const Text('Stop'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onPressed: _sessionActive ? _stopSession : null,
              ),

              // OCR (TEXT SCAN)
              ElevatedButton.icon(
                icon: const Icon(Icons.text_snippet),
                label: const Text('Text'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5E2EFF),
                  foregroundColor: Colors.white, // 👈 TEXT + ICON COLOR
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),

                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ScanTextOCR(
                        onTextScanned: (text) async {
                          
                          // 1. UPDATE THE UI TO SHOW SCANNED TEXT
                          setState(() {
                            _scannedCode = text;
                            _scannedFormat = "OCR TEXT";
                            _lastScannedAt = DateTime.now();
                          });

                          // 2. SAVE IF SESSION IS ACTIVE
                          if (_sessionActive) {
                            await _appendScanToCsv("TEXT", text);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Text saved to CSV!')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Text scanned (Session not active)')),
                            );
                          }
                        },
                      ),

                    ),
                  );
                },
              ),

              // DOWNLOAD CSV
              if (!_sessionActive && _sessionFilePath != null)
                ElevatedButton.icon(
                  icon: const Icon(Icons.download),
                  label: const Text('CSV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onPressed: _exportCsvToDownloads,
                ),
            ],
          ),

        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'scan_qr_code.dart';
import 'generate_qr_code.dart';




class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/image/scanbg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topLeft,
            ),
          ),

          // Dark overlay (for modern look)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black26,
                    Colors.black54,
                  ],
                ),
              ),
            ),
          ),



          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // 👈 THIS FIXES IT
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Industrial Code Scanner',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 4), // 👈 small gap

                const Text(
                  'QR • Barcode • Data Capture',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30), // 👈 space before buttons

                const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 90,
                  color: Colors.white,
                ),


                // BUTTONS COLUMN
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child:


                Column(
                  children: [
                    SizedBox(
                      width: 260,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('Start Scanning'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ScanQRCode()),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: 260,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.qr_code),
                        label: const Text('Generate QR Code'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const GenerateQRCode()),
                           );
                        },
                      ),
                    ),
                  ],
                ),


            ),

                Positioned(
                  bottom: 16, // safe spacing from screen edge
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Scan • Generate • Store',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ),
               const SizedBox(height: 40),



              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: const [
                    Text(
                      '© 2025 VisionSphere',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Developed by Siddhesh Patil',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'siddheshpatil3915@gmail.com',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                      ),
                    ),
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

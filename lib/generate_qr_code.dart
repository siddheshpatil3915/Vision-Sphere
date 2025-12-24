import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class GenerateQRCode extends StatefulWidget {
  const GenerateQRCode({Key? key}) : super(key: key);

  @override
  _GenerateQRCodeState createState() => _GenerateQRCodeState();
}
class _GenerateQRCodeState extends State<GenerateQRCode> {


  TextEditingController urlController = TextEditingController();
  String _qrData = '';



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate QR'),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const SizedBox(height: 30),

            // QR Preview Card
            if (_qrData.isNotEmpty)

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: _qrData,
                  size: 220,
                ),

              ),

            const SizedBox(height: 30),

            // Input Field
            TextField(
              controller: urlController,
              decoration: InputDecoration(
                labelText: 'Enter text / URL',
                hintText: 'Example: JSW Steel Coil ID',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                prefixIcon: const Icon(Icons.text_fields),
              ),

            ),

            const SizedBox(height: 25),

            // Generate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple, // button color
                  foregroundColor: Colors.white,       // 👈 TEXT + ICON COLOR
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  if (urlController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter text')),
                    );
                    return;
                  }

                  setState(() {
                    _qrData = urlController.text.trim();
                  });
                },
                child: const Text('Generate QR Code'),
              ),

            ),
          ],
        ),
      ),

    );
  }
}


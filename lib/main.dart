import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() {
  runApp(AadhaarScannerApp());
}

class AadhaarScannerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AadhaarScanner(),
    );
  }
}

class AadhaarScanner extends StatefulWidget {
  @override
  _AadhaarScannerState createState() => _AadhaarScannerState();
}

class _AadhaarScannerState extends State<AadhaarScanner> {
  final ImagePicker _picker = ImagePicker();
  final textRecognizer = TextRecognizer();
  String extractedData = 'No Data Extracted';

  Future<void> openCamera() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      processImage(File(pickedFile.path));
    }
  }

  Future<void> processImage(File imageFile) async {
    final InputImage inputImage = InputImage.fromFile(imageFile);
    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);

    setState(() {
      extractedData = parseAadhaarData(recognizedText.text);
    });
  }

  String parseAadhaarData(String text) {
    RegExp nameRegExp = RegExp(r'([A-Z][a-z]+(?:\s[A-Z][a-z]+)*)');
    RegExp aadharRegExp = RegExp(r'\b\d{4}\s\d{4}\s\d{4}\b');
    RegExp dobRegExp = RegExp(r'\b\d{2}/\d{2}/\d{4}\b');

    String name = nameRegExp.firstMatch(text)?.group(0) ?? 'Not Found';
    String aadhaarNumber = aadharRegExp.firstMatch(text)?.group(0) ?? 'Not Found';
    String dob = dobRegExp.firstMatch(text)?.group(0) ?? 'Not Found';

    return 'Name: $name\nAadhaar: $aadhaarNumber\nDOB: $dob';
  }

  @override
  void dispose() {
    textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Aadhaar Scanner')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: openCamera,
            child: Text('Open Camera'),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              extractedData,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:animate_do/animate_do.dart';
import 'package:animated_background/animated_background.dart';


const Color primaryColor = Colors.blue;
const Color backgroundColor = Color(0xFFE3F2FD); // Light blue
const Color successColor = Colors.lightBlueAccent;
const Color errorColor = Colors.redAccent;
const Color boxShadowColor = Colors.black12;

class UpLoadImage extends StatefulWidget {
  const UpLoadImage({super.key});

  @override
  _UpLoadImageState createState() => _UpLoadImageState();
}

class _UpLoadImageState extends State<UpLoadImage>
    with TickerProviderStateMixin {
  Uint8List? _imageData;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  String? _result;
  String? _fileName;

  Future<void> _pickImage(ImageSource source) async {
    if (kIsWeb) {
      final uploadInput = html.FileUploadInputElement()..accept = 'image/*';
      uploadInput.click();
      uploadInput.onChange.listen((event) {
        final file = uploadInput.files?.first;
        if (file != null) {
          _fileName = file.name;
          final reader = html.FileReader();
          reader.readAsArrayBuffer(file);
          reader.onLoadEnd.listen((event) {
            setState(() {
              _imageData = reader.result as Uint8List;
            });
          });
        }
      });
    } else {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageData = bytes;
          _fileName = pickedFile.name;
        });
      }
    }
  }

  Future<void> _uploadImage() async {
    if (_imageData == null || _fileName == null) {
      _showSnackBar('Please select an image first');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('http://localhost:52773'),
      );

      request.files.add(http.MultipartFile.fromBytes(
        'image',
        _imageData!,
        filename: _fileName!,
      ));

      final response = await request.send();
      final responseData = await http.Response.fromStream(response);

      setState(() {
        _result = response.statusCode == 200
            ? jsonDecode(responseData.body)['result'] ?? 'No result'
            : 'Error: Failed to upload image';
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildTitle() => FadeInDown(
        child: const Text(
          'Upload Chest X-Ray Image',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
          textAlign: TextAlign.center,
        ),
      );

  Widget _buildImagePreview() => ZoomIn(
        child: Container(
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: primaryColor, width: 2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: boxShadowColor,
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: _imageData == null
              ? const Center(
                  child: Icon(
                    Icons.image,
                    size: 100,
                    color: primaryColor,
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.memory(_imageData!, fit: BoxFit.cover),
                ),
        ),
      );

  Widget _buildButtons() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          BounceInLeft(
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Gallery'),
            ),
          ),
          if (!kIsWeb)
            BounceInRight(
              child: ElevatedButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
            ),
        ],
      );

  Widget _buildAnalyzeButton() => FadeInUp(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: primaryColor),
              )
            : ElevatedButton(
                onPressed: _uploadImage,
                child: const Text('Analyze X-Ray'),
              ),
      );

  Widget _buildResultMessage() {
    if (_result == null) return const SizedBox.shrink();
    final isError = _result!.toLowerCase().contains('error');
    return SlideInUp(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isError ? errorColor.withOpacity(0.1) : successColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          _result!,
          style: TextStyle(
            fontSize: 18,
            color: isError ? errorColor : primaryColor,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('COVID-19 X-Ray Detector'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: primaryColor,
      ),
      body: AnimatedBackground(
        vsync: this,
        behaviour: RandomParticleBehaviour(
          options: const ParticleOptions(
            baseColor: primaryColor,
            spawnMinSpeed: 20.0,
            spawnMaxSpeed: 50.0,
            spawnMinRadius: 10,
            spawnMaxRadius: 100,
            particleCount: 50,
            image: Image(
              image: AssetImage('asset/Gene-therapy-products-scaled.jpg'),
            ),
          ),
        ),
        child: Container(
          color: backgroundColor.withOpacity(0.1),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 20),
                    _buildImagePreview(),
                    const SizedBox(height: 20),
                    _buildButtons(),
                    const SizedBox(height: 20),
                    _buildAnalyzeButton(),
                    const SizedBox(height: 20),
                    _buildResultMessage(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

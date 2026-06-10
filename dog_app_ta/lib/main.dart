import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui; 
import 'dart:convert';
import 'dart:io';

late List<CameraDescription> _cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _cameras = await availableCameras();
  runApp(const DogApp());
}

class DogApp extends StatelessWidget {
  const DogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bite Prevention',
      theme: ThemeData(
        fontFamily: 'Roboto', 
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
      ),
      home: const DogEmotionScreen(),
    );
  }
}

class DogEmotionScreen extends StatefulWidget {
  const DogEmotionScreen({super.key});
  @override
  State<DogEmotionScreen> createState() => _DogEmotionScreenState();
}

class _DogEmotionScreenState extends State<DogEmotionScreen> {
  CameraController? controller;
  final ImagePicker _picker = ImagePicker();

  int currentStep = 0;
  String emotion = "";
  String confidence = "";
  bool isProcessing = false;
  File? capturedImage;
  List<dynamic> detections = [];

  String uiInference = "-";
  String uiNetwork = "-";
  String uiTotal = "-";

  final String apiURL = "https://husklike-lucia-radiative.ngrok-free.dev/predict";

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _initCamera() {
    controller = CameraController(_cameras[0], ResolutionPreset.high, enableAudio: false);
    controller!.initialize().then((_) async {
      if (!mounted) return;
      await controller!.setFlashMode(FlashMode.off);
      setState(() {});
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> processImage(File imageFile) async {
    Stopwatch stopwatch = Stopwatch()..start();

    setState(() {
      isProcessing = true;
      detections = [];
      capturedImage = imageFile;
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiURL));
      request.headers['ngrok-skip-browser-warning'] = 'true';
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      stopwatch.stop();
      int totalEndToEnd = stopwatch.elapsedMilliseconds;

      var decoded = json.decode(responseData);

      if (decoded['results'] != null && decoded['results'].isNotEmpty) {
        double serverTotal = decoded['latency']['server_total'];
        double infTime = decoded['latency']['inference'];

        setState(() {
          emotion = decoded['results'][0]['emotion'].toString().toLowerCase();
          confidence = (decoded['results'][0]['confidence'] * 100).toStringAsFixed(0);
          detections = decoded['results'];

          uiInference = "${infTime.toStringAsFixed(2)} ms";
          uiTotal = "$totalEndToEnd ms";
          uiNetwork = "${(totalEndToEnd - serverTotal).toStringAsFixed(2)} ms";
          currentStep = 2;
        });

        // Haptic Feedback
        if (emotion == "angry") {
          HapticFeedback.vibrate();
        } else if (emotion == "alert") {
          HapticFeedback.vibrate();
        }
      } else {
        _showError("Tidak ada anjing terdeteksi.");
      }
    } catch (e) {
      _showError("Koneksi ke server gagal.");
    } finally {
      setState(() => isProcessing = false);
    }
  }

  Future<void> captureImage() async {
    if (!controller!.value.isInitialized) return;
    try {
      final image = await controller!.takePicture();
      processImage(File(image.path));
    } catch (e) {
      _showError("Gagal mengambil gambar.");
    }
  }

  Future<void> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) processImage(File(image.path));
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Color _getThemeColor() {
    if (emotion == "angry") return const Color(0xFFE53935); // Merah Elegan
    if (emotion == "alert") return const Color(0xFFFB8C00); // Oranye Elegan
    if (emotion == "happy") return const Color(0xFF43A047); // Hijau Elegan
    return Colors.blueGrey;
  }

  String _getAdviceText() {
    if (emotion == "angry") return "BAHAYA: Jangan lakukan kontak mata. Jaga jarak secara perlahan.";
    if (emotion == "alert") return "WASPADA: Anjing sedang tegang. Hindari gerakan tiba-tiba.";
    return "AMAN: Anjing dalam kondisi rileks.";
  }

  IconData _getEmotionIcon() {
    if (emotion == "angry") return Icons.gavel_rounded;
    if (emotion == "alert") return Icons.warning_amber_rounded;
    return Icons.check_circle_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Latar belakang off-white
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (currentStep == 0) return _welcomeView();
    if (currentStep == 1) return _analysisView();
    return _resultView();
  }

  // =========================================
  // 1. WELCOME VIEW (CLEAN DESIGN)
  // =========================================
  Widget _welcomeView() {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, spreadRadius: 5)
                  ],
                ),
                child: const Icon(Icons.pets_rounded, size: 80, color: Color(0xFF2C3E50)),
              ),
              const SizedBox(height: 40),
              const Text(
                "Dog Emotion\nScanner",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF2C3E50), height: 1.2),
              ),
              const SizedBox(height: 15),
              const Text(
                "Bite Prevention Early Warning System",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.blueGrey, letterSpacing: 0.5),
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C3E50),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => setState(() => currentStep = 1),
                  child: const Text("Start Scanner", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================
  // 2. CAMERA / ANALYSIS VIEW (GLASSMORPHISM)
  // =========================================
  Widget _analysisView() {
    return Stack(
      children: [
        if (controller != null && controller!.value.isInitialized)
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller!.value.previewSize?.height ?? 1,
                height: controller!.value.previewSize?.width ?? 1,
                child: CameraPreview(controller!),
              ),
            ),
          ),
        
        // Overlay Loading
        if (isProcessing)
          Container(
            color: Colors.black54,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 15),
                  Text("Analyzing DogFACS...", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),

        // Panel Bawah (Glassmorphism Effect)
        if (!isProcessing)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40, left: 30, right: 30),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 28),
                          onPressed: pickFromGallery,
                        ),
                        GestureDetector(
                          onTap: captureImage,
                          child: Container(
                            height: 65,
                            width: 65,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              color: Colors.white.withOpacity(0.2),
                            ),
                            child: const Center(
                              child: CircleAvatar(radius: 26, backgroundColor: Colors.white),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 30),
                          onPressed: () => setState(() => currentStep = 0),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // =========================================
  // 3. RESULT VIEW (CLEAN CARD DESIGN)
  // =========================================
  Widget _resultView() {
    Color themeColor = _getThemeColor();
    bool isSafe = emotion == "happy";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Detection Result", style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF2C3E50),
      ),
      body: SingleChildScrollView(
       physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // BANNER WARNING (ANIMATED)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: themeColor.withOpacity(0.5), width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(_getEmotionIcon(), color: themeColor, size: 32),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSafe ? "ALL CLEAR" : "WARNING!",
                            style: TextStyle(color: themeColor, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getAdviceText(),
                            style: const TextStyle(color: Color(0xFF2C3E50), fontSize: 13, height: 1.4),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // GAMBAR RESULT DENGAN BOUNDING BOX
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, spreadRadius: 2)],
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (capturedImage != null)
                            Image.file(capturedImage!, fit: BoxFit.cover, width: double.infinity, height: 320),
                          CustomPaint(
                            size: const Size(double.infinity, 320), // Sesuaikan ukuran
                            painter: BoundingBoxPainter(detections, themeColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          emotion.toUpperCase(),
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: themeColor),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$confidence%",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // LOG PERFORMA (CARD)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("SYSTEM PERFORMANCE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey, letterSpacing: 1)),
                    const SizedBox(height: 15),
                    _perfRow(Icons.memory_rounded, "Inference (M5 Pro)", uiInference),
                    _perfRow(Icons.cloud_sync_rounded, "Network Delay", uiNetwork),
                    _perfRow(Icons.timer_rounded, "Total Latency", uiTotal, isTotal: true),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // TOMBOL KEMBALI
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text("Scan Another Dog", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C3E50),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: () => setState(() => currentStep = 1),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _perfRow(IconData icon, String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: isTotal ? Colors.blueAccent : Colors.blueGrey),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(fontSize: 14, color: isTotal ? Colors.black87 : Colors.black54, fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isTotal ? Colors.blueAccent : const Color(0xFF2C3E50)),
          ),
        ],
      ),
    );
  }
}

// Bounding Box Tetap Sama, Hanya Penyesuaian Style Sedikit
class BoundingBoxPainter extends CustomPainter {
  final List<dynamic> detections;
  final Color boxColor;
  BoundingBoxPainter(this.detections, this.boxColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = boxColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    
    // Tambahan background tipis di dalam kotak agar fokus
    final bgPaint = Paint()
      ..color = boxColor.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    for (var det in detections) {
      List<dynamic> bbox = det['bbox'];
      final rect = Rect.fromLTRB(
        bbox[0] * size.width, 
        bbox[1] * size.height, 
        bbox[2] * size.width, 
        bbox[3] * size.height
      );
      
      canvas.drawRect(rect, bgPaint); 
      canvas.drawRect(rect, paint); 
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
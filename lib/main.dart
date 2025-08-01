import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// --- Modelo para la base de conocimiento ---
class KnowledgeEntry {
  final String id;
  final String title;
  final String category;
  final String description;
  final String content;
  final List<String> symptoms;
  final List<String> treatments;
  final String? imagePath;
  final DateTime createdAt;
  
  KnowledgeEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.content,
    required this.symptoms,
    required this.treatments,
    this.imagePath,
    required this.createdAt,
  });
  
  factory KnowledgeEntry.fromJson(Map<String, dynamic> json) {
    return KnowledgeEntry(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      description: json['description'],
      content: json['content'],
      symptoms: List<String>.from(json['symptoms']),
      treatments: List<String>.from(json['treatments']),
      imagePath: json['imagePath'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'content': content,
      'symptoms': symptoms,
      'treatments': treatments,
      'imagePath': imagePath,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}

// --- Modelo para estadísticas del dashboard ---
class DashboardStats {
  final int totalAnalyses;
  final int healthyPlants;
  final int diseasedPlants;
  final int totalTreatments;
  final Map<String, int> diseaseFrequency;
  final Map<String, int> severityDistribution;
  final double averageConfidence;
  final int analysesThisWeek;
  final int analysesThisMonth;
  
  DashboardStats({
    required this.totalAnalyses,
    required this.healthyPlants,
    required this.diseasedPlants,
    required this.totalTreatments,
    required this.diseaseFrequency,
    required this.severityDistribution,
    required this.averageConfidence,
    required this.analysesThisWeek,
    required this.analysesThisMonth,
  });
}

// --- Modelo para análisis múltiple ---
class BatchAnalysis {
  final String id;
  final List<String> imagePaths;
  final List<Map<String, dynamic>> analysisResults;
  final DateTime createdAt;
  final String notes;
  
  BatchAnalysis({
    required this.id,
    required this.imagePaths,
    required this.analysisResults,
    required this.createdAt,
    required this.notes,
  });
  
  factory BatchAnalysis.fromJson(Map<String, dynamic> json) {
    return BatchAnalysis(
      id: json['id'],
      imagePaths: List<String>.from(json['imagePaths']),
      analysisResults: List<Map<String, dynamic>>.from(json['analysisResults']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      notes: json['notes'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePaths': imagePaths,
      'analysisResults': analysisResults,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'notes': notes,
    };
  }
}

// --- Modelo de Datos para la Imagen y su Análisis ---
class PlantAnalysis {
  final String imagePath;
  final Map<String, dynamic> analysisData;
  List<TreatmentRecord> treatmentHistory;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final DateTime createdAt;

  PlantAnalysis({
    required this.imagePath, 
    required this.analysisData,
    List<TreatmentRecord>? treatmentHistory,
    this.latitude,
    this.longitude,
    this.locationName,
    DateTime? createdAt,
  }) : treatmentHistory = treatmentHistory ?? [],
       createdAt = createdAt ?? DateTime.now();

  factory PlantAnalysis.fromJson(Map<String, dynamic> json) {
    return PlantAnalysis(
      imagePath: json['imagePath'],
      analysisData: json['analysisData'],
      treatmentHistory: (json['treatmentHistory'] as List<dynamic>?)
          ?.map((e) => TreatmentRecord.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      locationName: json['locationName'],
      createdAt: json['createdAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imagePath': imagePath,
      'analysisData': analysisData,
      'treatmentHistory': treatmentHistory.map((e) => e.toJson()).toList(),
      'latitude': latitude,
      'longitude': longitude,
      'locationName': locationName,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}

// --- Modelo para el historial de tratamientos ---
class TreatmentRecord {
  final String treatment;
  final String notes;
  final DateTime date;
  final String? followUpImagePath;
  
  TreatmentRecord({
    required this.treatment,
    required this.notes,
    required this.date,
    this.followUpImagePath,
  });
  
  factory TreatmentRecord.fromJson(Map<String, dynamic> json) {
    return TreatmentRecord(
      treatment: json['treatment'],
      notes: json['notes'],
      date: DateTime.fromMillisecondsSinceEpoch(json['date']),
      followUpImagePath: json['followUpImagePath'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'treatment': treatment,
      'notes': notes,
      'date': date.millisecondsSinceEpoch,
      'followUpImagePath': followUpImagePath,
    };
  }
}

// --- Servicio de notificaciones ---
class NotificationService {
  // Temporalmente deshabilitado las notificaciones
  // static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  //     FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Temporalmente deshabilitado
    print('NotificationService: Inicialización temporalmente deshabilitada');
    return;
    
    // const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    // const iosSettings = DarwinInitializationSettings(
    //   requestAlertPermission: true,
    //   requestBadgePermission: true,
    //   requestSoundPermission: true,
    // );
    
    // const initSettings = InitializationSettings(
    //   android: androidSettings,
    //   iOS: iosSettings,
    // );

    // await _notificationsPlugin.initialize(initSettings);
  }

  static Future<void> showInstantNotification(String title, String body) async {
    // Temporalmente deshabilitado - mostrar en consola en su lugar
    print('NOTIFICACIÓN: $title - $body');
    return;
    
    // const androidDetails = AndroidNotificationDetails(
    //   'plant_alerts',
    //   'Alertas de Plantas',
    //   channelDescription: 'Alertas inmediatas sobre plantas',
    //   importance: Importance.high,
    //   priority: Priority.high,
    // );

    // const iosDetails = DarwinNotificationDetails(
    //   presentAlert: true,
    //   presentBadge: true,
    //   presentSound: true,
    // );

    // const notificationDetails = NotificationDetails(
    //   android: androidDetails,
    //   iOS: iosDetails,
    // );

    // await _notificationsPlugin.show(
    //   0,
    //   title,
    //   body,
    //   notificationDetails,
    // );
  }
}

// --- Servicio de conocimiento y datos predefinidos ---
class KnowledgeService {
  static List<KnowledgeEntry> getDefaultKnowledgeBase() {
    return [
      KnowledgeEntry(
        id: '1',
        title: 'Mancha Negra de las Rosas',
        category: 'Hongos',
        description: 'Enfermedad fúngica común que afecta las hojas de las rosas',
        content: 'La mancha negra es causada por el hongo Diplocarpon rosae. Se caracteriza por manchas negras circulares en las hojas que gradualmente se vuelven amarillas y caen.',
        symptoms: ['Manchas negras circulares', 'Hojas amarillentas', 'Defoliación prematura'],
        treatments: ['Fungicida específico', 'Eliminación de hojas afectadas', 'Mejora de ventilación'],
        createdAt: DateTime.now(),
      ),
      KnowledgeEntry(
        id: '2',
        title: 'Pulgones',
        category: 'Plagas',
        description: 'Pequeños insectos que se alimentan de la savia de las plantas',
        content: 'Los pulgones son insectos pequeños de cuerpo blando que se alimentan chupando la savia. Pueden ser verdes, negros, rojos o blancos.',
        symptoms: ['Hojas curvadas', 'Sustancia pegajosa (melaza)', 'Crecimiento atrofiado'],
        treatments: ['Jabón insecticida', 'Aceite de neem', 'Introducción de mariquitas'],
        createdAt: DateTime.now(),
      ),
      KnowledgeEntry(
        id: '3',
        title: 'Deficiencia de Nitrógeno',
        category: 'Nutrición',
        description: 'Falta de nitrógeno en el suelo que afecta el crecimiento',
        content: 'El nitrógeno es esencial para el crecimiento de las hojas y la producción de clorofila. Su deficiencia se manifiesta principalmente en las hojas más viejas.',
        symptoms: ['Hojas amarillas (clorosis)', 'Crecimiento lento', 'Hojas pequeñas'],
        treatments: ['Fertilizante rico en nitrógeno', 'Compost', 'Abono orgánico'],
        createdAt: DateTime.now(),
      ),
      KnowledgeEntry(
        id: '4',
        title: 'Roya',
        category: 'Hongos',
        description: 'Enfermedad fúngica que produce pústulas oxidadas',
        content: 'La roya es causada por varios hongos que producen esporas de color naranja, amarillo o marrón en las hojas.',
        symptoms: ['Pústulas naranjas/amarillas', 'Manchas en el envés de hojas', 'Defoliación'],
        treatments: ['Fungicida preventivo', 'Eliminación de partes afectadas', 'Reducir humedad'],
        createdAt: DateTime.now(),
      ),
      KnowledgeEntry(
        id: '5',
        title: 'Cochinillas',
        category: 'Plagas',
        description: 'Insectos escamosos que se adhieren a tallos y hojas',
        content: 'Las cochinillas son insectos pequeños que se protegen con una cubierta cerosa blanca o marrón.',
        symptoms: ['Manchas blancas algodonosas', 'Hojas amarillentas', 'Melaza pegajosa'],
        treatments: ['Alcohol isopropílico', 'Aceite mineral', 'Insecticida sistémico'],
        createdAt: DateTime.now(),
      ),
    ];
  }
}

// --- Servicio de API con Conexión Real a Gemini ---
class ApiService {
  // --- IMPORTANTE: Tu clave de API de Gemini ---
  final String _apiKey = 'AIzaSyDZqj4iLhuLGMPGwk9XTN42NCXDJ3852rY'; // Tu clave ya está aquí.

  Future<Map<String, dynamic>> analyzeImage(File image) async {
    // URL del endpoint de la API de Gemini con el modelo que funciona
// Después (modelo recomendado y estable)
final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey');
    final imageBytes = await image.readAsBytes();
    final base64Image = base64Encode(imageBytes);

    // Prompt simplificado y más directo para mejor respuesta
    final prompt = """
Eres un experto en fitopatología. Analiza esta imagen de planta y responde ÚNICAMENTE con un objeto JSON válido:

{
  "plantName": "nombre científico y común (ej: Rosa damascena - Rosa)",
  "diagnosis": "diagnóstico específico (ej: Roya negra, Pulgones, Deficiencia de nitrógeno, Saludable)",
  "confidence": 0.85,
  "recommendation": "tratamiento específico en máximo 2 frases",
  "severity": "leve",
  "symptoms": "síntomas principales observados"
}

Examina: hojas (manchas, color, forma), tallos, flores, signos de plagas, hongos o deficiencias.
RESPONDE SOLO EL JSON, SIN TEXTO ADICIONAL.
    """;

    final payload = jsonEncode({
      "contents": [
        {
          "parts": [
            {"text": prompt},
            {
              "inline_data": {
                "mime_type": "image/jpeg",
                "data": base64Image,
              }
            }
          ]
        }
      ]
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': 'PlantasApp/1.0',
        },
        body: payload,
      ).timeout(const Duration(seconds: 30)); // Timeout de 30 segundos

      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        
        // Verificación más robusta de la respuesta
        if (responseBody['candidates'] != null && 
            responseBody['candidates'].isNotEmpty) {
          
          final candidate = responseBody['candidates'][0];
          
          if (candidate['content'] != null && 
              candidate['content']['parts'] != null && 
              candidate['content']['parts'].isNotEmpty) {
            
            final content = candidate['content']['parts'][0]['text'];
            debugPrint("Contenido de Gemini: $content");
            
            // Limpiar el contenido antes de parsearlo
            String cleanContent = content.trim();
            
            // Remover posibles marcadores de código si existen
            if (cleanContent.startsWith('```json')) {
              cleanContent = cleanContent.replaceFirst('```json', '').trim();
            }
            if (cleanContent.endsWith('```')) {
              cleanContent = cleanContent.substring(0, cleanContent.length - 3).trim();
            }
            
            try {
              final parsedData = jsonDecode(cleanContent) as Map<String, dynamic>;
              
              // Validar que todos los campos requeridos existan
              return {
                'plantName': parsedData['plantName'] ?? 'Planta no identificada',
                'diagnosis': parsedData['diagnosis'] ?? 'Diagnóstico no disponible',
                'confidence': (parsedData['confidence'] is num) ? parsedData['confidence'] : 0.5,
                'recommendation': parsedData['recommendation'] ?? 'No hay recomendaciones disponibles',
                'severity': parsedData['severity'] ?? 'No especificada',
                'symptoms': parsedData['symptoms'] ?? 'No se identificaron síntomas específicos',
              };
              
            } catch (e) {
              debugPrint("Error al parsear JSON: $e");
              debugPrint("Contenido que falló: $cleanContent");
              return _buildErrorResponse('La respuesta de Gemini no tiene formato JSON válido. Intenta con otra imagen.');
            }
          }
        }
        
        // Si llegamos aquí, la respuesta no tiene el formato esperado
        return _buildErrorResponse('Gemini no devolvió contenido válido. Puede ser por restricciones de contenido.');
        
      } else {
        debugPrint("Error HTTP: ${response.statusCode}");
        debugPrint("Cuerpo del error: ${response.body}");
        
        // Manejo específico de errores comunes
        if (response.statusCode == 429) {
          return _buildErrorResponse('Límite de solicitudes excedido. Espera un momento e intenta nuevamente.');
        } else if (response.statusCode == 400) {
          return _buildErrorResponse('Solicitud inválida. Verifica que la imagen sea válida.');
        } else if (response.statusCode == 403) {
          return _buildErrorResponse('Clave de API inválida o sin permisos.');
        } else {
          return _buildErrorResponse('Error del servidor (${response.statusCode}). Intenta más tarde.');
        }
      }
    } catch (e) {
      debugPrint("Error de conexión: $e");
      
      // Mensajes específicos según el tipo de error
      String errorMessage;
      if (e.toString().contains('SocketException')) {
        errorMessage = 'Sin conexión a internet. Verifica tu conexión Wi-Fi o datos móviles.';
      } else if (e.toString().contains('TimeoutException')) {
        errorMessage = 'Tiempo de espera agotado. Verifica tu conexión e intenta nuevamente.';
      } else if (e.toString().contains('HandshakeException')) {
        errorMessage = 'Error de seguridad SSL. Verifica la fecha/hora de tu dispositivo.';
      } else {
        errorMessage = 'Error de conexión desconocido. Verifica tu internet e intenta nuevamente.';
      }
      
      return _buildErrorResponse(errorMessage);
    }
  }

  Map<String, dynamic> _buildErrorResponse(String message) {
    return {
      'plantName': 'Error en el Análisis',
      'diagnosis': message,
      'confidence': 0.0,
      'recommendation': 'Verifica tu conexión a internet, que tu clave de API sea correcta y no esté restringida.',
      'severity': 'N/A',
      'symptoms': 'No se pudieron analizar los síntomas',
    };
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Detector de enfermedades',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const MyHomePage(title: 'Detector de enfermedades'),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeIn,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_florist,
                size: 100,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Unidad educativa Santa Teresita 3',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'Tecnico medio',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  List<PlantAnalysis> _plantAnalyses = [];
  List<PlantAnalysis> _filteredAnalyses = [];
  List<BatchAnalysis> _batchAnalyses = [];
  List<KnowledgeEntry> _knowledgeBase = [];
  bool _isLoading = false;
  
  // Variables para búsqueda y filtros
  String _searchQuery = '';
  String _selectedSeverityFilter = 'Todos';
  String _selectedDiagnosisFilter = 'Todos';
  final TextEditingController _searchController = TextEditingController();
  
  // Variables para navegación
  int _currentIndex = 0;
  late TabController _tabController;
  
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadSavedAnalyses();
    _loadKnowledgeBase();
  }

  Future<void> _loadSavedAnalyses() async {
    final appDir = await getApplicationDocumentsDirectory();
    final files = appDir.listSync();
    List<PlantAnalysis> analyses = [];

    for (var entity in files) {
      if (entity.path.endsWith('.json') && !entity.path.contains('knowledge')) {
        try {
          final jsonFile = File(entity.path);
          final jsonString = await jsonFile.readAsString();
          final analysis = PlantAnalysis.fromJson(jsonDecode(jsonString));
          analyses.add(analysis);
        } catch (e) {
          debugPrint("Error al leer el archivo JSON: $e");
        }
      }
    }
    
    analyses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    if (mounted) {
      setState(() {
        _plantAnalyses = analyses;
        _filteredAnalyses = analyses; // Inicializar lista filtrada
      });
    }
  }

  void _loadKnowledgeBase() {
    setState(() {
      _knowledgeBase = KnowledgeService.getDefaultKnowledgeBase();
    });
  }

  Future<void> _showImageSourceDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar imagen'),
        content: const Text('¿Desde dónde quieres obtener la imagen de la planta?'),
        actions: [
          TextButton(
            child: const Text('Galería'),
            onPressed: () {
              Navigator.of(context).pop();
              _pickAndAnalyzeImage(ImageSource.gallery);
            },
          ),
          TextButton(
            child: const Text('Cámara'),
            onPressed: () {
              Navigator.of(context).pop();
              _pickAndAnalyzeImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndAnalyzeImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 70, maxWidth: 800);
    if (pickedFile == null) return;

    setState(() { _isLoading = true; });

    try {
      // Obtener ubicación
      Position? position;
      String? locationName;
      
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        
        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 10),
          );
          locationName = 'Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}';
        }
      } catch (e) {
        debugPrint("Error obteniendo ubicación: $e");
        // Continúa sin ubicación
      }

      final imageFile = File(pickedFile.path);
      final analysisData = await _apiService.analyzeImage(imageFile);

      final appDir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final imageFileName = '$timestamp.jpg';
      final jsonFileName = '$timestamp.json';
      
      final savedImagePath = path.join(appDir.path, imageFileName);
      await imageFile.copy(savedImagePath);

      final newAnalysis = PlantAnalysis(
        imagePath: savedImagePath, 
        analysisData: analysisData,
        latitude: position?.latitude,
        longitude: position?.longitude,
        locationName: locationName,
      );

      final jsonFile = File(path.join(appDir.path, jsonFileName));
      await jsonFile.writeAsString(jsonEncode(newAnalysis.toJson()));

      setState(() {
        _plantAnalyses.insert(0, newAnalysis);
        _filteredAnalyses.insert(0, newAnalysis);
        _isLoading = false;
      });

      // Mostrar notificación si hay una enfermedad detectada
      if (analysisData['diagnosis'] != null && !analysisData['diagnosis'].toString().toLowerCase().contains('saludable')) {
        await NotificationService.showInstantNotification(
          'Análisis Completado',
          'Se detectó: ${analysisData['diagnosis']}',
        );
      }
    } catch (e) {
      setState(() { _isLoading = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al analizar imagen: $e')),
        );
      }
    }
  }

  // Función para análisis múltiple de imágenes
  Future<void> _showBatchAnalysisDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Análisis Múltiple'),
          content: const Text('Selecciona múltiples imágenes para analizar de una vez.'),
          actions: [
            TextButton(
              child: const Text('Galería'),
              onPressed: () {
                Navigator.of(context).pop();
                _performBatchAnalysis();
              },
            ),
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performBatchAnalysis() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage(imageQuality: 70, maxWidth: 800);
    
    if (pickedFiles.isEmpty) return;

    setState(() { _isLoading = true; });

    try {
      List<String> imagePaths = [];
      List<Map<String, dynamic>> results = [];
      
      final appDir = await getApplicationDocumentsDirectory();
      final batchId = DateTime.now().millisecondsSinceEpoch.toString();
      
      for (int i = 0; i < pickedFiles.length; i++) {
        final imageFile = File(pickedFiles[i].path);
        final analysisData = await _apiService.analyzeImage(imageFile);
        
        // Guardar imagen
        final imageFileName = '${batchId}_$i.jpg';
        final savedImagePath = path.join(appDir.path, imageFileName);
        await imageFile.copy(savedImagePath);
        
        imagePaths.add(savedImagePath);
        results.add(analysisData);
        
        // Crear análisis individual también
        final individualAnalysis = PlantAnalysis(
          imagePath: savedImagePath,
          analysisData: analysisData,
        );
        
        final jsonFileName = '${batchId}_$i.json';
        final jsonFile = File(path.join(appDir.path, jsonFileName));
        await jsonFile.writeAsString(jsonEncode(individualAnalysis.toJson()));
        
        _plantAnalyses.insert(0, individualAnalysis);
        _filteredAnalyses.insert(0, individualAnalysis);
      }
      
      // Crear análisis por lotes
      final batchAnalysis = BatchAnalysis(
        id: batchId,
        imagePaths: imagePaths,
        analysisResults: results,
        createdAt: DateTime.now(),
        notes: 'Análisis múltiple de ${pickedFiles.length} imágenes',
      );
      
      _batchAnalyses.insert(0, batchAnalysis);
      
      setState(() { _isLoading = false; });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Análisis completado: ${pickedFiles.length} imágenes procesadas')),
        );
      }
    } catch (e) {
      setState(() { _isLoading = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error en análisis múltiple: $e')),
        );
      }
    }
  }

  // Función para calcular estadísticas del dashboard
  DashboardStats _calculateStats() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final monthAgo = now.subtract(const Duration(days: 30));
    
    int healthyCount = 0;
    int diseasedCount = 0;
    int totalTreatments = 0;
    int weekAnalyses = 0;
    int monthAnalyses = 0;
    double totalConfidence = 0.0;
    
    Map<String, int> diseaseFreq = {};
    Map<String, int> severityDist = {'leve': 0, 'moderada': 0, 'severa': 0};
    
    for (var analysis in _plantAnalyses) {
      final data = analysis.analysisData;
      final diagnosis = (data['diagnosis'] ?? '').toString().toLowerCase();
      final severity = (data['severity'] ?? '').toString().toLowerCase();
      final confidence = data['confidence'] ?? 0.0;
      
      totalConfidence += (confidence is num ? confidence.toDouble() : 0.0);
      totalTreatments += analysis.treatmentHistory.length;
      
      if (analysis.createdAt.isAfter(weekAgo)) weekAnalyses++;
      if (analysis.createdAt.isAfter(monthAgo)) monthAnalyses++;
      
      if (diagnosis.contains('saludable')) {
        healthyCount++;
      } else {
        diseasedCount++;
        diseaseFreq[diagnosis] = (diseaseFreq[diagnosis] ?? 0) + 1;
      }
      
      if (severityDist.containsKey(severity)) {
        severityDist[severity] = severityDist[severity]! + 1;
      }
    }
    
    return DashboardStats(
      totalAnalyses: _plantAnalyses.length,
      healthyPlants: healthyCount,
      diseasedPlants: diseasedCount,
      totalTreatments: totalTreatments,
      diseaseFrequency: diseaseFreq,
      severityDistribution: severityDist,
      averageConfidence: _plantAnalyses.isEmpty ? 0.0 : totalConfidence / _plantAnalyses.length,
      analysesThisWeek: weekAnalyses,
      analysesThisMonth: monthAnalyses,
    );
  }
  // Función para filtrar análisis
  void _filterAnalyses() {
    setState(() {
      _filteredAnalyses = _plantAnalyses.where((analysis) {
        final data = analysis.analysisData;
        
        // Filtro por búsqueda de texto
        final matchesSearch = _searchQuery.isEmpty ||
            (data['plantName'] ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (data['diagnosis'] ?? '').toLowerCase().contains(_searchQuery.toLowerCase());
        
        // Filtro por severidad
        final matchesSeverity = _selectedSeverityFilter == 'Todos' ||
            (data['severity'] ?? '').toLowerCase() == _selectedSeverityFilter.toLowerCase();
        
        // Filtro por tipo de diagnóstico
        final matchesDiagnosis = _selectedDiagnosisFilter == 'Todos' ||
            (data['diagnosis'] ?? '').toLowerCase().contains(_selectedDiagnosisFilter.toLowerCase());
        
        return matchesSearch && matchesSeverity && matchesDiagnosis;
      }).toList();
    });
  }

  // Widget para la barra de búsqueda
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Buscar por planta o diagnóstico...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
        ),
        onChanged: (value) {
          _searchQuery = value;
          _filterAnalyses();
        },
      ),
    );
  }

  // Widget para los filtros
  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedSeverityFilter,
              decoration: InputDecoration(
                labelText: 'Severidad',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              ),
              items: ['Todos', 'Leve', 'Moderada', 'Severa'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSeverityFilter = value!;
                  _filterAnalyses();
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: _selectedDiagnosisFilter,
              decoration: InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              ),
              items: ['Todos', 'Saludable', 'Enfermo', 'Plaga', 'Deficiencia'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDiagnosisFilter = value!;
                  _filterAnalyses();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // Función para generar y compartir PDF
  Future<void> _generateAndSharePDF(PlantAnalysis analysis) async {
    final pdf = pw.Document();
    final data = analysis.analysisData;
    
    // Leer la imagen
    final imageBytes = await File(analysis.imagePath).readAsBytes();
    final image = pw.MemoryImage(imageBytes);
    
    // Crear el PDF
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Encabezado
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColors.green,
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Análisis de Planta',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Unidad Educativa Santa Teresita 3',
                      style: pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              
              pw.SizedBox(height: 20),
              
              // Imagen
              pw.Container(
                width: double.infinity,
                height: 200,
                child: pw.Image(image, fit: pw.BoxFit.cover),
              ),
              
              pw.SizedBox(height: 20),
              
              // Información del análisis
              pw.Text(
                data['plantName'] ?? 'Planta no identificada',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              
              pw.SizedBox(height: 15),
              
              _buildPDFDetailRow('Diagnóstico:', data['diagnosis'] ?? 'N/A'),
              _buildPDFDetailRow('Severidad:', data['severity'] ?? 'N/A'),
              _buildPDFDetailRow('Síntomas:', data['symptoms'] ?? 'N/A'),
              _buildPDFDetailRow('Confianza:', '${((data['confidence'] ?? 0.0) * 100).toInt()}%'),
              _buildPDFDetailRow('Recomendación:', data['recommendation'] ?? 'N/A'),
              
              pw.SizedBox(height: 20),
              
              // Pie de página
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Text(
                  'Fecha de análisis: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                ),
              ),
            ],
          );
        },
      ),
    );
    
    // Guardar el PDF
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/analisis_planta_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    
    // Compartir el PDF
    await Share.shareXFiles([XFile(file.path)], text: 'Análisis de Planta - ${data['plantName']}');
  }
  
  // Función auxiliar para crear filas en el PDF
  pw.Widget _buildPDFDetailRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              title,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            child: pw.Text(value),
          ),
        ],
      ),
    );
  }

  void _showPlantDetailsModal(BuildContext context, PlantAnalysis analysis) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final data = analysis.analysisData;
        final confidenceValue = data['confidence'] ?? 0.0;
        final confidence = (confidenceValue is num ? confidenceValue : 0.0) * 100;

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          contentPadding: const EdgeInsets.all(16.0),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: Image.file(File(analysis.imagePath),
                        width: double.infinity, height: 200, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    data['plantName'] ?? 'Planta no reconocida',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('Diagnóstico:', data['diagnosis'] ?? 'N/A'),
                  _buildDetailRow('Severidad:', data['severity'] ?? 'N/A'),
                  _buildDetailRow('Síntomas:', data['symptoms'] ?? 'N/A'),
                  _buildDetailRow('Confianza del Diagnóstico:', '${confidence.toStringAsFixed(0)}%'),
                  _buildDetailRow('Recomendación:', data['recommendation'] ?? 'N/A'),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton.icon(
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Exportar PDF'),
              onPressed: () {
                Navigator.of(context).pop();
                _generateAndSharePDF(analysis);
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.add_task),
              label: const Text('Seguimiento'),
              onPressed: () {
                Navigator.of(context).pop();
                _showTreatmentTrackingModal(context, analysis);
              },
            ),
            TextButton(
              child: const Text('Cerrar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String title, String value) {
    Color? valueColor;
    
    // Asignar colores según la severidad
    if (title == 'Severidad:') {
      switch (value.toLowerCase()) {
        case 'leve':
          valueColor = Colors.green;
          break;
        case 'moderada':
          valueColor = Colors.orange;
          break;
        case 'severa':
          valueColor = Colors.red;
          break;
        default:
          valueColor = null;
      }
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
          const SizedBox(height: 4),
          Text(
            value, 
            style: TextStyle(
              fontSize: 15, 
              color: valueColor ?? Colors.white,
              fontWeight: valueColor != null ? FontWeight.bold : FontWeight.normal,
            ),
            softWrap: true,
            overflow: TextOverflow.visible,
          ),
        ],
      ),
    );
  }

  // Modal para seguimiento de tratamientos
  void _showTreatmentTrackingModal(BuildContext context, PlantAnalysis analysis) {
    final treatmentController = TextEditingController();
    final notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Seguimiento de Tratamiento'),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: treatmentController,
                    decoration: const InputDecoration(
                      labelText: 'Tratamiento aplicado',
                      hintText: 'Ej: Fungicida, Poda, Fertilizante...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notas adicionales',
                      hintText: 'Observaciones, dosis, frecuencia...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Agregar foto de seguimiento'),
                    onPressed: () async {
                      final picker = ImagePicker();
                      final pickedFile = await picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 70,
                        maxWidth: 800,
                      );
                      if (pickedFile != null) {
                        // Guardar imagen de seguimiento
                        final appDir = await getApplicationDocumentsDirectory();
                        final timestamp = DateTime.now().millisecondsSinceEpoch;
                        final followUpImagePath = path.join(appDir.path, 'followup_$timestamp.jpg');
                        await File(pickedFile.path).copy(followUpImagePath);
                        
                        // Agregar registro de tratamiento
                        final treatmentRecord = TreatmentRecord(
                          treatment: treatmentController.text.isEmpty ? 'Seguimiento' : treatmentController.text,
                          notes: notesController.text,
                          date: DateTime.now(),
                          followUpImagePath: followUpImagePath,
                        );
                        
                        analysis.treatmentHistory.add(treatmentRecord);
                        await _saveTreatmentRecord(analysis);
                        
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tratamiento registrado con éxito')),
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  if (analysis.treatmentHistory.isNotEmpty) ...[
                    const Text('Historial de Tratamientos:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...analysis.treatmentHistory.map((record) => Card(
                      child: ListTile(
                        leading: record.followUpImagePath != null 
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(record.followUpImagePath!),
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(Icons.medication),
                        title: Text(record.treatment),
                        subtitle: Text('${record.date.day}/${record.date.month}/${record.date.year}\n${record.notes}'),
                        isThreeLine: true,
                      ),
                    )).toList(),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Guardar sin foto'),
              onPressed: () async {
                if (treatmentController.text.isNotEmpty) {
                  final treatmentRecord = TreatmentRecord(
                    treatment: treatmentController.text,
                    notes: notesController.text,
                    date: DateTime.now(),
                  );
                  
                  analysis.treatmentHistory.add(treatmentRecord);
                  await _saveTreatmentRecord(analysis);
                  
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tratamiento registrado con éxito')),
                    );
                  }
                }
              },
            ),
            TextButton(
              child: const Text('Cerrar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }
  
  // Función para guardar el registro de tratamiento
  Future<void> _saveTreatmentRecord(PlantAnalysis analysis) async {
    final appDir = await getApplicationDocumentsDirectory();
    final files = appDir.listSync();
    
    // Encontrar el archivo JSON correspondiente
    for (var entity in files) {
      if (entity.path.endsWith('.json')) {
        try {
          final jsonFile = File(entity.path);
          final jsonString = await jsonFile.readAsString();
          final data = jsonDecode(jsonString);
          
          if (data['imagePath'] == analysis.imagePath) {
            // Actualizar el archivo con el nuevo historial
            await jsonFile.writeAsString(jsonEncode(analysis.toJson()));
            break;
          }
        } catch (e) {
          debugPrint("Error al actualizar el archivo JSON: $e");
        }
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Vista del Dashboard con estadísticas
  Widget _buildDashboard() {
    final stats = _calculateStats();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard de Análisis',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          
          // Tarjetas de estadísticas principales
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Análisis',
                  stats.totalAnalyses.toString(),
                  Icons.analytics,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Plantas Sanas',
                  stats.healthyPlants.toString(),
                  Icons.local_florist,
                  Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Enfermedades',
                  stats.diseasedPlants.toString(),
                  Icons.warning,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Tratamientos',
                  stats.totalTreatments.toString(),
                  Icons.medication,
                  Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Gráfico de confianza promedio
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Confianza Promedio',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: stats.averageConfidence,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      stats.averageConfidence > 0.7 ? Colors.green : 
                      stats.averageConfidence > 0.5 ? Colors.orange : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(stats.averageConfidence * 100).toStringAsFixed(1)}%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Análisis por período
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Análisis por Período',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            stats.analysesThisWeek.toString(),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                          const Text('Esta Semana'),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            stats.analysesThisMonth.toString(),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                          const Text('Este Mes'),
                        ],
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Vista de la Base de Conocimiento
  Widget _buildKnowledgeBase() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar en la base de conocimiento...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: _knowledgeBase.length,
            itemBuilder: (context, index) {
              final entry = _knowledgeBase[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: Icon(
                    entry.category == 'Hongos' ? Icons.blur_circular :
                    entry.category == 'Plagas' ? Icons.bug_report :
                    Icons.eco,
                    color: entry.category == 'Hongos' ? Colors.brown :
                           entry.category == 'Plagas' ? Colors.red :
                           Colors.green,
                  ),
                  title: Text(
                    entry.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(entry.description),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Descripción:',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[300]),
                          ),
                          Text(entry.content),
                          const SizedBox(height: 12),
                          Text(
                            'Síntomas:',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[300]),
                          ),
                          ...entry.symptoms.map((symptom) => Text('• $symptom')),
                          const SizedBox(height: 12),
                          Text(
                            'Tratamientos:',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[300]),
                          ),
                          ...entry.treatments.map((treatment) => Text('• $treatment')),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Vista de Análisis Múltiple
  Widget _buildBatchAnalysis() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.photo_library,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Análisis Múltiple',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Selecciona múltiples imágenes para analizarlas de una vez',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text('Seleccionar imágenes'),
                    onPressed: _showBatchAnalysisDialog,
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: _batchAnalyses.isEmpty
              ? const Center(
                  child: Text(
                    'No hay análisis múltiples aún',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: _batchAnalyses.length,
                  itemBuilder: (context, index) {
                    final batch = _batchAnalyses[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.photo_library, color: Colors.blue),
                        title: Text('Lote ${batch.id}'),
                        subtitle: Text(
                          '${batch.imagePaths.length} imágenes - ${batch.createdAt.day}/${batch.createdAt.month}/${batch.createdAt.year}',
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showBatchDetails(batch),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showBatchDetails(BatchAnalysis batch) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lote ${batch.id}'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: batch.imagePaths.length,
            itemBuilder: (context, index) {
              final result = batch.analysisResults[index];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(batch.imagePaths[index]),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(result['plantName'] ?? 'Desconocida'),
                  subtitle: Text(result['diagnosis'] ?? 'Sin diagnóstico'),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cerrar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  // Vista del Mapa
  Widget _buildMapView() {
    final analysesWithLocation = _plantAnalyses
        .where((analysis) => analysis.latitude != null && analysis.longitude != null)
        .toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.map,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Mapa de Análisis',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${analysesWithLocation.length} análisis con ubicación',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: analysesWithLocation.isEmpty
              ? const Center(
                  child: Text(
                    'No hay análisis con ubicación.\nLos próximos análisis incluirán ubicación GPS.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: analysesWithLocation.length,
                  itemBuilder: (context, index) {
                    final analysis = analysesWithLocation[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(analysis.imagePath),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(analysis.analysisData['plantName'] ?? 'Desconocida'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(analysis.analysisData['diagnosis'] ?? 'Sin diagnóstico'),
                            if (analysis.locationName != null)
                              Text(
                                analysis.locationName!,
                                style: const TextStyle(fontSize: 12, color: Colors.blue),
                              ),
                          ],
                        ),
                        trailing: const Icon(Icons.location_on, color: Colors.red),
                        onTap: () => _showPlantDetailsModal(context, analysis),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // Vista de Análisis Lista (la vista original)
  Widget _buildAnalysisList() {
    return Column(
      children: [
        _buildSearchBar(),
        _buildFilters(),
        const SizedBox(height: 8),
        Expanded(
          child: _filteredAnalyses.isEmpty && !_isLoading
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_library_outlined, size: 80, color: Theme.of(context).colorScheme.secondary),
                        const SizedBox(height: 24),
                        Text(
                          _plantAnalyses.isEmpty ? 'Aún no hay análisis' : 'No se encontraron resultados',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _plantAnalyses.isEmpty 
                              ? 'Presiona el botón para analizar tu primera planta.'
                              : 'Intenta con otros términos de búsqueda o filtros.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: _filteredAnalyses.length,
                  itemBuilder: (context, index) {
                    final analysis = _filteredAnalyses[index];
                    return GestureDetector(
                      onTap: () => _showPlantDetailsModal(context, analysis),
                      child: Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        clipBehavior: Clip.antiAlias,
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.file(File(analysis.imagePath), width: double.infinity, height: 250, fit: BoxFit.cover),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    analysis.analysisData['plantName'] ?? 'Análisis guardado',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    analysis.analysisData['diagnosis'] ?? 'Sin diagnóstico',
                                    style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
            Tab(icon: Icon(Icons.analytics), text: 'Análisis'),
            Tab(icon: Icon(Icons.library_books), text: 'Conocimiento'),
            Tab(icon: Icon(Icons.photo_library), text: 'Múltiple'),
            Tab(icon: Icon(Icons.map), text: 'Mapa'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDashboard(),
          _buildAnalysisList(),
          _buildKnowledgeBase(),
          _buildBatchAnalysis(),
          _buildMapView(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _showImageSourceDialog,
        tooltip: 'Analizar planta',
        backgroundColor: _isLoading ? Colors.grey : Theme.of(context).colorScheme.primary,
        child: _isLoading
            ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white))
            : const Icon(Icons.camera_alt),
      ),
    );
  }
}

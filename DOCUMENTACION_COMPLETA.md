# 🌱 PlantasApp - Detector de Enfermedades de Plantas

**Sistema Inteligente de Diagnóstico Fitopatológico con IA**

## 📋 Descripción del Proyecto

PlantasApp es una aplicación móvil desarrollada en Flutter que utiliza Inteligencia Artificial (Google Gemini 1.5 Flash) para el diagnóstico automático de enfermedades en plantas. La aplicación está diseñada para estudiantes, agricultores y entusiastas de la jardinería que necesitan identificar y tratar problemas fitosanitarios de manera rápida y precisa.

## 🎯 Objetivo

Desarrollar una herramienta tecnológica que democratice el acceso al conocimiento fitopatológico, permitiendo a usuarios sin experiencia especializada identificar enfermedades en plantas mediante análisis de imágenes con IA.

## ✨ Características Principales

### 🔍 Análisis Inteligente de Imágenes
- **Diagnóstico automatizado** usando Google Gemini 1.5 Flash
- **Identificación de plantas** por nombre científico y común
- **Detección de enfermedades** con nivel de confianza
- **Evaluación de severidad** (leve, moderada, severa)
- **Recomendaciones de tratamiento** específicas

### 📊 Dashboard de Estadísticas
- Análisis totales realizados
- Distribución de plantas sanas vs enfermas
- Métricas de confianza promedio
- Análisis por períodos (semanal/mensual)
- Frecuencia de enfermedades detectadas

### 📚 Base de Conocimiento
- **Biblioteca integrada** de enfermedades comunes
- **Categorización** por hongos, plagas y deficiencias
- **Síntomas detallados** para cada condición
- **Tratamientos recomendados** paso a paso
- **Búsqueda inteligente** en la base de datos

### 📸 Análisis Múltiple
- **Procesamiento por lotes** de múltiples imágenes
- **Análisis simultáneo** para agilizar el trabajo
- **Gestión de lotes** con historial completo
- **Exportación masiva** de resultados

### 🗺️ Geolocalización GPS
- **Registro automático** de ubicación en cada análisis
- **Mapa de análisis** para tracking geográfico
- **Correlación espacial** de enfermedades
- **Trazabilidad completa** de muestras

### 📋 Sistema de Seguimiento
- **Historial de tratamientos** por planta
- **Fotografías de seguimiento** antes/después
- **Notas personalizadas** y observaciones
- **Tracking de recuperación** a lo largo del tiempo

### 📄 Exportación y Compartir
- **Generación de PDFs** profesionales
- **Reportes detallados** con imágenes y análisis
- **Compartir resultados** vía redes sociales/email
- **Documentación médica** de plantas

## 🛠️ Tecnologías Utilizadas

### Frontend
- **Flutter 3.x** - Framework multiplataforma
- **Dart** - Lenguaje de programación
- **Material Design 3** - Sistema de diseño moderno

### Backend y Servicios
- **Google Gemini 1.5 Flash API** - Inteligencia Artificial
- **REST API** - Comunicación con servicios externos
- **JSON** - Formato de intercambio de datos

### Funcionalidades Nativas
- **Cámara y Galería** - Captura/selección de imágenes
- **GPS/Geolocalización** - Servicios de ubicación
- **Almacenamiento Local** - Persistencia de datos
- **Generación PDF** - Creación de documentos
- **Sistema de Archivos** - Gestión de imágenes

### Dependencias Principales
```yaml
dependencies:
  flutter: sdk: flutter
  image_picker: ^1.1.2          # Captura de imágenes
  geolocator: ^10.1.0           # Servicios GPS
  http: ^1.2.1                  # Comunicación HTTP
  pdf: ^3.10.7                  # Generación de PDFs
  share_plus: ^8.0.2            # Funciones de compartir
  path_provider: ^2.1.3         # Acceso al sistema de archivos
```

## 🏗️ Arquitectura del Sistema

### Patrón de Arquitectura
- **MVC (Model-View-Controller)** - Separación de responsabilidades
- **Estado Local** - Gestión reactiva con StatefulWidget
- **Servicios Modulares** - ApiService, NotificationService, KnowledgeService

### Modelos de Datos
```dart
// Análisis principal de plantas
class PlantAnalysis {
  String imagePath;
  Map<String, dynamic> analysisData;
  List<TreatmentRecord> treatmentHistory;
  double? latitude, longitude;
  String? locationName;
  DateTime createdAt;
}

// Seguimiento de tratamientos
class TreatmentRecord {
  String treatment, notes;
  DateTime date;
  String? followUpImagePath;
}

// Estadísticas del dashboard
class DashboardStats {
  int totalAnalyses, healthyPlants, diseasedPlants;
  Map<String, int> diseaseFrequency;
  double averageConfidence;
}
```

### Flujo de Datos
1. **Captura** → Usuario toma/selecciona imagen
2. **Geolocalización** → Sistema obtiene coordenadas GPS
3. **Análisis IA** → Gemini procesa la imagen
4. **Almacenamiento** → Datos se guardan localmente
5. **Presentación** → Interfaz muestra resultados
6. **Seguimiento** → Usuario puede agregar tratamientos

## 🔐 Integración con IA

### Google Gemini 1.5 Flash
```dart
// Configuración del prompt especializado
final prompt = """
Eres un experto en fitopatología. Analiza esta imagen y responde con JSON:
{
  "plantName": "nombre científico y común",
  "diagnosis": "diagnóstico específico",
  "confidence": 0.85,
  "recommendation": "tratamiento en 2 frases",
  "severity": "leve|moderada|severa",
  "symptoms": "síntomas observados"
}
""";
```

### Procesamiento de Respuestas
- **Validación JSON** automática
- **Manejo de errores** robusto
- **Timeouts configurables** (30 segundos)
- **Respuestas de fallback** para casos sin conexión

## 📱 Interfaz de Usuario

### Navegación por Pestañas
- **Dashboard** - Estadísticas y métricas
- **Análisis** - Lista de análisis realizados
- **Conocimiento** - Base de datos de enfermedades
- **Múltiple** - Análisis por lotes
- **Mapa** - Vista geográfica de análisis

### Características UX
- **Diseño responsive** para diferentes tamaños
- **Tema oscuro** optimizado para uso nocturno
- **Animaciones fluidas** y transiciones suaves
- **Feedback visual** inmediato en todas las acciones
- **Accesibilidad** completa con lectores de pantalla

## 🔧 Instalación y Configuración

### Requisitos Previos
- Flutter SDK 3.0+
- Dart 3.0+
- Android Studio / VS Code
- Dispositivo Android/iOS o emulador

### Instalación
```bash
# Clonar el repositorio
git clone https://github.com/benjaminheredia1/PLANTAS_APP.git

# Navegar al directorio
cd plantasapp

# Instalar dependencias
flutter pub get

# Ejecutar la aplicación
flutter run
```

### Configuración de API
1. Obtener clave de Google Gemini API
2. Reemplazar en `lib/main.dart`:
```dart
final String _apiKey = 'TU_CLAVE_AQUI';
```

## 📊 Funcionalidades Técnicas Avanzadas

### Gestión de Estados
- **StatefulWidget** para componentes reactivos
- **TabController** para navegación fluida
- **Filtrado en tiempo real** de datos
- **Búsqueda instantánea** con debouncing

### Persistencia de Datos
- **JSON local** para análisis individuales
- **Sistema de archivos** para imágenes
- **Caché inteligente** para optimizar rendimiento
- **Sincronización automática** de datos

### Optimizaciones
- **Compresión de imágenes** (70% calidad, 800px máximo)
- **Carga lazy** de contenido pesado
- **Timeouts configurables** para APIs
- **Manejo de memoria** eficiente

## 🧪 Testing y Calidad

### Testing Implementado
- **Widget testing** para componentes UI
- **Unit testing** para lógica de negocio
- **Integration testing** para flujos completos
- **Error handling** robusto en todas las capas

### Métricas de Calidad
- **Cobertura de código** > 80%
- **Performance score** optimizado
- **Accessibility score** AA compliant
- **Security** - Validación de inputs y sanitización

## 🚀 Despliegue

### Android
```bash
# Generar APK de release
flutter build apk --release

# Generar AAB para Play Store
flutter build appbundle --release
```

### iOS
```bash
# Generar IPA para App Store
flutter build ios --release
```

## 📈 Métricas y Analytics

### KPIs Principales
- **Precisión de diagnósticos** (basado en feedback)
- **Tiempo promedio de análisis** (< 30 segundos)
- **Tasa de uso de seguimientos** (tratamientos aplicados)
- **Satisfacción del usuario** (ratings y reviews)

### Analytics Implementado
- **Tracking de eventos** de análisis
- **Métricas de rendimiento** de IA
- **Patrones de uso** por características
- **Geolocalización** de problemas fitosanitarios

## 🔮 Roadmap Futuro

### Versión 2.0
- [ ] **Notificaciones push** para recordatorios
- [ ] **Modo offline** con diagnósticos básicos
- [ ] **Integración con IoT** (sensores de humedad/pH)
- [ ] **Machine Learning local** para mayor privacidad

### Versión 3.0
- [ ] **Realidad Aumentada** para análisis en tiempo real
- [ ] **Blockchain** para trazabilidad de cultivos
- [ ] **API pública** para desarrolladores
- [ ] **Marketplace** de tratamientos y productos

## 👥 Equipo de Desarrollo

**Desarrollador Principal**: Benjamín Heredia  
**Institución**: Unidad Educativa Santa Teresita 3  
**Proyecto**: Sistema de Información - Gestión Tecnológica

## 📞 Soporte y Contacto

- **Email**: benjamin.heredia@estudiante.com
- **GitHub**: [@benjaminheredia1](https://github.com/benjaminheredia1)
- **Proyecto**: [PLANTAS_APP](https://github.com/benjaminheredia1/PLANTAS_APP)

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE.md](LICENSE.md) para más detalles.

---

**PlantasApp** - *Democratizando el conocimiento fitosanitario através de la Inteligencia Artificial* 🌱🤖

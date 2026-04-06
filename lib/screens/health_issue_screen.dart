import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:geolocator/geolocator.dart';
import 'package:smart_hospital_finder/services/hospital_service.dart';
import 'package:smart_hospital_finder/services/gemini_service.dart';
import 'package:smart_hospital_finder/models/hospital.dart';
import 'package:smart_hospital_finder/screens/nearby_hospitals_screen.dart';
import 'package:smart_hospital_finder/providers/language_provider.dart';

class HealthIssueScreen extends StatefulWidget {
  const HealthIssueScreen({super.key});

  @override
  State<HealthIssueScreen> createState() => _HealthIssueScreenState();
}

class _HealthIssueScreenState extends State<HealthIssueScreen> with SingleTickerProviderStateMixin {
  String? selectedIssue;
  final TextEditingController _controller = TextEditingController();
  
  final List<String> commonIssuesEn = [
    "Fever", "Cough", "Headache", "Chest pain", 
    "Stomach ache", "Fracture", "Heart problems", "Diabetes"
  ];
  
  final List<String> commonIssuesTe = [
    "జ్వరం", "దగ్గు", "తలనొప్పి", "ఛాతీ నొప్పి",
    "కడుపు నొప్పి", "ఎముక విరగడం", "గుండె సమస్యలు", "మధుమేహం"
  ];
  
  final Map<String, IconData> issueIcons = {
    "Fever": Icons.thermostat,
    "Cough": Icons.air,
    "Headache": Icons.brightness_low,
    "Chest pain": Icons.favorite,
    "Stomach ache": Icons.restaurant,
    "Fracture": Icons.accessible,
    "Heart problems": Icons.favorite_border,
    "Diabetes": Icons.biotech,
  };

  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    bool isTelugu = languageProvider.locale.languageCode == 'te';
    
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) => print("Status: $status"),
        onError: (error) => print("Error: $error"),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              _controller.text = result.recognizedWords;
              selectedIssue = _controller.text.isNotEmpty ? _controller.text : null;
            });
          },
          localeId: isTelugu ? 'te_IN' : 'en_US',
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _analyzeAndFindHospitals() async {
    if (selectedIssue == null || selectedIssue!.isEmpty) {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      bool isTelugu = languageProvider.locale.languageCode == 'te';
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTelugu 
                ? 'దయచేసి మీ ఆరోగ్య సమస్యను వివరించండి'
                : 'Please describe your health issue',
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      final currentLanguage = languageProvider.locale.languageCode;
      bool isTelugu = currentLanguage == 'te';
      
      // Step 1: Get AI analysis of symptoms
      final analysis = await GeminiService.analyzeSymptoms(
        selectedIssue!,
        currentLanguage,
      );
      
      // Step 2: Get the specializations from AI
      List<String> specializations = List<String>.from(analysis['specializations_needed']);
      
      // Step 3: Get user location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      // Step 4: Get ALL hospitals first
      List<Hospital> allHospitals = await HospitalService.getNearbyHospitals(
        position.latitude,
        position.longitude,
      );
      
      // Step 5: Filter hospitals that have ANY of the required specializations
      List<Hospital> filteredHospitals = allHospitals.where((hospital) {
        return hospital.specializations.any((spec) {
          return specializations.any((required) {
            return spec.toLowerCase().contains(required.toLowerCase()) ||
                   required.toLowerCase().contains(spec.toLowerCase());
          });
        });
      }).toList();
      
      // Step 6: Sort by relevance
      filteredHospitals.sort((a, b) {
        int aMatches = a.specializations
            .where((spec) => specializations.any(
                (req) => spec.toLowerCase().contains(req.toLowerCase())))
            .length;
        
        int bMatches = b.specializations
            .where((spec) => specializations.any(
                (req) => spec.toLowerCase().contains(req.toLowerCase())))
            .length;
        
        if (aMatches != bMatches) return bMatches.compareTo(aMatches);
        if (a.rating != b.rating) return b.rating.compareTo(a.rating);
        return a.distance.compareTo(b.distance);
      });
      
      // Step 7: Navigate to results
      String title = isTelugu 
          ? 'సిఫార్సు చేసిన ఆసుపత్రులు'
          : 'Recommended Hospitals';
      
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => NearbyHospitalsScreen(
            title: title,
            hospitals: filteredHospitals.isEmpty ? allHospitals : filteredHospitals,
            selectedIssue: specializations.join(', '),
            analysisResult: analysis,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;
            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);
            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        ),
      );
      
    } catch (e) {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      bool isTelugu = languageProvider.locale.languageCode == 'te';
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTelugu 
                ? 'లోపం: దయచేసి మళ్లీ ప్రయత్నించండి'
                : 'Error: Please try again',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isTelugu = languageProvider.locale.languageCode == 'te';
    final List<String> currentIssues = isTelugu ? commonIssuesTe : commonIssuesEn;
    final List<String> originalIssues = commonIssuesEn;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A237E).withOpacity(0.95),
              const Color(0xFF0D47A1).withOpacity(0.95),
              const Color(0xFF01579B).withOpacity(0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isTelugu ? Icons.language : Icons.translate,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isTelugu ? 'తెలుగు' : 'English',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Animated Header
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.medical_services,
                                  color: Colors.white,
                                  size: 40,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isTelugu 
                                      ? "మీ ఆరోగ్య సమస్యను వివరించండి"
                                      : "Describe Your Health Issue",
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isTelugu 
                                      ? "మీ లక్షణాలను వివరించండి, AI మీకు ఉత్తమ ఆసుపత్రులను సిఫార్సు చేస్తుంది"
                                      : "Describe your symptoms and AI will recommend the best hospitals",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.8),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Common Issues Section
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          Icons.grid_view,
                                          color: Colors.blue.shade700,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        isTelugu ? "సాధారణ ఆరోగ్య సమస్యలు:" : "Common Health Issues:",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: List.generate(currentIssues.length, (index) {
                                      final issueDisplay = currentIssues[index];
                                      final issueOriginal = originalIssues[index];
                                      final isSelected = selectedIssue == issueDisplay || selectedIssue == issueOriginal;
                                      
                                      return GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedIssue = isSelected ? null : issueOriginal;
                                            _controller.text = selectedIssue ?? "";
                                          });
                                        },
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                          decoration: BoxDecoration(
                                            gradient: isSelected
                                                ? LinearGradient(
                                                    colors: [
                                                      Colors.blue.shade600,
                                                      Colors.blue.shade400,
                                                    ],
                                                  )
                                                : null,
                                            color: isSelected ? null : Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: isSelected ? Colors.blue : Colors.grey.shade200,
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                issueIcons[issueOriginal] ?? Icons.health_and_safety,
                                                size: 18,
                                                color: isSelected ? Colors.white : Colors.blue.shade700,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                issueDisplay,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                                  color: isSelected ? Colors.white : Colors.grey[700],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Custom Input Section
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          Icons.description,
                                          color: Colors.orange.shade700,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        isTelugu ? "లేదా మీ సమస్యను వివరించండి" : "Or Describe Your Issue",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    child: TextField(
                                      controller: _controller,
                                      maxLines: 3,
                                      decoration: InputDecoration(
                                        hintText: isTelugu 
                                            ? "ఉదా: తలనొప్పి, ఛాతీ నొప్పి, జ్వరం..." 
                                            : "e.g., persistent headache, chest pain, fever...",
                                        hintStyle: TextStyle(color: Colors.grey[400]),
                                        border: InputBorder.none,
                                        contentPadding: const EdgeInsets.all(16),
                                        suffixIcon: Container(
                                          margin: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: _isListening ? Colors.red.shade50 : Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: IconButton(
                                            icon: Icon(
                                              _isListening ? Icons.mic : Icons.mic_none,
                                              color: _isListening ? Colors.red : Colors.blue,
                                            ),
                                            onPressed: _listen,
                                          ),
                                        ),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedIssue = value.isNotEmpty ? value : null;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Action Button
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _analyzeAndFindHospitals,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF1976D2),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                child: _isLoading
                                    ? Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              color: const Color(0xFF1976D2),
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            isTelugu ? "విశ్లేషిస్తోంది..." : "Analyzing...",
                                            style: TextStyle(color: const Color(0xFF1976D2)),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.search,
                                            color: const Color(0xFF1976D2),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            isTelugu 
                                                ? "సిఫార్సు చేసిన ఆసుపత్రులను కనుగొనండి" 
                                                : "Find Recommended Hospitals",
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Info Note
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.white.withOpacity(0.7),
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isTelugu
                                        ? "AI మీ లక్షణాలను విశ్లేషించి, సంబంధిత ఆసుపత్రులను సిఫార్సు చేస్తుంది"
                                        : "AI will analyze your symptoms and recommend relevant hospitals",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
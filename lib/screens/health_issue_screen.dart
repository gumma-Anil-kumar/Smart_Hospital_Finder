/// ------------------------------
/// UPDATED health_issue_screen.dart
/// ------------------------------
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_hospital_finder/utils/app_localizations.dart';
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

class _HealthIssueScreenState extends State<HealthIssueScreen> {
  String? selectedIssue;
  final TextEditingController _controller = TextEditingController();
  final List<String> commonIssues = [
    "Fever",
    "Cough",
    "Headache",
    "Chest pain",
    "Stomach ache",
    "Fracture",
    "Heart problems",
    "Diabetes",
  ];

  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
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
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _analyzeAndFindHospitals() async {
    if (selectedIssue == null || selectedIssue!.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      
      // Step 1: Get AI analysis of symptoms
      final analysis = await GeminiService.analyzeSymptoms(
        selectedIssue!,
        languageProvider.locale.languageCode,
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
      
      // Step 6: Sort by relevance (hospitals with more matching specializations first)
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
      
      // Step 7: Navigate to results with AI analysis
      String title = languageProvider.locale.languageCode == 'te'
          ? 'సిఫార్సు చేసిన ఆసుపత్రులు'
          : 'Recommended Hospitals';
      
      // Join specializations for display
      String specializationsText = specializations.join(', ');
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NearbyHospitalsScreen(
            title: title,
            hospitals: filteredHospitals.isEmpty ? allHospitals : filteredHospitals,
            selectedIssue: specializationsText,
            analysisResult: analysis, // Pass the AI analysis result
          ),
        ),
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.get("describe_your_health_issue") ?? "Describe Your Health Issue"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Common health issues:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: commonIssues.map((issue) {
                final isSelected = selectedIssue == issue;
                return ChoiceChip(
                  label: Text(issue),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      selectedIssue = selected ? issue : null;
                      _controller.text = selectedIssue ?? "";
                    });
                  },
                  selectedColor: Colors.blue.shade200,
                  backgroundColor: Colors.grey.shade200,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            Text(
              "Or describe your health issue",
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "e.g., persistent headache, chest pain, etc.",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                suffixIcon: IconButton(
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: Colors.blue),
                  onPressed: _listen,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  selectedIssue = value.isNotEmpty ? value : null;
                });
              },
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _analyzeAndFindHospitals,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Find Recommended Hospitals",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
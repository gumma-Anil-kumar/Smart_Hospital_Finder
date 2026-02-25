import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = "AIzaSyCmjgfjIBvLydgLcPS95jqSLJnGqJEQ0ro";
  
  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-pro',
    apiKey: _apiKey,
  );

  // Analyze symptoms and return medical specializations
  static Future<Map<String, dynamic>> analyzeSymptoms(String description, String languageCode) async {
    try {
      String responseLanguage = languageCode == 'te' ? 'Telugu' : 'English';
      
      final prompt = '''
      You are a medical assistant. Analyze the following health symptoms/description and determine which medical specializations are needed.
      
      User's description: "$description"
      User's language: ${languageCode == 'te' ? 'Telugu' : 'English'}
      
      IMPORTANT: 
      1. Convert the symptoms to the CORRECT MEDICAL SPECIALIZATION names
      2. Return ONLY standard medical specialization names like:
         - Cardiology (heart, chest pain)
         - Neurology (brain, nerves, headache, migraine, stroke)
         - Orthopedics (bones, joints, fracture, back pain, arthritis)
         - Dermatology (skin, rash, itching, acne, panunopi)
         - Pediatrics (children, baby)
         - Gynecology (women, pregnancy, menstrual)
         - Gastroenterology (stomach, digestion, acidity)
         - Pulmonology (lungs, breathing, cough, asthma)
         - ENT (ear, nose, throat)
         - Ophthalmology (eyes)
         - General Medicine (general illness, fever, cold)
         - Emergency (urgent care, accidents)
         - Psychiatry (mental health, depression, anxiety)
         - Urology (urinary, kidney stones)
         - Oncology (cancer)
         - Nephrology (kidney)
         - Endocrinology (diabetes, thyroid)
      
      Format your response ONLY as JSON with these exact fields:
      {
        "specializations_needed": ["spec1", "spec2"],
        "urgency": "High/Medium/Low/Emergency",
        "explanation": "Brief explanation in ${responseLanguage}",
        "original_symptoms": "$description"
      }
      
      Example 1: "naku panunopi ga vundhi" should return ["Dermatology"]
      Example 2: "bone break and skin rash" should return ["Orthopedics", "Dermatology"]
      Example 3: "chest pain and difficulty breathing" should return ["Cardiology", "Pulmonology"]
      ''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;
      
      if (responseText != null) {
        final jsonStr = _extractJsonFromResponse(responseText);
        final Map<String, dynamic> result = json.decode(jsonStr);
        
        // Ensure we have specializations
        if (!result.containsKey('specializations_needed') || 
            (result['specializations_needed'] as List).isEmpty) {
          result['specializations_needed'] = ['General Medicine'];
        }
        
        return result;
      }
      
      return _getFallbackResponse(description, languageCode);
      
    } catch (e) {
      print('Gemini API Error: $e');
      return _getFallbackResponse(description, languageCode);
    }
  }

  static String _extractJsonFromResponse(String response) {
    final RegExp jsonRegex = RegExp(r'\{[^{}]*\}');
    final match = jsonRegex.firstMatch(response);
    if (match != null) {
      return match.group(0)!;
    }
    return '{"specializations_needed":["General Medicine"],"urgency":"Medium","explanation":"Please consult a doctor.","original_symptoms":"$response"}';
  }

  static Map<String, dynamic> _getFallbackResponse(String description, String languageCode) {
    // Simple keyword-based fallback
    String text = description.toLowerCase();
    List<String> specializations = [];
    
    if (text.contains('panunopi') || text.contains('skin') || text.contains('rash') || text.contains('itching')) {
      specializations.add('Dermatology');
    }
    if (text.contains('bone') || text.contains('fracture') || text.contains('break') || text.contains('joint')) {
      specializations.add('Orthopedics');
    }
    if (text.contains('heart') || text.contains('chest') || text.contains('cardio')) {
      specializations.add('Cardiology');
    }
    if (text.contains('head') || text.contains('brain') || text.contains('migraine')) {
      specializations.add('Neurology');
    }
    if (text.contains('stomach') || text.contains('digestion') || text.contains('acidity')) {
      specializations.add('Gastroenterology');
    }
    if (text.contains('cough') || text.contains('breath') || text.contains('lung')) {
      specializations.add('Pulmonology');
    }
    if (text.contains('child') || text.contains('baby') || text.contains('pediatric')) {
      specializations.add('Pediatrics');
    }
    if (text.contains('women') || text.contains('pregnancy') || text.contains('menstrual')) {
      specializations.add('Gynecology');
    }
    
    if (specializations.isEmpty) {
      specializations.add('General Medicine');
    }
    
    String explanation = languageCode == 'te' 
        ? 'మీ లక్షణాల ఆధారంగా, దయచేసి సంబంధిత వైద్య నిపుణులను సంప్రదించండి.'
        : 'Based on your symptoms, please consult the relevant medical specialists.';
    
    return {
      'specializations_needed': specializations,
      'urgency': 'Medium',
      'explanation': explanation,
      'original_symptoms': description
    };
  }
}
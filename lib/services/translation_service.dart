import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_hospital_finder/models/hospital.dart';

class TranslationService {
  static const String _apiKey = "AIzaSyCmjgfjIBvLydgLcPS95jqSLJnGqJEQ0ro";
  
  static late final GenerativeModel _model;
  
  static void initialize() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
    );
  }

  static Future<Map<String, String>> translateHospitalData(Hospital hospital, String language) async {
    if (language != 'te') {
      return {
        'name': hospital.name,
        'address': hospital.address,
      };
    }
    
    try {
      final prompt = '''
      Translate the following hospital information to Telugu language.
      Return ONLY as JSON with these fields: name, address
      
      Original:
      Name: ${hospital.name}
      Address: ${hospital.address}
      ''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text;
      
      if (responseText != null) {
        final jsonStr = _extractJsonFromResponse(responseText);
        return json.decode(jsonStr);
      }
    } catch (e) {
      print('Translation error: $e');
    }
    
    return {
      'name': hospital.name,
      'address': hospital.address,
    };
  }

  static String _extractJsonFromResponse(String response) {
    final RegExp jsonRegex = RegExp(r'\{[^{}]*\}');
    final match = jsonRegex.firstMatch(response);
    if (match != null) {
      return match.group(0)!;
    }
    return '{"name":"","address":""}';
  }
}
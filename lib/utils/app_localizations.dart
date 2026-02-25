import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('te', 'IN'),
  ];

  final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Smart Hospital Finder',
      'select_language': 'Select Language',
      'english': 'English',
      'telugu': 'Telugu',
      'login': 'Login',
      'signup': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'forgot_password': 'Forgot Password?',
      'dont_have_account': "Don't have an account?",
      'already_have_account': 'Already have an account?',
      'get_nearby_hospitals': 'Get Nearby Hospitals',
      'get_hospitals_by_health_issue': 'Get Hospitals by Health Issue',
      'nearby_hospitals': 'Nearby Hospitals',
      'hospital_details': 'Hospital Details',
      'government_schemes': 'Government Schemes',
      'you_are_eligible': 'You are eligible',
      'learn_to_apply': 'Learn How to Apply',
      'scheme_application': 'Scheme Application Process',
      'step_by_step_guide': 'Step-by-Step Guide',
      'rating': 'Rating',
      'phone': 'Phone',
      'address': 'Address',
      'distance': 'Distance',
      'km': 'km',
      'specializations': 'Specializations',
      'cardiology': 'Cardiology',
      'fever': 'Fever',
      'orthopedics': 'Orthopedics',
      'pediatrics': 'Pediatrics',
      'gynecology': 'Gynecology',
      'dermatology': 'Dermatology',
      'neurology': 'Neurology',
      'oncology': 'Oncology',
      'emergency': 'Emergency',
      'general_medicine': 'General Medicine',
      'search_hospitals': 'Search Hospitals',
      'loading': 'Loading...',
      'no_hospitals_found': 'No hospitals found nearby',
      'error_occurred': 'An error occurred',
      'try_again': 'Try Again',
      'logout': 'Logout',
      'welcome': 'Welcome',
      'home': 'Home',
      'profile': 'Profile',
      'settings': 'Settings',
      'about': 'About',
      'contact': 'Contact',
      'version': 'Version',
      'developed_by': 'Developed by',
      'privacy_policy': 'Privacy Policy',
      'terms_of_service': 'Terms of Service',
    },
    'te': {
      'app_title': 'స్మార్ట్ హాస్పిటల్ ఫైండర్',
      'select_language': 'భాషను ఎంచుకోండి',
      'english': 'English',
      'telugu': 'తెలుగు',
      'login': 'లాగిన్',
      'signup': 'సైన్ అప్',
      'email': 'ఇమెయిల్',
      'password': 'పాస్‌వర్డ్',
      'confirm_password': 'పాస్‌వర్డ్ నిర్ధారించండి',
      'forgot_password': 'పాస్‌వర్డ్ మరచిపోయారా?',
      'dont_have_account': 'ఖాతా లేదా?',
      'already_have_account': 'ఖాతా ఉందా?',
      'get_nearby_hospitals': 'సమీప హాస్పిటల్స్ పొందండి',
      'get_hospitals_by_health_issue': 'ఆరోగ్య సమస్య ద్వారా హాస్పిటల్స్ పొందండి',
      'nearby_hospitals': 'సమీప హాస్పిటల్స్',
      'hospital_details': 'హాస్పిటల్ వివరాలు',
      'government_schemes': 'ప్రభుత్వ పథకాలు',
      'you_are_eligible': 'మీరు అర్హులు',
      'learn_to_apply': 'ఎలా దరఖాస్తు చేయాలో తెలుసుకోండి',
      'scheme_application': 'పథక దరఖాస్తు ప్రక్రియ',
      'step_by_step_guide': 'దశల వారీ మార్గదర్శకం',
      'rating': 'రేటింగ్',
      'phone': 'ఫోన్',
      'address': 'చిరునామా',
      'distance': 'దూరం',
      'km': 'కి.మీ',
      'specializations': 'ప్రత్యేకతలు',
      'cardiology': 'హృదయ శాస్త్రం',
      'fever': 'జ్వరం',
      'orthopedics': 'అస్థి శాస్త్రం',
      'pediatrics': 'పిల్లల వైద్యం',
      'gynecology': 'స్త్రీ వైద్యం',
      'dermatology': 'చర్మ వైద్యం',
      'neurology': 'నాడీ వైద్యం',
      'oncology': 'కీమోథెరపీ',
      'emergency': 'అత్యవసర',
      'general_medicine': 'సాధారణ వైద్యం',
      'search_hospitals': 'హాస్పిటల్స్ వెతకండి',
      'loading': 'లోడ్ అవుతోంది...',
      'no_hospitals_found': 'సమీపంలో హాస్పిటల్స్ కనుగొనబడలేదు',
      'error_occurred': 'ఒక లోపం సంభవించింది',
      'try_again': 'మళ్లీ ప్రయత్నించండి',
      'logout': 'లాగ్అవుట్',
      'welcome': 'స్వాగతం',
      'home': 'హోమ్',
      'profile': 'ప్రొఫైల్',
      'settings': 'సెట్టింగ్స్',
      'about': 'గురించి',
      'contact': 'సంప్రదించండి',
      'version': 'వెర్షన్',
      'developed_by': 'అభివృద్ధి చేసినవారు',
      'privacy_policy': 'గోప్యతా విధానం',
      'terms_of_service': 'సేవా నిబంధనలు',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'te'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

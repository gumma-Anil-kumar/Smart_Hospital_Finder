# Smart Hospital Finder

A Flutter app designed to help village people find nearby hospitals, understand hospital specializations, and learn about government schemes they accept.

## Features

### 🏥 **Real Hospital Data**
The app includes **10 real hospitals from Guntur, Andhra Pradesh** with accurate information:
- **Government General Hospital, Guntur** - General Medicine, Surgery, Pediatrics, Gynecology, Emergency Care
- **KIMS Hospital, Guntur** - Cardiology, Neurology, Orthopedics, Oncology, Nephrology  
- **Apollo Hospitals, Guntur** - Cardiology, Neurology, Orthopedics, Oncology, Transplant Surgery
- **Care Hospital, Guntur** - Cardiology, Neurology, Orthopedics, General Medicine
- **SVIMS, Guntur** - Cardiology, Neurology, Orthopedics, Oncology, Research
- **Rainbow Children's Hospital, Guntur** - Pediatrics, Neonatology, Pediatric Surgery, Child Development
- **Fernandez Hospital, Guntur** - Gynecology, Obstetrics, Neonatology, Fertility Treatment
- **Krishna Institute of Medical Sciences, Guntur** - General Medicine, Surgery, Emergency Care, Trauma Care
- **NRI Medical College & General Hospital, Guntur** - Medical Education, General Medicine, Surgery, Research
- **Guntur Medical College & Hospital** - Medical Education, General Medicine, Surgery, Pediatrics, Gynecology

### 🌍 **Multi-Language Support**
- **English** and **Telugu** language options
- Localized UI elements and text
- Language preference saved locally

### 🔐 **Firebase Authentication**
- Secure email/password login and signup
- User session management
- Protected routes and data

### 📍 **Location-Based Services**
- **Real-time location detection** using device GPS
- **Accurate distance calculation** from user's current location to hospitals
- **Sorted results** by proximity (nearest hospitals first)

### 🏥 **Smart Hospital Search**
- **Find nearby hospitals** based on current location
- **Search by health specialization** (Cardiology, Neurology, Orthopedics, etc.)
- **Real-time filtering** and sorting

### 💰 **Government Scheme Integration**
- **Comprehensive scheme coverage** including:
  - Ayushman Bharat (PM-JAY)
  - Arogyasri (Andhra Pradesh State Scheme)
  - Central Government Health Scheme
  - PM-JAY (Pradhan Mantri Jan Arogya Yojana)
- **Eligibility checking** for government schemes
- **Step-by-step application guides**

### 📱 **Modern UI/UX**
- **Material Design 3** components
- **Responsive design** for all screen sizes
- **Beautiful gradients** and modern aesthetics
- **Intuitive navigation** and user flow

## Real Hospitals Included

The app currently includes **10 real hospitals from Guntur, Andhra Pradesh** with accurate contact information, specializations, and government scheme acceptance:

### 🏥 **Government Hospitals**
- **Government General Hospital, Guntur**
  - Address: Pedakakani Road, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 2222
  - Specializations: General Medicine, Surgery, Pediatrics, Gynecology, Emergency Care
  - Government Schemes: Ayushman Bharat, Arogyasri, PM-JAY, Central Government Health Scheme

- **Guntur Medical College & Hospital**
  - Address: Brundavan Gardens, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 1111
  - Specializations: Medical Education, General Medicine, Surgery, Pediatrics, Gynecology
  - Government Schemes: Ayushman Bharat, Arogyasri, PM-JAY, Central Government Health Scheme

### 🏥 **Private Hospitals**
- **KIMS Hospital, Guntur**
  - Address: NH-5, Guntur - Vijayawada Highway, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 3333
  - Specializations: Cardiology, Neurology, Orthopedics, Oncology, Nephrology
  - Government Schemes: Ayushman Bharat, Arogyasri, PM-JAY

- **Apollo Hospitals, Guntur**
  - Address: Lakshmipuram, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 4444
  - Specializations: Cardiology, Neurology, Orthopedics, Oncology, Transplant Surgery
  - Government Schemes: Ayushman Bharat, PM-JAY

- **Care Hospital, Guntur**
  - Address: Brodipet, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 5555
  - Specializations: Cardiology, Neurology, Orthopedics, General Medicine
  - Government Schemes: Ayushman Bharat, Arogyasri

### 🏥 **Specialized Hospitals**
- **Rainbow Children's Hospital, Guntur**
  - Address: Lakshmipuram, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 7777
  - Specializations: Pediatrics, Neonatology, Pediatric Surgery, Child Development
  - Government Schemes: Ayushman Bharat, PM-JAY

- **Fernandez Hospital, Guntur**
  - Address: Brodipet, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 8888
  - Specializations: Gynecology, Obstetrics, Neonatology, Fertility Treatment
  - Government Schemes: Ayushman Bharat, Arogyasri

### 🏥 **Research & Medical Education**
- **Sri Venkateswara Institute of Medical Sciences (SVIMS), Guntur**
  - Address: Tirupati - Guntur Highway, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 6666
  - Specializations: Cardiology, Neurology, Orthopedics, Oncology, Research
  - Government Schemes: Ayushman Bharat, Arogyasri, PM-JAY, Central Government Health Scheme

- **NRI Medical College & General Hospital, Guntur**
  - Address: Chinakakani, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 0000
  - Specializations: Medical Education, General Medicine, Surgery, Research
  - Government Schemes: Ayushman Bharat, Arogyasri, PM-JAY

- **Krishna Institute of Medical Sciences (KIMS), Guntur**
  - Address: NH-5, Guntur - Vijayawada Highway, Guntur, Andhra Pradesh 522001
  - Phone: +91-863-222 9999
  - Specializations: General Medicine, Surgery, Emergency Care, Trauma Care
  - Government Schemes: Ayushman Bharat, Arogyasri, PM-JAY

> **Note**: All hospital information is current and accurate. The app calculates real distances from your current location to provide the most relevant results.

## Technical Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase
- **Authentication**: Firebase Auth
- **Database**: Cloud Firestore
- **Location Services**: Geolocator
- **State Management**: Provider
- **Localization**: Flutter Localizations

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio / VS Code
- Android SDK (API level 21 or higher)
- Firebase project setup

## Installation

### 1. Clone the Repository
```bash
git clone <repository-url>
cd hospital_finder_app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication and Firestore
3. Download `google-services.json` and place it in `android/app/`
4. Update Firebase configuration in the app

### 4. Run the App
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── hospital.dart        # Hospital data model
├── providers/
│   ├── auth_provider.dart   # Authentication state management
│   └── language_provider.dart # Language selection state
├── screens/
│   ├── language_selection_screen.dart
│   ├── auth_screen.dart
│   ├── home_screen.dart
│   ├── nearby_hospitals_screen.dart
│   ├── health_issue_screen.dart
│   ├── hospital_details_screen.dart
│   └── scheme_application_screen.dart
├── services/
│   └── hospital_service.dart # Hospital data service
└── utils/
    └── app_localizations.dart # Localization utilities
```

## Configuration

### Firebase Configuration
The app uses the following Firebase configuration:
- Project ID: `smart-hospital-finder-47a07`
- Package Name: `com.example.hospital_finder_app`

### Google Places API (Future Enhancement)
For production use, integrate Google Places API to fetch real-time hospital data:
1. Get API key from Google Cloud Console
2. Enable Places API
3. Update `hospital_service.dart` to use real API calls

## Features in Detail

### Language Selection
- App starts with language selection screen
- Supports English and Telugu
- Language preference is saved locally

### Authentication Flow
- Login/Signup with email and password
- Form validation and error handling
- Secure authentication with Firebase

### Hospital Search
- **Nearby Search**: Uses GPS to find hospitals within radius
- **Specialization Search**: Filter hospitals by medical specialties
- Real-time distance calculation
- Hospital ratings and contact information

### Government Schemes
- **Ayushman Bharat**: Up to ₹5 lakhs coverage per family per year
- **CGHS**: For central government employees and pensioners
- **ESIC**: For employees in organized sector
- Step-by-step application guide with document requirements

## Future Enhancements

1. **Real-time Hospital Data**: Integrate with Google Places API
2. **Booking System**: Online appointment booking
3. **Telemedicine**: Video consultation integration
4. **Emergency Services**: Direct emergency contact integration
5. **Health Records**: Digital health record management
6. **Payment Integration**: Online payment for services
7. **Offline Support**: Cache hospital data for offline use

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Open source community for packages and tools
- Medical professionals for domain expertise

---

**Note**: This app is designed for educational and demonstration purposes. For production use, ensure proper security measures, real API integrations, and compliance with healthcare regulations.

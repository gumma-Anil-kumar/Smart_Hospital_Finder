import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:smart_hospital_finder/models/hospital.dart';
import 'package:smart_hospital_finder/screens/hospital_details_screen.dart';
import 'package:smart_hospital_finder/utils/app_localizations.dart';
import 'package:smart_hospital_finder/services/hospital_service.dart';
import 'package:smart_hospital_finder/providers/language_provider.dart';
import 'package:smart_hospital_finder/services/translation_service.dart';

class NearbyHospitalsScreen extends StatefulWidget {
  final String? title;
  final List<Hospital>? hospitals;
  final String? selectedIssue;
  final Map<String, dynamic>? analysisResult;

  const NearbyHospitalsScreen({
    super.key,
    this.title,
    this.hospitals,
    this.selectedIssue,
    this.analysisResult,
  });

  @override
  State<NearbyHospitalsScreen> createState() => _NearbyHospitalsScreenState();
}

class _NearbyHospitalsScreenState extends State<NearbyHospitalsScreen> {
  List<Hospital> _hospitals = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _error;
  Map<String, Map<String, String>> _translatedData = {};
  String? _locationDeniedMessage;

  @override
  void initState() {
    super.initState();
    if (widget.hospitals != null) {
      _hospitals = widget.hospitals!;
      _isLoading = false;
      _translateHospitalData();
    } else {
      _checkLocationAndGetHospitals();
    }
  }

  Future<void> _checkLocationAndGetHospitals() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _locationDeniedMessage = 'Location services are disabled. Please enable location services to find nearby hospitals.';
        });
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _locationDeniedMessage = 'Location permission denied. Please grant location permission to find nearby hospitals.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLoading = false;
          _locationDeniedMessage = 'Location permission permanently denied. Please enable location permission in app settings.';
        });
        return;
      }

      // Get location and fetch hospitals
      await _getNearbyHospitals();
      
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _translateHospitalData() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    if (languageProvider.locale.languageCode != 'te') return;
    
    try {
      Map<String, Map<String, String>> translations = {};
      for (var hospital in _hospitals) {
        final translated = await TranslationService.translateHospitalData(
          hospital, 
          languageProvider.locale.languageCode
        );
        translations[hospital.id] = translated;
      }
      
      if (mounted) {
        setState(() {
          _translatedData = translations;
        });
      }
    } catch (e) {
      debugPrint('Translation error: $e');
    }
  }

  Future<void> _getNearbyHospitals() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _error = null;
          _locationDeniedMessage = null;
        });
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 30));

      List<Hospital> hospitals;

      if (widget.selectedIssue != null && widget.selectedIssue!.isNotEmpty) {
        hospitals = await HospitalService.getHospitalsBySpecialization(
          widget.selectedIssue!,
          position.latitude,
          position.longitude,
        );
      } else {
        hospitals = await HospitalService.getNearbyHospitals(
          position.latitude,
          position.longitude,
        );
      }

      if (mounted) {
        setState(() {
          _hospitals = hospitals;
          _isLoading = false;
        });
        
        // Translate after loading
        _translateHospitalData();
      }
      
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshHospitals() async {
    setState(() {
      _isRefreshing = true;
    });
    await _checkLocationAndGetHospitals();
    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
    }
  }

  Color _getUrgencyColor(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'emergency':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.amber;
      default:
        return Colors.green;
    }
  }

  IconData _getUrgencyIcon(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'emergency':
        return Icons.warning_amber_rounded;
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.timer;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    bool isTelugu = languageProvider.locale.languageCode == 'te';
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 360;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isTelugu 
              ? 'సమీప ఆసుపత్రులు'
              : (widget.title ?? localizations.get('nearby_hospitals') ?? 'Nearby Hospitals'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!_isLoading && _hospitals.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refreshHospitals,
              tooltip: isTelugu ? 'రిఫ్రెష్ చేయండి' : 'Refresh',
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshHospitals,
        color: const Color(0xFF1976D2),
        child: _buildBody(localizations, isTelugu, isSmallScreen),
      ),
    );
  }

  Widget _buildBody(AppLocalizations localizations, bool isTelugu, bool isSmallScreen) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1976D2)),
            ),
            const SizedBox(height: 16),
            Text(
              isTelugu ? 'లోడ్ అవుతోంది...' : 'Loading hospitals...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isTelugu ? 'దయచేసి వేచి ఉండండి' : 'Please wait while we find nearby hospitals',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    if (_locationDeniedMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                _locationDeniedMessage!,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Geolocator.openLocationSettings();
                },
                icon: const Icon(Icons.settings),
                label: Text(isTelugu ? 'సెట్టింగ్లకు వెళ్లండి' : 'Open Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _checkLocationAndGetHospitals,
                child: Text(isTelugu ? 'మళ్లీ ప్రయత్నించండి' : 'Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                isTelugu ? 'ఎర్రర్ సంభవించింది' : 'An error occurred',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _refreshHospitals,
                icon: const Icon(Icons.refresh),
                label: Text(isTelugu ? 'మళ్లీ ప్రయత్నించండి' : 'Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_hospitals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_hospital_outlined, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                isTelugu 
                    ? 'సమీపంలో ఆసుపత్రులు కనుగొనబడలేదు'
                    : (localizations.get('no_hospitals_found') ?? 'No hospitals found nearby'),
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isTelugu
                    ? 'దయచేసి మీ స్థానాన్ని తనిఖీ చేసి మళ్లీ ప్రయత్నించండి'
                    : 'Please check your location and try again',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _refreshHospitals,
                icon: const Icon(Icons.refresh),
                label: Text(isTelugu ? 'మళ్లీ శోధించండి' : 'Search Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Result count header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_hospitals.length} ${isTelugu ? 'ఆసుపత్రులు కనుగొనబడ్డాయి' : 'hospitals found'}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              if (_isRefreshing)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1976D2)),
                  ),
                ),
            ],
          ),
        ),
        
        // Show AI Analysis if available
        if (widget.analysisResult != null) ...[
          _buildAIAnalysisCard(isTelugu),
        ],
        
        // Hospital List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _hospitals.length,
            itemBuilder: (context, index) {
              final hospital = _hospitals[index];
              return _buildHospitalCard(context, hospital, localizations, isTelugu);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAIAnalysisCard(bool isTelugu) {
    final urgency = widget.analysisResult!['urgency'] ?? 'normal';
    final urgencyColor = _getUrgencyColor(urgency);
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            urgencyColor.withOpacity(0.1),
            urgencyColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: urgencyColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: urgencyColor.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                  color: urgencyColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getUrgencyIcon(urgency),
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTelugu ? 'AI విశ్లేషణ ఫలితాలు' : 'AI Analysis Results',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      isTelugu ? 'స్మార్ట్ హెల్త్ సూచనలు' : 'Smart Health Recommendations',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: urgencyColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  urgency.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.recommend, size: 16, color: Colors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${isTelugu ? 'సిఫార్సు చేసిన విభాగాలు' : 'Recommended Specializations'}: ',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (widget.analysisResult!['specializations_needed'] as List).map((spec) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Text(
                  spec,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
          if (widget.analysisResult!.containsKey('explanation')) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.analysisResult!['explanation'],
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHospitalCard(
    BuildContext context,
    Hospital hospital,
    AppLocalizations localizations,
    bool isTelugu,
  ) {
    // Check if this hospital matches recommended specializations
    bool isRecommended = false;
    List<String> matchingSpecializations = [];
    
    if (widget.analysisResult != null) {
      final recommendedSpecs = List<String>.from(
        widget.analysisResult!['specializations_needed'] ?? []
      );
      
      // Find which specializations match
      matchingSpecializations = hospital.specializations.where((spec) {
        return recommendedSpecs.any(
          (rec) => spec.toLowerCase().contains(rec.toLowerCase())
        );
      }).toList();
      
      isRecommended = matchingSpecializations.isNotEmpty;
    }
    
    // Get translated name and address
    String displayName = isTelugu && _translatedData.containsKey(hospital.id)
        ? _translatedData[hospital.id]!['name'] ?? hospital.name
        : hospital.name;
        
    String displayAddress = isTelugu && _translatedData.containsKey(hospital.id)
        ? _translatedData[hospital.id]!['address'] ?? hospital.address
        : hospital.address;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: isRecommended ? 8 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isRecommended 
              ? BorderSide(color: Colors.green.shade400, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => HospitalDetailsScreen(
                  hospital: hospital,
                  translatedName: displayName,
                  translatedAddress: displayAddress,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hospital Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.local_hospital,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star, size: 14, color: Color(0xFFFFB74D)),
                              const SizedBox(width: 4),
                              Text(
                                '${hospital.rating}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFFF9800),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey[400],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(Icons.location_on, size: 12, color: Colors.grey[500]),
                              const SizedBox(width: 4),
                              Text(
                                '${hospital.distance.toStringAsFixed(1)} ${isTelugu ? 'కి.మీ' : 'km'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isRecommended)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.green, Color(0xFF4CAF50)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isTelugu ? 'సిఫార్సు' : 'BEST',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 14),
                
                // Contact Information
                _buildInfoRow(
                  Icons.phone, 
                  hospital.phone, 
                  isTelugu ? 'ఫోన్' : 'Phone',
                  isTelugu
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.location_on, 
                  displayAddress, 
                  isTelugu ? 'చిరునామా' : 'Address',
                  isTelugu
                ),
                
                const SizedBox(height: 12),
                
                // Specializations Section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTelugu ? 'ప్రత్యేకతలు:' : 'Specializations:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hospital.specializations.take(5).map((spec) {
                        bool isMatch = matchingSpecializations.contains(spec);
                        
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isMatch ? Colors.green.shade50 : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: isMatch ? Colors.green.shade200 : Colors.blue.shade200,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            spec,
                            style: TextStyle(
                              fontSize: 11,
                              color: isMatch ? Colors.green.shade800 : Colors.blue.shade800,
                              fontWeight: isMatch ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (hospital.specializations.length > 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          isTelugu 
                              ? '+${hospital.specializations.length - 5} మరిన్ని ప్రత్యేకతలు'
                              : '+${hospital.specializations.length - 5} more specializations',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, String label, bool isTelugu) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
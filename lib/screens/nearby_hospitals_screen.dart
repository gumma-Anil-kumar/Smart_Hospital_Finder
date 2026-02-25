import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:smart_hospital_finder/models/hospital.dart';
import 'package:smart_hospital_finder/screens/hospital_details_screen.dart';
import 'package:smart_hospital_finder/utils/app_localizations.dart';
import 'package:smart_hospital_finder/services/hospital_service.dart';
import 'package:smart_hospital_finder/providers/language_provider.dart';

class NearbyHospitalsScreen extends StatefulWidget {
  final String? title;
  final List<Hospital>? hospitals;
  final String? selectedIssue;
  final Map<String, dynamic>? analysisResult; // Add this parameter

  const NearbyHospitalsScreen({
    super.key,
    this.title,
    this.hospitals,
    this.selectedIssue,
    this.analysisResult, // Add this
  });

  @override
  State<NearbyHospitalsScreen> createState() => _NearbyHospitalsScreenState();
}

class _NearbyHospitalsScreenState extends State<NearbyHospitalsScreen> {
  List<Hospital> _hospitals = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.hospitals != null) {
      _hospitals = widget.hospitals!;
      _isLoading = false;
    } else {
      _getNearbyHospitals();
    }
  }

  Future<void> _getNearbyHospitals() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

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

      setState(() {
        _hospitals = hospitals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // Helper function to get urgency color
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

  // Helper function to get urgency icon
  IconData _getUrgencyIcon(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'emergency':
        return Icons.warning;
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.timer;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    bool isTelugu = languageProvider.locale.languageCode == 'te';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? localizations.get('nearby_hospitals')),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildBody(localizations, isTelugu),
    );
  }

  Widget _buildBody(AppLocalizations localizations, bool isTelugu) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _getNearbyHospitals,
              child: Text(localizations.get('try_again')),
            ),
          ],
        ),
      );
    }

    if (_hospitals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_hospital_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              localizations.get('no_hospitals_found'),
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Show AI Analysis if available
        if (widget.analysisResult != null) ...[
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getUrgencyColor(widget.analysisResult!['urgency']).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getUrgencyColor(widget.analysisResult!['urgency']),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _getUrgencyIcon(widget.analysisResult!['urgency']),
                      color: _getUrgencyColor(widget.analysisResult!['urgency']),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isTelugu ? 'AI విశ్లేషణ' : 'AI Analysis',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _getUrgencyColor(widget.analysisResult!['urgency']),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${isTelugu ? 'అవసరం' : 'Urgency'}: ${widget.analysisResult!['urgency']}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _getUrgencyColor(widget.analysisResult!['urgency']),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${isTelugu ? 'సిఫార్సు చేసిన విభాగాలు' : 'Recommended'}: ${(widget.analysisResult!['specializations_needed'] as List).join(', ')}',
                  style: const TextStyle(fontSize: 13),
                ),
                if (widget.analysisResult!.containsKey('explanation')) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.analysisResult!['explanation'],
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                ],
              ],
            ),
          ),
        ],
        
        // Hospital List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _hospitals.length,
            itemBuilder: (context, index) {
              final hospital = _hospitals[index];
              return _buildHospitalCard(context, hospital, localizations);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHospitalCard(
    BuildContext context,
    Hospital hospital,
    AppLocalizations localizations,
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

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isRecommended 
            ? BorderSide(color: Colors.green, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => HospitalDetailsScreen(hospital: hospital),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // First Row: Hospital Icon, Name, Rating, and Recommended Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Icon(Icons.local_hospital, color: Colors.blue, size: 25),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hospital.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, size: 16, color: Colors.amber[600]),
                            const SizedBox(width: 4),
                            Text(
                              '${hospital.rating}',
                              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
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
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'RECOMMENDED',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Contact Information
              _buildInfoRow(Icons.phone, hospital.phone, localizations.get('phone')),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.location_on, hospital.address, localizations.get('address')),
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.directions_walk,
                '${hospital.distance.toStringAsFixed(1)} ${localizations.get('km')}',
                localizations.get('distance'),
              ),
              
              const SizedBox(height: 12),
              
              // Specializations Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Specializations:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Show first 3 specializations with chips
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: hospital.specializations.take(5).map((spec) {
                      // Check if this specialization matches what user needs
                      bool isMatch = matchingSpecializations.contains(spec);
                      
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isMatch ? Colors.green.shade50 : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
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
                            fontWeight: isMatch ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (hospital.specializations.length > 5)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '+${hospital.specializations.length - 5} more',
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
    );
  }

  Widget _buildInfoRow(IconData icon, String text, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey[700], fontSize: 14),
          ),
        ),
      ],
    );
  }
}
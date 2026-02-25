import 'package:flutter/material.dart';
import 'package:smart_hospital_finder/utils/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class SchemeApplicationScreen extends StatelessWidget {
  final List<String> schemes;

  const SchemeApplicationScreen({
    super.key,
    required this.schemes,
  });

  // Government Scheme URLs - Made static and const
  static const Map<String, String> eligibilityUrls = {
    "Ayushman Bharat": "https://beneficiary.nha.gov.in/",
    "PM-JAY": "https://beneficiary.nha.gov.in/",
    "Arogyasri": "https://www.ysraarogyasri.ap.gov.in/",
    "Central Government Health Scheme": "https://cghs.mohfw.gov.in/",
  };

  static const Map<String, String> applyUrls = {
    "Ayushman Bharat": "https://pmjay.gov.in/",
    "PM-JAY": "https://pmjay.gov.in/",
    "Arogyasri": "https://www.ysraarogyasri.ap.gov.in/",
    "Central Government Health Scheme": "https://services.india.gov.in/service/detail/apply-online-for-central-government-health-scheme-plastic-card",
  };

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.get('scheme_application')),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue, Colors.lightBlue],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0), // Reduced padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header - Made more compact
                Container(
                  padding: const EdgeInsets.all(12.0), // Reduced padding
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40, // Reduced size
                        height: 40, // Reduced size
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.account_balance,
                          color: Colors.blue,
                          size: 20, // Reduced size
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizations.get('step_by_step_guide'),
                              style: TextStyle(
                                fontSize: 16, // Reduced font size
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Learn how to apply for government schemes',
                              style: TextStyle(
                                fontSize: 12, // Reduced font size
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 12), // Reduced spacing
                
                // Available Schemes
                Text(
                  'Available Schemes:',
                  style: TextStyle(
                    fontSize: 16, // Reduced font size
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                
                const SizedBox(height: 8), // Reduced spacing
                
                // Schemes List - Made scrollable
                Expanded(
                  flex: 2, // Give more space to schemes list
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SingleChildScrollView( // Make schemes scrollable
                      child: Column(
                        children: schemes.map((scheme) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 6), // Reduced margin
                            padding: const EdgeInsets.all(10), // Reduced padding
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.blue.shade100),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle, color: Colors.green, size: 18), // Reduced size
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        scheme,
                                        style: const TextStyle(
                                          fontSize: 14, // Reduced font size
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8), // Reduced spacing

                                // Buttons - Made smaller
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 32, // Fixed height for button
                                        child: ElevatedButton(
                                          onPressed: () {
                                            final url = eligibilityUrls[scheme];
                                            if (url != null) {
                                              _launchURL(url);
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            padding: EdgeInsets.zero, // Remove default padding
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 12, // Smaller font
                                            ),
                                          ),
                                          child: const Text("Check Eligibility"),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8), // Reduced spacing
                                    Expanded(
                                      child: SizedBox(
                                        height: 32, // Fixed height for button
                                        child: ElevatedButton(
                                          onPressed: () {
                                            final url = applyUrls[scheme];
                                            if (url != null) {
                                              _launchURL(url);
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue,
                                            padding: EdgeInsets.zero, // Remove default padding
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 12, // Smaller font
                                            ),
                                          ),
                                          child: const Text("Apply Now"),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8), // Reduced spacing
                
                // Steps Guide - Made scrollable with flex
                Expanded(
                  flex: 3, // Give more space to steps guide
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        _buildStepCard(
                          stepNumber: 1,
                          title: 'Check Eligibility',
                          description: 'Verify if you meet the criteria.',
                          icon: Icons.verified_user,
                          color: Colors.green,
                        ),
                        _buildStepCard(
                          stepNumber: 2,
                          title: 'Gather Documents',
                          description: 'Collect Aadhaar, income certificate, etc.',
                          icon: Icons.folder,
                          color: Colors.blue,
                        ),
                        _buildStepCard(
                          stepNumber: 3,
                          title: 'Visit Hospital',
                          description: 'Go to hospital admin office.',
                          icon: Icons.local_hospital,
                          color: Colors.red,
                        ),
                        _buildStepCard(
                          stepNumber: 4,
                          title: 'Fill Application',
                          description: 'Complete form with accurate info.',
                          icon: Icons.edit,
                          color: Colors.orange,
                        ),
                        _buildStepCard(
                          stepNumber: 5,
                          title: 'Submit Application',
                          description: 'Submit with required documents.',
                          icon: Icons.send,
                          color: Colors.purple,
                        ),
                        _buildStepCard(
                          stepNumber: 6,
                          title: 'Follow Up',
                          description: 'Track application status.',
                          icon: Icons.track_changes,
                          color: Colors.teal,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 8), // Reduced spacing
                
                // Important Notes - Made more compact
                Container(
                  padding: const EdgeInsets.all(10), // Reduced padding
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info,
                        color: Colors.amber[700],
                        size: 18, // Reduced size
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Carry original docs + copies. Processing: 1-4 weeks.',
                          style: TextStyle(
                            color: Colors.amber[800],
                            fontSize: 11, // Smaller font
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2, // Limit to 2 lines
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCard({
    required int stepNumber,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8), // Reduced margin
      padding: const EdgeInsets.all(12), // Reduced padding
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Number - Smaller
          Container(
            width: 30, // Reduced size
            height: 30, // Reduced size
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14, // Smaller font
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: color,
                      size: 16, // Reduced size
                    ),
                    const SizedBox(width: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14, // Smaller font
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11, // Smaller font
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                  maxLines: 2, // Limit to 2 lines
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
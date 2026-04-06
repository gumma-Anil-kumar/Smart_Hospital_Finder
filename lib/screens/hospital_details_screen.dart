import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_hospital_finder/models/hospital.dart';
import 'package:smart_hospital_finder/screens/scheme_application_screen.dart';
import 'package:smart_hospital_finder/utils/app_localizations.dart';
import 'package:smart_hospital_finder/providers/language_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class HospitalDetailsScreen extends StatelessWidget {
  final Hospital hospital;
  final String? translatedName;
  final String? translatedAddress;

  const HospitalDetailsScreen({
    super.key,
    required this.hospital,
    this.translatedName,
    this.translatedAddress,
  });

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  static const Map<String, Map<String, String>> schemeUrls = {
    'Ayushman Bharat': {
      'eligibility': 'https://beneficiary.nha.gov.in/',
      'apply': 'https://pmjay.gov.in/',
    },
    'PM-JAY': {
      'eligibility': 'https://beneficiary.nha.gov.in/',
      'apply': 'https://pmjay.gov.in/',
    },
    'Arogyasri': {
      'eligibility': 'https://www.ysraarogyasri.ap.gov.in/',
      'apply': 'https://www.ysraarogyasri.ap.gov.in/',
    },
    'Central Government Health Scheme': {
      'eligibility': 'https://cghs.mohfw.gov.in/',
      'apply': 'https://services.india.gov.in/service/detail/apply-online-for-central-government-health-scheme-plastic-card',
    },
  };

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isTelugu = languageProvider.locale.languageCode == 'te';
    
    final displayName = isTelugu && translatedName != null ? translatedName! : hospital.name;
    final displayAddress = isTelugu && translatedAddress != null ? translatedAddress! : hospital.address;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Custom App Bar with Hero Effect
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Colors.blue.shade700,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.shade800,
                      Colors.blue.shade600,
                      Colors.lightBlue.shade400,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.local_hospital,
                                size: 35,
                                color: Colors.blue,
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
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${hospital.rating}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Container(
                                        width: 4,
                                        height: 4,
                                        margin: const EdgeInsets.symmetric(horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.5),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '${hospital.distance.toStringAsFixed(1)} ${isTelugu ? 'కి.మీ' : 'km'}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          
          // Content
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Contact Information Card
                _buildInfoCard(
                  context,
                  isTelugu ? 'సంప్రదింపు సమాచారం' : 'Contact Information',
                  Icons.contact_phone,
                  Colors.blue,
                  [
                    _buildInfoTile(Icons.phone, isTelugu ? 'ఫోన్' : 'Phone', hospital.phone),
                    _buildInfoTile(Icons.location_on, isTelugu ? 'చిరునామా' : 'Address', displayAddress),
                    _buildInfoTile(Icons.directions_walk, isTelugu ? 'దూరం' : 'Distance', 
                      '${hospital.distance.toStringAsFixed(1)} ${isTelugu ? 'కి.మీ' : 'km'}'),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Specializations Card
                _buildInfoCard(
                  context,
                  isTelugu ? 'చికిత్సలు' : 'Specializations',
                  Icons.medical_services,
                  Colors.green,
                  [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hospital.specializations.map((spec) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.shade50,
                                Colors.green.shade100,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.green.shade200,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            spec,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Government Schemes Card
                if (hospital.governmentSchemes.isNotEmpty)
                  _buildInfoCard(
                    context,
                    isTelugu ? 'ప్రభుత్వ పథకాలు' : 'Government Schemes',
                    Icons.account_balance,
                    Colors.orange,
                    hospital.governmentSchemes.map((scheme) {
                      final schemeInfo = schemeUrls[scheme];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.orange.shade200,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      size: 18,
                                      color: Colors.orange.shade700,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        scheme,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.orange.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (schemeInfo != null) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () => _launchURL(schemeInfo['eligibility']!),
                                          icon: Icon(
                                            Icons.verified_user,
                                            size: 16,
                                            color: Colors.green.shade700,
                                          ),
                                          label: Text(
                                            isTelugu ? 'అర్హత తనిఖీ' : 'Check Eligibility',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green.shade700,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: Colors.green.shade300),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () => _launchURL(schemeInfo['apply']!),
                                          icon: const Icon(
                                            Icons.assignment,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                          label: Text(
                                            isTelugu ? 'దరఖాస్తు' : 'Apply Now',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    }).toList(),
                  ),
                
                const SizedBox(height: 16),
                
                // Action Button
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => SchemeApplicationScreen(
                            schemes: hospital.governmentSchemes,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.school),
                    label: Text(
                      isTelugu ? 'దరఖాస్తు ప్రక్రియ తెలుసుకోండి' : 'Learn Application Process',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: Colors.grey[700], fontSize: 14),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_hospital_finder/utils/app_localizations.dart';
import 'package:smart_hospital_finder/providers/language_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SchemeApplicationScreen extends StatelessWidget {
  final List<String> schemes;

  const SchemeApplicationScreen({
    super.key,
    required this.schemes,
  });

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
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isTelugu = languageProvider.locale.languageCode == 'te';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back Button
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
                      const SizedBox(height: 8),
                      // Icon and Title
                      const Icon(
                        Icons.account_balance,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isTelugu 
                            ? 'పథక దరఖాస్తు ప్రక్రియ'
                            : 'Scheme Application Process',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isTelugu 
                            ? 'ప్రభుత్వ పథకాలకు దరఖాస్తు చేసుకోవడానికి దశల వారీ మార్గదర్శి'
                            : 'Step-by-step guide to apply for government schemes',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Available Schemes Card
                    Container(
                      padding: const EdgeInsets.all(16),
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.verified,
                                  color: Colors.blue.shade700,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                isTelugu ? 'అందుబాటులో ఉన్న పథకాలు' : 'Available Schemes',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...schemes.map((scheme) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.blue.shade50,
                                    Colors.blue.shade100,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          scheme,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            final url = eligibilityUrls[scheme];
                                            if (url != null) _launchURL(url);
                                          },
                                          style: OutlinedButton.styleFrom(
                                            side: BorderSide(color: Colors.green.shade400),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            textStyle: const TextStyle(fontSize: 11),
                                          ),
                                          child: Text(
                                            isTelugu ? 'అర్హత తనిఖీ' : 'Check Eligibility',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            final url = applyUrls[scheme];
                                            if (url != null) _launchURL(url);
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            textStyle: const TextStyle(fontSize: 11),
                                          ),
                                          child: Text(
                                            isTelugu ? 'దరఖాస్తు చేయండి' : 'Apply Now',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Steps Guide Card
                    Container(
                      padding: const EdgeInsets.all(16),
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
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.timeline,
                                  color: Colors.orange.shade700,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                isTelugu ? 'దరఖాస్తు దశలు' : 'Application Steps',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildStepCard(
                            stepNumber: 1,
                            title: isTelugu ? 'అర్హత తనిఖీ' : 'Check Eligibility',
                            description: isTelugu 
                                ? 'మీరు పథకానికి అర్హులో కాదో తనిఖీ చేసుకోండి'
                                : 'Verify if you meet the criteria for the scheme',
                            icon: Icons.verified_user,
                            color: Colors.green,
                          ),
                          _buildStepCard(
                            stepNumber: 2,
                            title: isTelugu ? 'పత్రాలు సేకరించండి' : 'Gather Documents',
                            description: isTelugu
                                ? 'ఆధార్, ఆదాయ ధృవీకరణ పత్రం మొదలైనవి సేకరించండి'
                                : 'Collect Aadhaar, income certificate, and other required documents',
                            icon: Icons.folder,
                            color: Colors.blue,
                          ),
                          _buildStepCard(
                            stepNumber: 3,
                            title: isTelugu ? 'ఆసుపత్రిని సందర్శించండి' : 'Visit Hospital',
                            description: isTelugu
                                ? 'ఆసుపత్రి పరిపాలనా కార్యాలయానికి వెళ్లండి'
                                : 'Go to the hospital administrative office',
                            icon: Icons.local_hospital,
                            color: Colors.red,
                          ),
                          _buildStepCard(
                            stepNumber: 4,
                            title: isTelugu ? 'దరఖాస్తు పూరించండి' : 'Fill Application',
                            description: isTelugu
                                ? 'ఖచ్చితమైన సమాచారంతో ఫారమ్ పూరించండి'
                                : 'Complete the form with accurate information',
                            icon: Icons.edit,
                            color: Colors.orange,
                          ),
                          _buildStepCard(
                            stepNumber: 5,
                            title: isTelugu ? 'దరఖాస్తు సమర్పించండి' : 'Submit Application',
                            description: isTelugu
                                ? 'అన్ని అవసరమైన పత్రాలతో సమర్పించండి'
                                : 'Submit with all required documents',
                            icon: Icons.send,
                            color: Colors.purple,
                          ),
                          _buildStepCard(
                            stepNumber: 6,
                            title: isTelugu ? 'ఫాలో అప్' : 'Follow Up',
                            description: isTelugu
                                ? 'మీ దరఖాస్తు స్థితిని ట్రాక్ చేయండి'
                                : 'Track your application status',
                            icon: Icons.track_changes,
                            color: Colors.teal,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Important Note Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.amber.shade50,
                            Colors.amber.shade100,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.amber.shade300),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.info,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isTelugu
                                  ? 'ముఖ్యం: అసలు పత్రాలు మరియు కాపీలు ఎల్లప్పుడూ తీసుకెళ్లండి. ప్రాసెసింగ్ సమయం 1-4 వారాల వరకు ఉండవచ్చు.'
                                  : 'Important: Always carry original documents and keep photocopies. Processing time may vary from 1-4 weeks.',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.brown.shade800,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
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
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: color,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
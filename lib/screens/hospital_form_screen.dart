import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

class HospitalFormScreen extends StatefulWidget {
  const HospitalFormScreen({super.key});

  @override
  State<HospitalFormScreen> createState() => _HospitalFormScreenState();
}

class _HospitalFormScreenState extends State<HospitalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  bool _isLoading = false;

  // Multi-select lists
  final List<String> _allTreatments = [
    'Cardiology',
    'Neurology',
    'Orthopedics',
    'Gynecology',
    'Pediatrics',
    'Dermatology',
    'ENT',
    'Oncology',
  ];

  final List<String> _allSchemes = [
    'Aarogyasri',
    'EHS',
    'PMJAY',
    'Employee Health Scheme',
    'Private Insurance',
  ];

  List<String> _selectedTreatments = [];
  List<String> _selectedSchemes = [];

  @override
  void initState() {
    super.initState();
    _loadHospitalData();
  }

  // Load hospital data if exists
  Future<void> _loadHospitalData() async {
    setState(() => _isLoading = true);

    final userId = _auth.currentUser!.uid;
    final doc = await _firestore.collection('hospitals').doc(userId).get();

    if (doc.exists) {
      final data = doc.data()!;
      _nameController.text = data['name'] ?? '';
      _addressController.text = data['address'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _latitudeController.text = data['latitude']?.toString() ?? '';
      _longitudeController.text = data['longitude']?.toString() ?? '';
      _selectedTreatments = List<String>.from(data['treatments'] ?? []);
      _selectedSchemes = List<String>.from(data['schemes'] ?? []);
    }

    setState(() => _isLoading = false);
  }

  // Automatically detect location
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enable location services')),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission permanently denied')),
      );
      return;
    }

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _latitudeController.text = position.latitude.toString();
      _longitudeController.text = position.longitude.toString();
    });
  }

  // Save data to Firestore
  Future<void> _saveHospitalData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userId = _auth.currentUser!.uid;

    await _firestore.collection('hospitals').doc(userId).set({
      'name': _nameController.text.trim(),
      'address': _addressController.text.trim(),
      'phone': _phoneController.text.trim(),
      'latitude': double.tryParse(_latitudeController.text) ?? 0.0,
      'longitude': double.tryParse(_longitudeController.text) ?? 0.0,
      'treatments': _selectedTreatments,
      'schemes': _selectedSchemes,
      'createdBy': userId,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Hospital details saved successfully ✅")),
    );

    setState(() => _isLoading = false);
  }

  // Checkbox list widget
  Widget _buildMultiSelect({
    required String title,
    required List<String> options,
    required List<String> selectedList,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.medical_services, color: Color(0xFF1976D2)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1976D2))),
        children: options
            .map((option) => CheckboxListTile(
                  title: Text(option),
                  value: selectedList.contains(option),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        selectedList.add(option);
                      } else {
                        selectedList.remove(option);
                      }
                    });
                  },
                ))
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/hospital_bg1.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("Hospital Registration Form"),
            backgroundColor: const Color(0xFF1976D2).withOpacity(0.9),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1976D2)),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        // Header Card
                        Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(Icons.medical_services, size: 40, color: Color(0xFF1976D2)),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    "Register Your Hospital Details",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1976D2),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Form Container
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: "Hospital Name",
                                  prefixIcon: Icon(Icons.local_hospital, color: Color(0xFF1976D2)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ),
                                validator: (value) =>
                                    value!.isEmpty ? "Please enter hospital name" : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _addressController,
                                decoration: const InputDecoration(
                                  labelText: "Hospital Address",
                                  prefixIcon: Icon(Icons.location_on, color: Color(0xFF1976D2)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ),
                                validator: (value) => value!.isEmpty
                                    ? "Please enter hospital address"
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: "Phone Number",
                                  prefixIcon: Icon(Icons.phone, color: Color(0xFF1976D2)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ),
                                validator: (value) =>
                                    value!.isEmpty ? "Please enter phone number" : null,
                              ),
                              const SizedBox(height: 20),
                              
                              _buildMultiSelect(
                                title: "Treatments Offered",
                                options: _allTreatments,
                                selectedList: _selectedTreatments,
                              ),
                              const SizedBox(height: 16),
                              
                              _buildMultiSelect(
                                title: "Schemes Accepted",
                                options: _allSchemes,
                                selectedList: _selectedSchemes,
                              ),
                              const SizedBox(height: 20),
                              
                              TextFormField(
                                controller: _latitudeController,
                                decoration: const InputDecoration(
                                  labelText: "Latitude",
                                  prefixIcon: Icon(Icons.map, color: Color(0xFF1976D2)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 16),
                              
                              TextFormField(
                                controller: _longitudeController,
                                decoration: const InputDecoration(
                                  labelText: "Longitude",
                                  prefixIcon: Icon(Icons.map, color: Color(0xFF1976D2)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 16),
                              
                              ElevatedButton.icon(
                                onPressed: _getCurrentLocation,
                                icon: const Icon(Icons.my_location),
                                label: const Text("Detect Location Automatically"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  minimumSize: const Size(double.infinity, 50),
                                ),
                              ),
                              const SizedBox(height: 20),
                              
                              ElevatedButton(
                                onPressed: _saveHospitalData,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1976D2),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  minimumSize: const Size(double.infinity, 50),
                                  elevation: 4,
                                ),
                                child: const Text("Save & Update Hospital Details"),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
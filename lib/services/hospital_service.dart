import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_hospital_finder/models/hospital.dart';
class HospitalService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _hospitalsCollection = 'hospitals';
  static final List<Hospital> _localHospitals = [
   
  Hospital(
    id: '1',
    name: 'Government General Hospital, Guntur',
    address: 'Pedakakani Road, Guntur, Andhra Pradesh 522001',
    phone: '+91-863-222 2222',
    rating: 4.2,
    distance: 0.0,
    specializations: ['Fever','Cough','Headache','Chest pain','Stomach ache','Fracture','Heart problems',
    'Diabetes','Fracture','Heart problems','General Medicine', 'Surgery', 'Pediatrics', 'Gynecology', 'Emergency Care', 'Traumatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY', 'Central Government Health Scheme'],
    latitude: 16.2991,
    longitude: 80.4575,
  ),
  Hospital(
    id: '2',
    name: 'KIMS ICON Hospital, Vizag Highway',
    address: 'Vizag Highway, Navabharath Nagar, Guntur, Andhra Pradesh 522001',
    phone: '+91-863-222 3333',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Heart problems','Cardiology', 'Neurology', 'Orthopedics', 'Oncology', 'Nephrology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 16.3340,
    longitude: 80.4513,
  ),
  Hospital(
    id: '3',
    name: 'Apollo Hospitals, Vijayawada',
    address: 'Door No 8-50-81, Govada Village, Penamaluru Mandal, Vijayawada, Andhra Pradesh 520008',
    phone: '+91-866-242 2222',
    rating: 4.6,
    distance: 0.0,
    specializations: ['Cardiology', 'Neurology', 'Orthopedics', 'Oncology', 'Transplant Surgery'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 16.4729,
    longitude: 80.7018,
  ),
  Hospital(
    id: '4',
    name: 'Care Hospital, Vijayawada',
    address: 'Picket Road, Sriram Nagar, Vijayawada, Andhra Pradesh 520008',
    phone: '+91-866-257 4444',
    rating: 4.3,
    distance: 0.0,
    specializations: ['Cardiology', 'Neurology', 'Orthopedics', 'General Medicine'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri'],
    latitude: 16.5142,
    longitude: 80.6411,
  ),
  Hospital(
    id: '5',
    name: 'Medicover Hospitals, Vijayawada',
    address: 'M.G. Road, Near Benz Circle, Vijayawada, Andhra Pradesh 520010',
    phone: '+91-866-662 4444',
    rating: 4.4,
    distance: 0.0,
    specializations: ['Cardiology', 'Neurology', 'Gastroenterology', 'Orthopedics', 'Emergency Care'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 16.5175,
    longitude: 80.6302,
  ),
  Hospital(
    id: '6',
    name: 'Rainbow Children\'s Hospital, Vijayawada',
    address: '40-1-3A, Jawaharlal Nehru Road, Governorpet, Vijayawada, Andhra Pradesh 520002',
    phone: '+91-866-246 6666',
    rating: 4.7,
    distance: 0.0,
    specializations: ['Pediatrics', 'Neonatology', 'Pediatric Surgery', 'Child Development'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 16.5138,
    longitude: 80.6327,
  ),
  Hospital(
    id: '7',
    name: 'Dr. Pinnamaneni Siddhartha Institute of Medical Sciences',
    address: 'Chinoutpalli, Vijayawada, Andhra Pradesh 521286',
    phone: '+91-866-249 1000',
    rating: 4.1,
    distance: 0.0,
    specializations: ['Medical Education', 'General Medicine', 'Surgery', 'Pediatrics'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 16.4592,
    longitude: 80.6483,
  ),
  Hospital(
    id: '8',
    name: 'NRI Medical College & General Hospital',
    address: 'Chinakakani, Mangalagiri Mandal, Guntur, Andhra Pradesh 522503',
    phone: '+91-8645-255 777',
    rating: 4.1,
    distance: 0.0,
    specializations: ['Medical Education', 'General Medicine', 'Surgery', 'Research', 'Cardiology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 16.4307,
    longitude: 80.5509,
  ),
  Hospital(
    id: '9',
    name: 'Guntur Medical College Hospital',
    address: 'Brundavan Gardens, Guntur, Andhra Pradesh 522001',
    phone: '+91-863-222 1111',
    rating: 4.0,
    distance: 0.0,
    specializations: ['Medical Education', 'General Medicine', 'Surgery', 'Pediatrics', 'Gynecology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY', 'Central Government Health Scheme'],
    latitude: 16.3030,
    longitude: 80.4625,
  ),
  Hospital(
    id: '10',
    name: 'Vijay Marie Hospital, Vijayawada',
    address: 'Eluru Road, Vijayawada, Andhra Pradesh 520002',
    phone: '+91-866-257 7001',
    rating: 4.2,
    distance: 0.0,
    specializations: ['Gynecology', 'Obstetrics', 'Neonatology', 'Fertility Treatment'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri'],
    latitude: 16.5110,
    longitude: 80.6390,
  ),
  Hospital(
    id: '11',
    name: 'Manipal Hospitals, Vijayawada',
    address: 'MG Road, Near Benz Circle, Vijayawada, Andhra Pradesh 520010',
    phone: '+91-866-662 2222',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Cardiology', 'Neurology', 'Orthopedics', 'Oncology', 'Gastroenterology'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 16.5178,
    longitude: 80.6305,
  ),
  Hospital(
    id: '12',
    name: 'Suraksha Hospital, Guntur',
    address: 'A.B. Road, Brindavan Gardens, Guntur, Andhra Pradesh 522006',
    phone: '+91-863-223 4444',
    rating: 4.3,
    distance: 0.0,
    specializations: ['General Surgery', 'Laparoscopy', 'Urology', 'ENT'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri'],
    latitude: 16.3150,
    longitude: 80.4500,
  ),
  Hospital(
    id: '13',
    name: 'Sai Sanjivani Multi-Specialty Hospital, Guntur',
    address: 'Near Old Bus Stand, Guntur, Andhra Pradesh 522001',
    phone: '+91-863-222 8880',
    rating: 4.0,
    distance: 0.0,
    specializations: ['General Medicine', 'Pediatrics', 'Gynecology', 'Dermatology'],
    governmentSchemes: ['Ayushman Bharat'],
    latitude: 16.3080,
    longitude: 80.4400,
  ),
  Hospital(
    id: '14',
    name: 'Ramesh Hospitals, Guntur',
    address: 'Lakshmipuram, Guntur, Andhra Pradesh 522007',
    phone: '+91-863-222 3330',
    rating: 4.4,
    distance: 0.0,
    specializations: ['Gastroenterology', 'Nephrology', 'Diabetology', 'General Medicine'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri'],
    latitude: 16.3200,
    longitude: 80.4350,
  ),
  Hospital(
    id: '15',
    name: 'Aayushi Hospitals, Vijayawada',
    address: 'Rajagopalachari St, Governorpet, Vijayawada, Andhra Pradesh 520002',
    phone: '+91-866-257 3333',
    rating: 4.1,
    distance: 0.0,
    specializations: ['Orthopedics', 'Traumatology', 'Physiotherapy'],
    governmentSchemes: ['Ayushman Bharat'],
    latitude: 16.5150,
    longitude: 80.6350,
  ),
  Hospital(
    id: '16',
    name: 'PVS Super Speciality Hospital, Vijayawada',
    address: 'Jawaharlal Nehru Road, Vijayawada, Andhra Pradesh 520002',
    phone: '+91-866-257 2222',
    rating: 4.2,
    distance: 0.0,
    specializations: ['Cardiology', 'Cardiothoracic Surgery', 'Neurology', 'Neurosurgery'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri'],
    latitude: 16.5145,
    longitude: 80.6335,
  ),
  Hospital(
    id: '17',
    name: 'Srikara Hospitals, Vijayawada',
    address: 'Mogalrajapuram, Vijayawada, Andhra Pradesh 520010',
    phone: '+91-866-662 5555',
    rating: 4.3,
    distance: 0.0,
    specializations: ['General Medicine', 'Surgery', 'Maternity Care', 'Pediatrics'],
    governmentSchemes: ['Ayushman Bharat'],
    latitude: 16.5190,
    longitude: 80.6280,
  ),
  Hospital(
    id: '18',
    name: 'Nova IVF Fertility, Vijayawada',
    address: '40-5-17/1, Jawaharlal Nehru Road, Vijayawada, Andhra Pradesh 520002',
    phone: '+91-866-662 6666',
    rating: 4.6,
    distance: 0.0,
    specializations: ['Infertility Treatment', 'IVF', 'Embryology'],
    governmentSchemes: [],
    latitude: 16.5140,
    longitude: 80.6320,
  ),
  Hospital(
    id: '19',
    name: 'Sravani Hospitals, Guntur',
    address: 'Kothapet, Guntur, Andhra Pradesh 522001',
    phone: '+91-863-222 1212',
    rating: 4.0,
    distance: 0.0,
    specializations: ['General Medicine', 'Pediatrics', 'Dermatology', 'Dental Care'],
    governmentSchemes: ['Ayushman Bharat'],
    latitude: 16.3050,
    longitude: 80.4450,
  ),
  Hospital(
    id: '20',
    name: 'City Hospital and Diagnostic Centre, Guntur',
    address: 'Brodipet, Guntur, Andhra Pradesh 522002',
    phone: '+91-863-222 4545',
    rating: 4.1,
    distance: 0.0,
    specializations: ['Diagnostics', 'General Medicine', 'Health Check-ups'],
    governmentSchemes: [],
    latitude: 16.3100,
    longitude: 80.4380,
  ),
  Hospital(
    id: '21',
    name: 'Krishna Institute of Medical Sciences (KIMS), Secunderabad',
    address: '1-8-31/1, Minister Road, Secunderabad, Telangana 500003',
    phone: '+91-40-4488 5000',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Multi-Organ Transplant', 'Oncology', 'Cardiac Sciences', 'Neurosciences'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4399,
    longitude: 78.4983,
  ),
  Hospital(
    id: '22',
    name: 'Yashoda Hospitals, Secunderabad',
    address: 'SP Road, Secunderabad, Telangana 500003',
    phone: '+91-40-4567 4567',
    rating: 4.7,
    distance: 0.0,
    specializations: ['Oncology', 'Cardiology', 'Neurology', 'Gastroenterology', 'Transplants'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4392,
    longitude: 78.4988,
  ),
  Hospital(
    id: '23',
    name: 'Global Hospitals, Lakdi-ka-pul, Hyderabad',
    address: 'Lakdi-ka-pul, Hyderabad, Telangana 500004',
    phone: '+91-40-3023 3333',
    rating: 4.6,
    distance: 0.0,
    specializations: ['Hepatology', 'Transplant Surgery', 'Oncology', 'Cardiac Sciences'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4135,
    longitude: 78.4730,
  ),
  Hospital(
    id: '24',
    name: 'Continental Hospitals, Gachibowli, Hyderabad',
    address: 'Plot No. 3, Road No. 5, IT & Financial District, Nanakramguda, Hyderabad, Telangana 500032',
    phone: '+91-40-6713 1313',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Multi-Organ Transplant', 'Oncology', 'Cardiology', 'Orthopedics'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4123,
    longitude: 78.3419,
  ),
  Hospital(
    id: '25',
    name: 'KIMS Sunshine Hospitals, Secunderabad',
    address: 'Paradise Circle, Secunderabad, Telangana 500003',
    phone: '+91-40-4960 4960',
    rating: 4.4,
    distance: 0.0,
    specializations: ['Orthopedics', 'Spine Surgery', 'Arthroscopy', 'Rheumatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4440,
    longitude: 78.5005,
  ),
  Hospital(
    id: '26',
    name: 'Care Hospital, Banjara Hills, Hyderabad',
    address: 'Road No. 1, Banjara Hills, Hyderabad, Telangana 500034',
    phone: '+91-40-3041 7777',
    rating: 4.6,
    distance: 0.0,
    specializations: ['Cardiology', 'Cardiothoracic Surgery', 'Neurology', 'Nephrology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4250,
    longitude: 78.4470,
  ),
  Hospital(
    id: '27',
    name: 'Apollo Health City, Jubilee Hills, Hyderabad',
    address: 'Jubilee Hills, Hyderabad, Telangana 500033',
    phone: '+91-40-2360 7777',
    rating: 4.7,
    distance: 0.0,
    specializations: ['Comprehensive Multi-Specialty Care', 'Transplants', 'Oncology', 'Cardiac Sciences'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 17.4341,
    longitude: 78.3999,
  ),
  Hospital(
    id: '28',
    name: 'Omega Hospitals, Hyderabad',
    address: 'Lane Next to MLA Colony, Road No. 12, Banjara Hills, Hyderabad, Telangana 500034',
    phone: '+91-40-4855 5555',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Oncology', 'Radiation Oncology', 'Surgical Oncology', 'Bone Marrow Transplant'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4230,
    longitude: 78.4420,
  ),
  Hospital(
    id: '29',
    name: 'Aware Global Hospitals, L.B. Nagar, Hyderabad',
    address: 'L.B. Nagar, Hyderabad, Telangana 500068',
    phone: '+91-40-2402 2222',
    rating: 4.3,
    distance: 0.0,
    specializations: ['Multi-Specialty', 'Trauma Care', 'Emergency Medicine', 'Critical Care'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.3450,
    longitude: 78.5510,
  ),
  Hospital(
    id: '30',
    name: 'Kamineni Hospitals, King Koti, Hyderabad',
    address: 'King Koti, Hyderabad, Telangana 500001',
    phone: '+91-40-6692 4444',
    rating: 4.2,
    distance: 0.0,
    specializations: ['General Medicine', 'Surgery', 'Pediatrics', 'Gynecology', 'Orthopedics'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.3840,
    longitude: 78.4780,
  ),
  Hospital(
    id: '31',
    name: 'Medicover Hospitals, Hitech City, Hyderabad',
    address: 'Near Cyber Towers, Hitech City, Hyderabad, Telangana 500081',
    phone: '+91-40-6719 9999',
    rating: 4.4,
    distance: 0.0,
    specializations: ['Cardiology', 'Neurology', 'Gastroenterology', 'Orthopedics', 'Emergency Care'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 17.4450,
    longitude: 78.3800,
  ),
  Hospital(
    id: '32',
    name: 'Rainbow Children\'s Hospital, Banjara Hills, Hyderabad',
    address: 'Road No. 2, Banjara Hills, Hyderabad, Telangana 500034',
    phone: '+91-40-4567 4567',
    rating: 4.8,
    distance: 0.0,
    specializations: ['Pediatrics', 'Neonatology', 'Pediatric Surgery', 'Pediatric Cardiology'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 17.4255,
    longitude: 78.4485,
  ),
  Hospital(
    id: '33',
    name: 'Fernandez Hospital, Hyderabad',
    address: 'Hyderguda, Hyderabad, Telangana 500029',
    phone: '+91-40-2323 3333',
    rating: 4.7,
    distance: 0.0,
    specializations: ['Gynecology', 'Obstetrics', 'Neonatology', 'Fetal Medicine'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri'],
    latitude: 17.4000,
    longitude: 78.4800,
  ),
  Hospital(
    id: '34',
    name: 'MaxCure Hospitals, Madhapur, Hyderabad',
    address: 'Hi-Tech City Main Road, Madhapur, Hyderabad, Telangana 500081',
    phone: '+91-40-4848 8888',
    rating: 4.3,
    distance: 0.0,
    specializations: ['General Surgery', 'Laparoscopy', 'Urology', 'Bariatric Surgery'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 17.4480,
    longitude: 78.3900,
  ),
  Hospital(
    id: '35',
    name: 'SLG Hospitals, Hyderabad',
    address: 'Kundan Bagh, Begumpet, Hyderabad, Telangana 500016',
    phone: '+91-40-3311 1111',
    rating: 4.2,
    distance: 0.0,
    specializations: ['Multi-Specialty', 'Critical Care', 'Emergency Medicine', 'Traumatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4410,
    longitude: 78.4600,
  ),
  Hospital(
    id: '36',
    name: 'Virinchi Hospitals, Banjara Hills, Hyderabad',
    address: 'Road No. 1, Banjara Hills, Hyderabad, Telangana 500034',
    phone: '+91-40-4488 8888',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Bariatric Surgery', 'Gastroenterology', 'Surgical Gastroenterology', 'Hepatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4240,
    longitude: 78.4460,
  ),
  Hospital(
    id: '37',
    name: 'Gandhi Hospital, Secunderabad',
    address: 'Musheerabad, Secunderabad, Telangana 500003',
    phone: '+91-40-2770 2222',
    rating: 3.9,
    distance: 0.0,
    specializations: ['General Medicine', 'Surgery', 'Traumatology', 'Emergency Care', 'Public Health'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY', 'Central Government Health Scheme'],
    latitude: 17.4500,
    longitude: 78.5100,
  ),
  Hospital(
    id: '38',
    name: 'Osmania General Hospital, Hyderabad',
    address: 'Afzal Gunj, Hyderabad, Telangana 500012',
    phone: '+91-40-2460 0123',
    rating: 3.8,
    distance: 0.0,
    specializations: ['General Medicine', 'Surgery', 'Medical Education', 'Traumatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY', 'Central Government Health Scheme'],
    latitude: 17.3750,
    longitude: 78.4780,
  ),
  Hospital(
    id: '39',
    name: 'Nizam\'s Institute of Medical Sciences (NIMS), Hyderabad',
    address: 'Punjagutta, Hyderabad, Telangana 500082',
    phone: '+91-40-2339 6666',
    rating: 4.4,
    distance: 0.0,
    specializations: ['Neurology', 'Nephrology', 'Oncology', 'Research'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY', 'Central Government Health Scheme'],
    latitude: 17.4330,
    longitude: 78.4490,
  ),
  Hospital(
    id: '40',
    name: 'Asian Institute of Gastroenterology (AIG), Hyderabad',
    address: 'Sompally, Gachibowli, Hyderabad, Telangana 500032',
    phone: '+91-40-4240 4240',
    rating: 4.8,
    distance: 0.0,
    specializations: ['Gastroenterology', 'GI Surgery', 'Hepatology', 'Liver Transplant', 'Endoscopy'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4167,
    longitude: 78.3414,
  ),
  Hospital(
    id: '41',
    name: 'Krishna Institute of Medical Sciences (KIMS), Kondapur',
    address: 'Kondapur, Hyderabad, Telangana 500084',
    phone: '+91-40-7963 7963',
    rating: 4.5,
    distance: 0.0,
    specializations: ['Multi-Specialty', 'Emergency Care', 'Critical Care', 'Traumatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4690,
    longitude: 78.3650,
  ),
  Hospital(
    id: '42',
    name: 'Yashoda Hospitals, Malakpet',
    address: 'Malakpet, Hyderabad, Telangana 500036',
    phone: '+91-40-2455 5555',
    rating: 4.6,
    distance: 0.0,
    specializations: ['Oncology', 'Cardiology', 'Neurology', 'Nephrology', 'Transplants'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.3710,
    longitude: 78.5200,
  ),
  Hospital(
    id: '43',
    name: 'Basavatarakam Indo American Cancer Hospital & Research Institute',
    address: 'Road No. 10, Banjara Hills, Hyderabad, Telangana 500034',
    phone: '+91-40-2355 1234',
    rating: 4.7,
    distance: 0.0,
    specializations: ['Oncology', 'Radiation Oncology', 'Surgical Oncology', 'Medical Oncology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4260,
    longitude: 78.4440,
  ),
  Hospital(
    id: '44',
    name: 'KIMS CURE Hospitals, Nampally',
    address: 'Nampally, Hyderabad, Telangana 500001',
    phone: '+91-40-6677 7777',
    rating: 4.2,
    distance: 0.0,
    specializations: ['General Medicine', 'Surgery', 'Orthopedics', 'ENT', 'Ophthalmology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.3845,
    longitude: 78.4720,
  ),
  Hospital(
    id: '45',
    name: 'Aditya Hospitals, Ameerpet',
    address: 'Ameerpet, Hyderabad, Telangana 500016',
    phone: '+91-40-2374 2222',
    rating: 4.1,
    distance: 0.0,
    specializations: ['Infertility', 'IVF', 'Gynecology', 'Obstetrics'],
    governmentSchemes: [],
    latitude: 17.4370,
    longitude: 78.4480,
  ),
  Hospital(
    id: '46',
    name: 'L V Prasad Eye Institute, Banjara Hills',
    address: 'Road No. 2, Banjara Hills, Hyderabad, Telangana 500034',
    phone: '+91-40-2354 8267',
    rating: 4.8,
    distance: 0.0,
    specializations: ['Ophthalmology', 'Eye Care', 'Corneal Transplant', 'Retina Care'],
    governmentSchemes: ['Arogyasri'],
    latitude: 17.4258,
    longitude: 78.4483,
  ),
  Hospital(
    id: '47',
    name: 'KIMS ALSHIFA Hospital, S.D. Road, Secunderabad',
    address: 'S.D. Road, Secunderabad, Telangana 500003',
    phone: '+91-40-2781 1111',
    rating: 4.3,
    distance: 0.0,
    specializations: ['General Medicine', 'Surgery', 'Emergency Care', 'Trauma Care'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4395,
    longitude: 78.4970,
  ),
  Hospital(
    id: '48',
    name: 'INDO US Advanced Robotic Institute, Gachibowli',
    address: 'Gachibowli, Hyderabad, Telangana 500032',
    phone: '+91-40-6719 9199',
    rating: 4.6,
    distance: 0.0,
    specializations: ['Robotic Surgery', 'Urology', 'Surgical Oncology', 'Bariatric Surgery'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 17.4400,
    longitude: 78.3500,
  ),
  Hospital(
    id: '49',
    name: 'Little Stars Children\'s Hospital, Hyderabad',
    address: 'Chirag Ali Lane, Abids, Hyderabad, Telangana 500001',
    phone: '+91-40-2323 2323',
    rating: 4.7,
    distance: 0.0,
    specializations: ['Pediatrics', 'Neonatology', 'Pediatric Intensive Care', 'Pediatric Surgery'],
    governmentSchemes: ['Ayushman Bharat', 'PM-JAY'],
    latitude: 17.3920,
    longitude: 78.4780,
  ),
  Hospital(
    id: '50',
    name: 'Sunshine Hospitals, Paradise Circle, Secunderabad',
    address: 'Paradise Circle, Secunderabad, Telangana 500003',
    phone: '+91-40-4960 4960',
    rating: 4.4,
    distance: 0.0,
    specializations: ['Orthopedics', 'Spine Surgery', 'Arthroscopy', 'Rheumatology'],
    governmentSchemes: ['Ayushman Bharat', 'Arogyasri', 'PM-JAY'],
    latitude: 17.4440,
    longitude: 78.5005,
  ),
];

  // Get nearby hospitals based on user's current location
  static Future<List<Hospital>> getNearbyHospitals(double userLat, double userLng) async {
    try {
      // First, try to get from Firebase
      final QuerySnapshot snapshot = await _firestore
          .collection(_hospitalsCollection)
          .get()
          .timeout(const Duration(seconds: 5)); // 5 second timeout
      
      if (snapshot.docs.isNotEmpty) {
        // Convert Firebase documents to Hospital objects
        List<Hospital> firebaseHospitals = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return Hospital.fromJson(data);
        }).toList();
        
        // Calculate distances and sort
        List<Hospital> hospitalsWithDistance = _calculateDistances(
          firebaseHospitals, userLat, userLng
        );
        hospitalsWithDistance.sort((a, b) => a.distance.compareTo(b.distance));
        
        return hospitalsWithDistance;
      }
      
      // If Firebase has no data, fallback to local
      return _getLocalNearbyHospitals(userLat, userLng);
      
    } catch (e) {
      print('Firebase fetch failed, using local data: $e');
      // Fallback to local data if Firebase fails
      return _getLocalNearbyHospitals(userLat, userLng);
    }
  }

  // Get hospitals by specialization - tries Firebase first, falls back to local
  static Future<List<Hospital>> getHospitalsBySpecialization(
    String specialization, 
    double userLat, 
    double userLng
  ) async {
    try {
      // First, try to get from Firebase
      final QuerySnapshot snapshot = await _firestore
          .collection(_hospitalsCollection)
          .where('specializations', arrayContains: specialization)
          .get()
          .timeout(const Duration(seconds: 5));
      
      if (snapshot.docs.isNotEmpty) {
        // Convert Firebase documents to Hospital objects
        List<Hospital> firebaseHospitals = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['id'] = doc.id;
          return Hospital.fromJson(data);
        }).toList();
        
        // Calculate distances and sort
        List<Hospital> hospitalsWithDistance = _calculateDistances(
          firebaseHospitals, userLat, userLng
        );
        hospitalsWithDistance.sort((a, b) => a.distance.compareTo(b.distance));
        
        return hospitalsWithDistance;
      }
      
      // If Firebase has no data or no matches, fallback to local
      return _getLocalHospitalsBySpecialization(specialization, userLat, userLng);
      
    } catch (e) {
      print('Firebase specialization fetch failed, using local data: $e');
      // Fallback to local data if Firebase fails
      return _getLocalHospitalsBySpecialization(specialization, userLat, userLng);
    }
  }

  // Local fallback: Get nearby hospitals
  static List<Hospital> _getLocalNearbyHospitals(double userLat, double userLng) {
    List<Hospital> hospitalsWithDistance = _localHospitals.map((hospital) {
      double distance = _calculateDistance(
        userLat, userLng, 
        hospital.latitude, hospital.longitude
      );
      return Hospital(
        id: hospital.id,
        name: hospital.name,
        address: hospital.address,
        phone: hospital.phone,
        rating: hospital.rating,
        distance: distance,
        specializations: hospital.specializations,
        governmentSchemes: hospital.governmentSchemes,
        latitude: hospital.latitude,
        longitude: hospital.longitude,
      );
    }).toList();
    
    hospitalsWithDistance.sort((a, b) => a.distance.compareTo(b.distance));
    return hospitalsWithDistance;
  }

  // Local fallback: Get hospitals by specialization
  static List<Hospital> _getLocalHospitalsBySpecialization(
    String specialization, 
    double userLat, 
    double userLng
  ) {
    List<Hospital> filteredHospitals = _localHospitals
        .where((hospital) => hospital.specializations
            .any((spec) => spec.toLowerCase().contains(specialization.toLowerCase())))
        .map((hospital) {
      double distance = _calculateDistance(
        userLat, userLng, 
        hospital.latitude, hospital.longitude
      );
      return Hospital(
        id: hospital.id,
        name: hospital.name,
        address: hospital.address,
        phone: hospital.phone,
        rating: hospital.rating,
        distance: distance,
        specializations: hospital.specializations,
        governmentSchemes: hospital.governmentSchemes,
        latitude: hospital.latitude,
        longitude: hospital.longitude,
      );
    }).toList();
    
    filteredHospitals.sort((a, b) => a.distance.compareTo(b.distance));
    return filteredHospitals;
  }

  // Helper: Calculate distances for a list of hospitals
  static List<Hospital> _calculateDistances(
    List<Hospital> hospitals, 
    double userLat, 
    double userLng
  ) {
    return hospitals.map((hospital) {
      double distance = _calculateDistance(
        userLat, userLng, 
        hospital.latitude, hospital.longitude
      );
      return Hospital(
        id: hospital.id,
        name: hospital.name,
        address: hospital.address,
        phone: hospital.phone,
        rating: hospital.rating,
        distance: distance,
        specializations: hospital.specializations,
        governmentSchemes: hospital.governmentSchemes,
        latitude: hospital.latitude,
        longitude: hospital.longitude,
      );
    }).toList();
  }

  // Calculate distance between two points using Haversine formula
  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  // Get all available specializations (from local data)
  static List<String> getAvailableSpecializations() {
    Set<String> allSpecializations = {};
    for (var hospital in _localHospitals) {
      allSpecializations.addAll(hospital.specializations);
    }
    return allSpecializations.toList()..sort();
  }

  // Get all available government schemes (from local data)
  static List<String> getAvailableGovernmentSchemes() {
    Set<String> allSchemes = {};
    for (var hospital in _localHospitals) {
      allSchemes.addAll(hospital.governmentSchemes);
    }
    return allSchemes.toList()..sort();
  }

  // Add a new hospital to Firebase
  static Future<void> addHospitalToFirebase(Hospital hospital) async {
    try {
      await _firestore.collection(_hospitalsCollection).doc(hospital.id).set(hospital.toJson());
      print('Hospital added to Firebase successfully');
    } catch (e) {
      print('Error adding hospital to Firebase: $e');
    }
  }

  // Add multiple hospitals to Firebase (for initial seeding)
  static Future<void> seedFirebaseWithLocalHospitals() async {
    for (var hospital in _localHospitals) {
      await addHospitalToFirebase(hospital);
    }
    print('All hospitals seeded to Firebase');
  }

  // Get a single hospital by ID
  static Future<Hospital?> getHospitalById(String id) async {
    try {
      final doc = await _firestore.collection(_hospitalsCollection).doc(id).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Hospital.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error fetching hospital: $e');
      // Fallback to local search
      return _localHospitals.firstWhere((h) => h.id == id, orElse: () => throw Exception('Hospital not found'));
    }
  }
}
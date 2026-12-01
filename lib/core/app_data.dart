import '../models/mri_test_model.dart';

/// Hardcoded reference data, service configuration, facilities, and static datasets
/// extracted verbatim from the Faith Hospital APK.
class AppData {
  AppData._();

  static const int currentVersionCode = 999;
  static const String guestEmail = 'guest@faithhospital.co.in';
  static const String guestUserId = 'FqG1W5aZq3UqZ5XokBw1xhJYrr53';

  static const String defaultAvatarUrl =
      'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/boy.png?alt=media&token=069bac79-99c1-4d6f-a003-1517c1ca79ff';

  static const String fallbackBannerUrl =
      'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/banners%2Fcontact_number.png?alt=media&token=86ee12e2-72be-4700-a9bd-1bccbd5f7527';

  static const String helplineNumber = '8731819727';
  static const String helpdeskAddress = 'Old Sewak Road, Dhobinullah, Dimapur';
  static const String hospitalWebsite = 'https://www.faithhospital.co.in/';
  static const String shareMessage =
      'Download Faith Hospital: Book Doctor Appointments, Order Medicines, Call Ambulance & Find Important Updates & Events \nhttps://play.google.com/store/apps/details?id=faith.hospital.nagaland';

  // Razorpay public checkout config (secret is kept server-side in Cloud Functions)
  static const String razorpayKey = 'rzp_live_RN5dMogKoHQRX0';
  static const String razorpayCaptureFunctionUrl =
      'https://capturerazorpaypayment-uu6zlofkaa-uc.a.run.app';
  static const String razorpayLogoUrl = 'https://i.ibb.co/9HdLBwLB/faith-icon.png';
  static const String razorpayMerchantName = 'Faith Hospital';
  static const String razorpayCurrency = 'INR';
  static const String razorpayThemeColor = '#002266';

  static const int shippingFee = 70;

  static const Map<String, dynamic> guestUserMap = {
    'docID': guestUserId,
    'dataset': defaultAvatarUrl,
    'date_created': '8th October, 2025',
    'email': guestEmail,
    'fullName': 'Guest User',
    'gender': 'Male',
    'isActive': true,
    'password': '12344321',
    'phone': '9876543210',
    'type': 'Patient',
    'userID': guestUserId,
  };

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const List<String> districts = [
    'Dimapur',
    'Chümoukedima',
  ];

  static const List<String> mriCategories = [
    'All',
    'Head & Neck',
    'Spine',
    'Body',
    'Vascular',
    'Joints & Extremities',
  ];

  static const List<MriTestModel> mriTests = [
    // Head & Neck
    MriTestModel(id: 'mri_tmj', name: 'MRI TMJ', category: 'Head & Neck', price: 9000, description: 'Temporomandibular Joint'),
    MriTestModel(id: 'mri_brain', name: 'MRI Brain', category: 'Head & Neck', price: 7400, description: 'Complete Brain Scan'),
    MriTestModel(id: 'mri_tongue', name: 'MRI Tongue', category: 'Head & Neck', price: 9000, description: 'Tongue & Oral Cavity'),
    MriTestModel(id: 'mri_nasopharynx', name: 'MRI Nasopharynx', category: 'Head & Neck', price: 9900, description: 'Nasopharyngeal Region'),
    MriTestModel(id: 'mri_neck', name: 'MRI Neck', category: 'Head & Neck', price: 9900, description: 'Cervical Neck Region'),
    MriTestModel(id: 'mri_orbit', name: 'MRI Orbit', category: 'Head & Neck', price: 9900, description: 'Eye Orbit Imaging'),
    MriTestModel(id: 'mri_face', name: 'MRI Face', category: 'Head & Neck', price: 9000, description: 'Facial Structure Scan'),
    // Spine
    MriTestModel(id: 'mri_c_spine', name: 'MRI Cervical Spine', category: 'Spine', price: 7400, description: 'C-Spine (Cervical)'),
    MriTestModel(id: 'mri_d_spine', name: 'MRI Dorsal Spine', category: 'Spine', price: 7400, description: 'D-Spine (Thoracic)'),
    MriTestModel(id: 'mri_ls_spine', name: 'MRI LS Spine', category: 'Spine', price: 7400, description: 'Lumbar-Sacral Spine'),
    // Body
    MriTestModel(id: 'mri_breast', name: 'MRI Breast', category: 'Body', price: 9000, description: 'Bilateral Breast Scan'),
    MriTestModel(id: 'mri_pelvis', name: 'MRI Pelvis', category: 'Body', price: 9000, description: 'Pelvic Region Imaging'),
    MriTestModel(id: 'mri_prostate', name: 'MRI Prostate', category: 'Body', price: 8900, description: 'Prostate Gland Scan'),
    MriTestModel(id: 'mri_abdomen', name: 'MRI Whole Abdomen', category: 'Body', price: 9900, description: 'Complete Abdominal Scan'),
    // Vascular
    MriTestModel(id: 'mri_angiogram', name: 'MRI Angiogram', category: 'Vascular', price: 9900, description: 'Blood Vessel Imaging'),
    MriTestModel(id: 'mri_venography', name: 'MRI Venography', category: 'Vascular', price: 9900, description: 'Venous System Imaging'),
    // Joints & Extremities
    MriTestModel(id: 'mri_ankle', name: 'MRI Ankle Joint', category: 'Joints & Extremities', price: 9900, description: 'Ankle Joint'),
    MriTestModel(id: 'mri_elbow', name: 'MRI Elbow Joint', category: 'Joints & Extremities', price: 9900, description: 'Elbow Joint'),
    MriTestModel(id: 'mri_hip', name: 'MRI Hip Joint', category: 'Joints & Extremities', price: 9900, description: 'Hip Joint'),
    MriTestModel(id: 'mri_knee', name: 'MRI Knee Joint', category: 'Joints & Extremities', price: 9900, description: 'Knee Joint'),
    MriTestModel(id: 'mri_shoulder', name: 'MRI Shoulder (R/L)', category: 'Joints & Extremities', price: 9900, description: 'Right / Left Shoulder'),
    MriTestModel(id: 'mri_hand_thigh_leg_foot', name: 'MRI Hand/Thigh/Leg/Foot', category: 'Joints & Extremities', price: 9900, description: 'Extremity Imaging'),
  ];

  static const List<Map<String, String>> diagnosticFacilities = [
    {
      'name': '1.5 Tesla MRI',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FMRI.jpeg?alt=media&token=ddaf3d3e-efe6-4b63-94e6-c340bcd74b03',
      'placeholderAsset': 'assets/images/facilities/1_5_tesla_mri.jpg',
      'description': 'Advanced magnetic resonance imaging for detailed internal body scans',
      'imageClass': 'normal',
      'cardClass': 'normal',
    },
    {
      'name': '192 Slice CT Scan',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FCT.jpeg?alt=media&token=e9fbe839-0b71-4558-9238-673d8d5ef984',
      'placeholderAsset': 'assets/images/facilities/192_slice_ct_scan.jpg',
      'description': 'High-resolution computed tomography for precise imaging',
      'imageClass': 'normal',
      'cardClass': 'normal',
    },
    {
      'name': '4D Ultrasound',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FUltrasound.jpeg?alt=media&token=a119382a-791d-4a18-870d-6057adb34295',
      'placeholderAsset': 'assets/images/facilities/4d_ultrasound.jpg',
      'description': 'Real-time 4D imaging for comprehensive ultrasound diagnostics',
      'imageClass': 'normal',
      'cardClass': 'normal',
    },
    {
      'name': 'MISPA Nano Plus',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FMISPA%20Nano.jpg?alt=media&token=6be5967e-58b2-458e-91b4-9b4dc8abc72e',
      'placeholderAsset': 'assets/images/facilities/mispa_nano_plus.jpg',
      'description': 'Fully automated biochemistry analyzer for precise blood chemistry profiles',
      'imageClass': 'small',
      'cardClass': 'normal',
    },
    {
      'name': 'SNIBE Maglumi X3, CLIA',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FSNIBE%20Maglumi.jpg?alt=media&token=1e7b8faa-e2a3-43f7-bf7a-70e55337b098',
      'placeholderAsset': 'assets/images/facilities/snibe_maglumi_x3_clia.jpg',
      'description': 'High-sensitivity chemiluminescence immunoassay for hormone and tumor markers',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'MISPA i180, CLIA (Immunoassay)',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FMISPA%20i180.jpg?alt=media&token=7d6b541c-1372-48d2-857d-02e01f26b752',
      'placeholderAsset': 'assets/images/facilities/mispa_i180_clia_immunoassay.jpg',
      'description': 'Automated immunoassay system for rapid and accurate clinical diagnostics',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'AVANTOR BC6200, 5 Part Haematology',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FAVANTOR%20BC6200.jpg?alt=media&token=c26044f7-5be2-4337-b424-8c531eb6884f',
      'placeholderAsset': 'assets/images/facilities/avantor_bc6200_5_part_haematology.jpg',
      'description': 'Advanced 5-part differential blood count analyzer for hematology profiles',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'AVANTOR GH900+, HBA1C / HPLC Analyzer',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FAVANTOR%20GH900.jpg?alt=media&token=28894e93-c72e-49ab-b58a-e45e83fbdd85',
      'placeholderAsset': 'assets/images/facilities/avantor_gh900_hba1c_hplc_analyzer.jpg',
      'description': 'Gold-standard HPLC technology for accurate HbA1c diabetic monitoring',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'MISPA i3, Protein Analyzer',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FMISPA%20i3.jpg?alt=media&token=96c5b464-0389-4ecc-89fe-8bf9b1ea970b',
      'placeholderAsset': 'assets/images/facilities/mispa_i3_protein_analyzer.jpg',
      'description': 'Automated cartridge-based system for specific protein quantification',
      'imageClass': 'normal',
      'cardClass': 'small',
    },
    {
      'name': 'ERBA Electrolyte Analyzer',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FERBA.jpg?alt=media&token=329fac69-96d3-4812-9437-20c839256d6e',
      'placeholderAsset': 'assets/images/facilities/erba_electrolyte_analyzer.jpg',
      'description': 'Precision measurement of Sodium, Potassium, and Chloride levels in blood',
      'imageClass': 'normal',
      'cardClass': 'small',
    },
    {
      'name': 'ERBA ELISA',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FERBA%20ELISA.jpg?alt=media&token=26eb2ae2-f400-4863-82d3-77e20bb5fc9d',
      'placeholderAsset': 'assets/images/facilities/erba_elisa.jpg',
      'description': 'Enzyme-linked immunosorbent assay for detecting antibodies and antigens',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'ABL Radiometer',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FABL%20Radiometer.jpg?alt=media&token=9b4a48e8-50a1-407d-90b4-e12c0b6329a2',
      'placeholderAsset': 'assets/images/facilities/abl_radiometer.jpg',
      'description': 'Critical care blood gas analyzer for rapid pH and metabolite testing',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'MISPA VIVA',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FMISPA%20VIVA.jpg?alt=media&token=622e6087-2e8f-4e80-943a-9ee43957e883',
      'placeholderAsset': 'assets/images/facilities/mispa_viva.jpg',
      'description': 'Semi-automated chemistry analyzer for efficient clinical laboratory testing',
      'imageClass': 'normal',
      'cardClass': 'small',
    },
    {
      'name': 'BIOMERIUX',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FBIOMERIUX.jpg?alt=media&token=f975dd05-22e0-4206-bb9e-45244ffcc3aa',
      'placeholderAsset': 'assets/images/facilities/biomeriux.jpg',
      'description': 'Fully automated microbiology system for rapid organism identification',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'BIOMERIUX Mini Vidas',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FBIOMERIUX%20MINI.jpg?alt=media&token=7398504e-6d89-4d5b-ac23-642bb6443565',
      'placeholderAsset': 'assets/images/facilities/biomeriux_mini_vidas.jpg',
      'description': 'Compact automated immunoassay analyzer for specialized diagnostic tests',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'CEPHEID CBNAAT',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FCEPHEID.jpg?alt=media&token=0eafd89c-1696-4079-94c5-ac611dab43a4',
      'placeholderAsset': 'assets/images/facilities/cepheid_cbnaat.jpg',
      'description': 'Rapid molecular testing for TB and other infectious diseases',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'Endoscopy Machine',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FEndoscopy.jpg?alt=media&token=899e8f4c-4981-438b-8880-7e2465878440',
      'placeholderAsset': 'assets/images/facilities/endoscopy_machine.jpg',
      'description': 'Advanced endoscopic system for visual examination of internal organs',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'OPG - Orthopantomogram',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FOPG.jpg?alt=media&token=cdeed530-b9d8-410e-8052-59515f204153',
      'placeholderAsset': 'assets/images/facilities/opg_orthopantomogram.jpg',
      'description': 'Specialized X-ray providing a panoramic view of the teeth and jaw',
      'imageClass': 'small',
      'cardClass': 'small',
    },
    {
      'name': 'Oxygen Plant',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FOxygen%20Plant.jpg?alt=media&token=5c93f866-5324-40d7-9ad8-ec7752f77a37',
      'placeholderAsset': 'assets/images/facilities/oxygen_plant.jpg',
      'description': 'On-site medical oxygen generation plant ensuring 24/7 supply',
      'imageClass': 'small',
      'cardClass': 'normal',
    },
    {
      'name': 'Bone Mineral Densitometry',
      'image': '',
      'description': 'BMD testing for bone health assessment and osteoporosis screening',
      'imageClass': 'normal',
      'cardClass': 'normal',
    },
    {
      'name': 'Digital X-Ray',
      'image': '',
      'description': 'High-speed digital radiography for quick and accurate bone imaging',
      'imageClass': 'normal',
      'cardClass': 'normal',
    },
  ];

  static const List<Map<String, dynamic>> hospitalDepartments = [
    {'id': 1, 'name': 'Cardiology', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fheart.png?alt=media&token=df1c8bbc-3016-4a21-90b7-e3971471b806'},
    {'id': 2, 'name': 'Orthopedics', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbroken-bone.png?alt=media&token=490b1011-4e20-437a-a214-fd3d8a913f7d'},
    {'id': 3, 'name': 'Neurology', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbrain.png?alt=media&token=c1776064-34e5-427c-a179-2d7e3181daf1'},
    {'id': 13, 'name': 'Ear, Nose & Throat', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fear.png?alt=media&token=68e84715-2433-4e40-854a-aabbe0562ec6'},
    {'id': 9, 'name': 'General\nSurgery', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fsurgery.png?alt=media&token=e700fa31-a4a3-4f0f-9c40-49c350bea016'},
    {'id': 4, 'name': 'Gastroenterology', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Flungs.png?alt=media&token=65586eb9-7b6d-42fa-9eea-213cdfbd3217'},
    {'id': 5, 'name': 'Oncology', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Foncology.png?alt=media&token=1900fb36-27d7-43d3-a9af-9d704e206473'},
    {'id: 6': '', 'id': 6, 'name': 'Pediatrics', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbaby.png?alt=media&token=785e4b18-4034-453f-95e0-e7f1c7867235'},
    {'id': 7, 'name': 'Gynecology', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fmother.png?alt=media&token=7a73cde0-b82c-4e61-b3df-7196159d1512'},
    {'id': 8, 'name': 'Emergency', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fmedical.png?alt=media&token=35f718e6-95de-4153-9354-bcd5cf9ad048'},
    {'id': 10, 'name': 'Nephrology', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fkidneys.png?alt=media&token=3410f847-b364-4fa8-ac84-d39a26f2618d'},
    {'id': 11, 'name': 'Psychiatry', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fyoga.png?alt=media&token=c4f6b466-7bbd-4283-9294-3b26d8714c54'},
    {'id': 12, 'name': 'Dental', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Ftooth-cleaning.png?alt=media&token=eb017bb9-7fca-4dc8-9ac3-6ad7a29b504a'},
    {'id': 14, 'name': 'Skin', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fclean.png?alt=media&token=dd514d12-52d9-43e6-bf87-5dff9fdd126d'},
    {'id': 15, 'name': 'Plastic Surgery', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fcosmetic-surgery.png?alt=media&token=7f6c272b-5dd9-4269-ab4b-f8a26f9de2be'},
    {'id': 16, 'name': 'Infertility', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fpregnant.png?alt=media&token=432d6bfc-4d64-460a-b94c-6f9f777955cc'},
    {'id': 17, 'name': 'IVF', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fwomb.png?alt=media&token=1f6b17ef-a3dd-4302-a7e1-512f9d2b312e'},
    {'id': 18, 'name': 'Physiotherapy', 'icon': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Ffoot-massage.png?alt=media&token=0fa54950-ca63-4547-adea-53df191d51ce'},
  ];

  static const List<Map<String, dynamic>> generalAmenities = [
    {'id': 1, 'name': '24/7 Emergency Services', 'icon': '🚨'},
    {'id': 2, 'name': 'ICU & CCU', 'icon': '🏥'},
    {'id': 3, 'name': 'Modern Operation Theaters', 'icon': '⚕️'},
    {'id': 4, 'name': 'Pharmacy', 'icon': '💊'},
    {'id': 5, 'name': 'Blood Bank', 'icon': '🩸'},
    {'id': 6, 'name': 'Cafeteria', 'icon': '🍽️'},
    {'id': 7, 'name': 'Parking Facility', 'icon': '🚗'},
    {'id': 8, 'name': 'Patient Counseling', 'icon': '🤝'},
  ];

  static const List<Map<String, String>> amenityCards = [
    {
      'name': 'Multi Cuisin Restaurant',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FRestuarant.jpg?alt=media&token=aba45177-cae4-4430-8385-3370e868f9ea',
    },
    {
      'name': 'Convenience Store',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FConvinience%20Store.jpg?alt=media&token=37e390c3-1185-4e21-844a-60545638c43a',
    },
    {
      'name': 'Power Backup 24x7',
      'image': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/facilities%2FPower%20Backup.jpg?alt=media&token=c4cc8d6d-b605-4eb7-af05-e8e95881e591',
    },
  ];

  static const Map<String, String> mriIcons = {
    'neurology': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbrain.png?alt=media&token=c1776064-34e5-427c-a179-2d7e3181daf1',
    'orthopedics': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fbroken-bone.png?alt=media&token=490b1011-4e20-437a-a214-fd3d8a913f7d',
    'nephrology': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fkidneys.png?alt=media&token=3410f847-b364-4fa8-ac84-d39a26f2618d',
    'cardiology': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fheart.png?alt=media&token=df1c8bbc-3016-4a21-90b7-e3971471b806',
    'dental': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Ftooth-cleaning.png?alt=media&token=eb017bb9-7fca-4dc8-9ac3-6ad7a29b504a',
    'gastro': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Flungs.png?alt=media&token=65586eb9-7b6d-42fa-9eea-213cdfbd3217',
    'oncology': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Foncology.png?alt=media&token=1900fb36-27d7-43d3-a9af-9d704e206473',
    'mother': 'https://firebasestorage.googleapis.com/v0/b/faith-hospital-nagaland.firebasestorage.app/o/icons%2Fmother.png?alt=media&token=7a73cde0-b82c-4e61-b3df-7196159d1512',
  };

  static const String foundersTitle =
      'The Founders of Faith Hospital & Institute of Medical Sciences';
  static const String foundersSubtitle =
      'A Legacy Rooted in Vision, Service and Faith';
  static const String foundersIntro =
      'Founded in 2003, Faith Hospital & Institute of Medical Sciences, Dimapur, has become a trusted name in healthcare and community service. At the heart of this institution are its founders, Dr. Sukhato A. Sema and Mrs. Hokhuli Sema, a husband-and-wife team whose shared vision and dedication turned a dream into reality. Their journey reflects not only hard work and perseverance but also a quiet yet steady trust in God’s guidance.';

  static const List<Map<String, List<String>>> foundersSections = [
    {
      'title': ['A Dream with Purpose'],
      'paragraphs': [
        'With a deep desire to serve the people of Nagaland, Dr. Sukhato and Mrs Hokhuli envisioned more than just a hospital—they dreamed of creating a place where medical care would be delivered with compassion, dignity, and accessibility. Their motivation stemmed from both personal conviction and a strong sense of calling to make a meaningful difference in society.',
        'Faith played an important role in shaping their journey. While they relied on their professional experience and determination, they also believed that God was opening doors and making a way, especially during uncertain and challenging times.',
      ],
    },
    {
      'title': ['Overcoming Challenges'],
      'paragraphs': [
        'Starting a hospital from scratch came with its share of struggles—limited resources, administrative hurdles, and the enormous task of building trust within the community. But the founders remained focused and resilient. Their ability to navigate these obstacles was grounded in both practical wisdom and a quiet belief that they were not walking the path alone.',
        'Many moments along the way affirmed their belief that their efforts were guided and strengthened by something greater than themselves.',
      ],
    },
    {
      'title': ['A Place of Healing and Growth'],
      'paragraphs': [
        'Today, Faith Hospital & Institute of Medical Sciences stands as a symbol of healing, hope, and learning. From its modest beginnings, it has grown into an institution that not only delivers healthcare services but also trains the next generation of professionals through its medical and nursing programs.',
        'The values instilled by its founders — integrity, compassion, discipline, and faith — continue to shape the culture of the hospital. Every patient is treated with care and respect, in a setting that values both science and humanity.',
      ],
    },
    {
      'title': ['A Continuing Legacy'],
      'paragraphs': [
        'More than two decades later, the legacy of Dr. Sukhato A. Sema and Mrs. Hokhuli Sema lives on—not only in the buildings they constructed but in the lives they have touched. Their journey reminds us that when vision is guided by values, and work is strengthened by quiet faith, lasting impact is possible.',
        'Their story is not just about building a hospital — it’s about creating a space where care meets conviction, and where service is a reflection of something\u00a0deeper.',
      ],
    },
  ];
}

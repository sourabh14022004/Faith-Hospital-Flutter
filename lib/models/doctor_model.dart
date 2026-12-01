class DoctorModel {
  final String docID;
  final String fullName;
  final String department;
  final String qualifications;
  final String specialist;
  final String role;
  final String experience;
  final String dateCreated;
  final double fee;
  final String photo;
  final bool isActive;
  final bool isAvailable;
  final double rating;
  final String timings;
  final dynamic visitingFrom;
  final dynamic visitingTill;
  final String description;

  const DoctorModel({
    required this.docID,
    required this.fullName,
    required this.department,
    required this.qualifications,
    required this.specialist,
    this.role = 'Doctor',
    required this.experience,
    this.dateCreated = '',
    required this.fee,
    required this.photo,
    required this.isActive,
    required this.isAvailable,
    required this.rating,
    required this.timings,
    this.visitingFrom,
    this.visitingTill,
    this.description = '',
  });

  static String _capFirst(dynamic v) {
    final s = (v ?? '').toString().trim();
    if (s.isEmpty) return '';
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  factory DoctorModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawFee = map['fees'] ?? map['fee'] ?? map['consultationFee'] ?? 500;
    final rawRating = map['rating'] ?? 4.8;
    return DoctorModel(
      docID: (map['docID'] ?? docId).toString(),
      fullName: _capFirst(map['fullName'] ?? map['name'] ?? ''),
      department: _capFirst(map['department'] ?? map['speciality'] ?? ''),
      qualifications: _capFirst(
          map['qualifications'] ?? map['qualification'] ?? map['designation'] ?? ''),
      specialist: _capFirst(map['specialist'] ?? 'Specialist'),
      role: _capFirst(map['role'] ?? 'Doctor'),
      experience: (map['experience'] ?? '').toString(),
      dateCreated: (map['date_created'] ?? '').toString(),
      fee: rawFee is num ? rawFee.toDouble() : (double.tryParse(rawFee.toString()) ?? 500),
      photo: (map['photo'] ?? map['image'] ?? map['dataset'] ?? '').toString(),
      isActive: map['isActive'] != false,
      isAvailable: map['isAvailable'] != false,
      rating: rawRating is num ? rawRating.toDouble() : (double.tryParse(rawRating.toString()) ?? 4.8),
      timings: (map['timings'] ?? map['schedule'] ?? '').toString(),
      visitingFrom: map['visiting_from'],
      visitingTill: map['visiting_till'],
      description: (map['description'] ?? map['about'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'docID': docID,
        'fullName': fullName,
        'department': department,
        'qualifications': qualifications,
        'specialist': specialist,
        'role': role,
        'experience': experience,
        'date_created': dateCreated,
        'fee': fee,
        'photo': photo,
        'isActive': isActive,
        'isAvailable': isAvailable,
        'rating': rating,
        'timings': timings,
        'visiting_from': visitingFrom,
        'visiting_till': visitingTill,
        'description': description,
      };
}

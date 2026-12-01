class EventModel {
  final String docID;
  final String title;
  final String description;
  final String date;
  final String time;
  final String location;
  final String image;
  final String activities;
  final bool isActive;

  const EventModel({
    required this.docID,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.location,
    required this.image,
    this.activities = '',
    required this.isActive,
  });

  factory EventModel.fromMap(Map<String, dynamic> map, String docId) {
    final start = (map['startingDate'] ?? map['date'] ?? map['eventDate'] ?? '')
        .toString()
        .trim();
    final end = (map['endingDate'] ?? '').toString().trim();
    final dateText = (end.isNotEmpty && end != start && start.isNotEmpty)
        ? '$start - $end'
        : (start.isNotEmpty ? start : end);

    return EventModel(
      docID: (map['docID'] ?? docId).toString(),
      title: (map['eventName'] ?? map['title'] ?? map['name'] ?? '')
          .toString()
          .trim(),
      description: (map['description'] ?? '').toString().trim(),
      date: dateText,
      time: (map['time'] ?? '').toString().trim(),
      location: (map['place'] ?? map['location'] ?? 'Faith Hospital, Dimapur')
          .toString()
          .trim(),
      image: (map['photo'] ?? map['image'] ?? map['banner'] ?? '')
          .toString()
          .trim(),
      activities: (map['activities'] ?? '').toString().trim(),
      isActive: map['isActive'] != false,
    );
  }
}

class NoticeModel {
  final String docID;
  final String userID;
  final String title;
  final String message;
  final String type; // 'invitation' or 'general'
  final String status; // 'Pending', 'Accepted', 'Rejected'
  final String remarks;
  final String file;
  final String dateCreated;

  const NoticeModel({
    required this.docID,
    required this.userID,
    required this.title,
    required this.message,
    required this.type,
    required this.status,
    required this.remarks,
    required this.file,
    required this.dateCreated,
  });

  factory NoticeModel.fromMap(Map<String, dynamic> map, String docId) {
    return NoticeModel(
      docID: (map['docID'] ?? docId).toString(),
      userID: (map['userID'] ?? '').toString(),
      title: (map['title'] ?? 'Notice').toString(),
      message: (map['message'] ?? map['description'] ?? '').toString(),
      type: (map['type'] ?? 'general').toString(),
      status: (map['status'] ?? 'Pending').toString(),
      remarks: (map['remarks'] ?? '').toString(),
      file: (map['file'] ?? map['photo'] ?? map['url'] ?? '').toString(),
      dateCreated: (map['date_created'] ?? '').toString(),
    );
  }
}

class PrescriptionModel {
  final String docID;
  final String userID;
  final String doctorName;
  final String date;
  final String photo;
  final String remarks;
  final String dateCreated;

  const PrescriptionModel({
    required this.docID,
    required this.userID,
    required this.doctorName,
    required this.date,
    required this.photo,
    required this.remarks,
    required this.dateCreated,
  });

  factory PrescriptionModel.fromMap(Map<String, dynamic> map, String docId) {
    return PrescriptionModel(
      docID: (map['docID'] ?? docId).toString(),
      userID: (map['userID'] ?? '').toString(),
      doctorName: (map['doctorName'] ?? map['doctor'] ?? '').toString(),
      date: (map['date'] ?? map['date_created'] ?? '').toString(),
      photo: (map['photo'] ?? map['image'] ?? '').toString(),
      remarks: (map['remarks'] ?? map['description'] ?? '').toString(),
      dateCreated: (map['date_created'] ?? '').toString(),
    );
  }
}

class HelpdeskModel {
  final String docID;
  final String phone;
  final String fullName;
  final String type; // 'Feedback' or 'Suggestion'
  final String message;
  final String status; // 'open', 'in_progress', 'resolved', 'closed'
  final String createdAt;

  const HelpdeskModel({
    required this.docID,
    required this.phone,
    required this.fullName,
    required this.type,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory HelpdeskModel.fromMap(Map<String, dynamic> map, String docId) {
    return HelpdeskModel(
      docID: (map['docID'] ?? docId).toString(),
      phone: (map['phone'] ?? '').toString(),
      fullName: (map['fullName'] ?? map['name'] ?? '').toString(),
      type: (map['type'] ?? 'Feedback').toString(),
      message: (map['message'] ?? '').toString(),
      status: (map['status'] ?? 'open').toString(),
      createdAt: (map['created_at'] ?? '').toString(),
    );
  }
}

class HelplineModel {
  final String id;
  final String title;
  final String subtitle;
  final String phone;
  final String type; // helpdesk | ambulance | general
  final int sortOrder;
  final bool isActive;

  const HelplineModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.phone,
    this.type = 'general',
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory HelplineModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawOrder = map['sortOrder'] ?? 0;
    return HelplineModel(
      id: (map['id'] ?? docId).toString(),
      title: (map['title'] ?? map['name'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? map['description'] ?? map['address'] ?? '').toString(),
      phone: (map['phone'] ?? map['number'] ?? '').toString(),
      type: (map['type'] ?? 'general').toString(),
      sortOrder: rawOrder is num
          ? rawOrder.toInt()
          : (int.tryParse(rawOrder.toString()) ?? 0),
      isActive: map['isActive'] != false,
    );
  }
}

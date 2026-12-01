import 'package:material_ui/material_ui.dart';
import '../core/app_data.dart';

class MriCategoryStyle {
  final Color bg;
  final Color text;
  final Color border;

  const MriCategoryStyle({
    required this.bg,
    required this.text,
    required this.border,
  });
}

class MriTestModel {
  final String id;
  final String name;
  final String category;
  final int price;
  final String description;
  final String? customIconUrl;
  final bool isActive;
  final int sortOrder;

  const MriTestModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.customIconUrl,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory MriTestModel.fromMap(Map<String, dynamic> map, String docId) {
    final rawPrice = map['price'] ?? 0;
    final rawOrder = map['sortOrder'] ?? 0;
    final rawIcon = (map['iconUrl'] ?? map['image'] ?? '').toString().trim();
    return MriTestModel(
      id: (map['id'] ?? docId).toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      price: rawPrice is num
          ? rawPrice.toInt()
          : (int.tryParse(rawPrice.toString()) ?? 0),
      description: (map['description'] ?? '').toString(),
      customIconUrl: rawIcon.isNotEmpty ? rawIcon : null,
      isActive: map['isActive'] != false,
      sortOrder: rawOrder is num
          ? rawOrder.toInt()
          : (int.tryParse(rawOrder.toString()) ?? 0),
    );
  }

  int get amountInPaise => price * 100;

  String get iconUrl {
    if (customIconUrl != null && customIconUrl!.isNotEmpty) {
      return customIconUrl!;
    }
    if (id == 'mri_tongue' || id == 'mri_tmj') {
      return AppData.mriIcons['dental']!;
    }
    if (id == 'mri_breast') {
      return AppData.mriIcons['oncology']!;
    }
    if (id == 'mri_abdomen') {
      return AppData.mriIcons['gastro']!;
    }
    switch (category) {
      case 'Head & Neck':
        return AppData.mriIcons['neurology']!;
      case 'Spine':
        return AppData.mriIcons['orthopedics']!;
      case 'Body':
        return AppData.mriIcons['nephrology']!;
      case 'Vascular':
        return AppData.mriIcons['cardiology']!;
      case 'Joints & Extremities':
        return AppData.mriIcons['orthopedics']!;
      default:
        return AppData.mriIcons['neurology']!;
    }
  }

  MriCategoryStyle get categoryStyle {
    switch (category) {
      case 'Spine':
        return const MriCategoryStyle(
          bg: Color(0xFFF0FDF4),
          text: Color(0xFF15803D),
          border: Color(0xFFBBF7D0),
        );
      case 'Body':
        return const MriCategoryStyle(
          bg: Color(0xFFFAF5FF),
          text: Color(0xFF7E22CE),
          border: Color(0xFFE9D5FF),
        );
      case 'Vascular':
        return const MriCategoryStyle(
          bg: Color(0xFFFFF1F2),
          text: Color(0xFFBE123C),
          border: Color(0xFFFECDD3),
        );
      case 'Joints & Extremities':
        return const MriCategoryStyle(
          bg: Color(0xFFFFF7ED),
          text: Color(0xFFC2410C),
          border: Color(0xFFFFEDD5),
        );
      case 'Head & Neck':
      default:
        return const MriCategoryStyle(
          bg: Color(0xFFEBF3FF),
          text: Color(0xFF002266),
          border: Color(0xFFD4E5FF),
        );
    }
  }
}

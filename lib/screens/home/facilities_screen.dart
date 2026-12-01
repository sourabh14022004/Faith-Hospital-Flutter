import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/app_colors.dart';
import '../../core/app_data.dart';
import '../../core/app_theme.dart';
import '../../widgets/app_header.dart';
import '../../widgets/cached_image_box.dart';

class FacilitiesScreen extends StatefulWidget {
  const FacilitiesScreen({super.key});

  @override
  State<FacilitiesScreen> createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  String _activeTab = 'diagnostic'; // diagnostic | departments | amenities
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final facility in AppData.diagnosticFacilities) {
        final url = facility['image'] ?? '';
        if (url.startsWith('http://') || url.startsWith('https://')) {
          precacheImage(CachedNetworkImageProvider(url), context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(whiteBackground: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              color: AppColors.primary,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Faith Hospital',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white,
                      fontFamily: AppTheme.fontLatoBold,
                      fontSize: 28,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Facilities & Amenities',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white,
                      fontFamily: AppTheme.fontLatoBold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            // 3-Button Category Switcher
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  bottom: BorderSide(color: AppColors.borderSlate, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TabPill(
                      title: 'Diagnostic Facilities',
                      active: _activeTab == 'diagnostic',
                      onTap: () => setState(() => _activeTab = 'diagnostic'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TabPill(
                      title: 'Hospital Departments',
                      active: _activeTab == 'departments',
                      onTap: () => setState(() => _activeTab = 'departments'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TabPill(
                      title: 'General Amenities',
                      active: _activeTab == 'amenities',
                      onTap: () => setState(() => _activeTab = 'amenities'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (_activeTab == 'diagnostic') _buildDiagnosticSection(),
            if (_activeTab == 'departments') _buildDepartmentsSection(),
            if (_activeTab == 'amenities') _buildAmenitiesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticSection() {
    final fullCards = AppData.diagnosticFacilities
        .where((f) => f['cardClass'] == 'normal')
        .toList();
    final smallCards = AppData.diagnosticFacilities
        .where((f) => f['cardClass'] == 'small')
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Advanced Diagnostic Equipment',
            style: TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'State-of-the-art diagnostic facilities ensuring accurate and timely diagnosis',
            style: TextStyle(color: AppColors.mutedSlate, fontSize: 15),
          ),
          const SizedBox(height: 14),
          ...fullCards.map((f) => _FacilityCard(facility: f, small: false)),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: smallCards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (_, idx) =>
                _FacilityCard(facility: smallCards[idx], small: true),
          ),
        ],
      ),
    );
  }

  Widget _buildDepartmentsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Medical Departments',
            style: TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Comprehensive healthcare services across multiple specialties',
            style: TextStyle(color: AppColors.mutedSlate, fontSize: 15),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AppData.hospitalDepartments.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (_, idx) {
              final dept = AppData.hospitalDepartments[idx];
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CachedImageBox(
                      imageUrl: dept['icon'].toString(),
                      width: 45,
                      height: 45,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dept['name'].toString(),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 14,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hospital Amenities',
            style: TextStyle(
              fontFamily: AppTheme.fontLatoBold,
              fontSize: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Additional services and facilities for patient comfort and care',
            style: TextStyle(color: AppColors.mutedSlate, fontSize: 15),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: List.generate(AppData.generalAmenities.length, (i) {
                final a = AppData.generalAmenities[i];
                final isLast = i == AppData.generalAmenities.length - 1;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : const Border(
                            bottom: BorderSide(color: AppColors.borderLight),
                          ),
                  ),
                  child: Row(
                    children: [
                      Text(a['icon'].toString(), style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          a['name'].toString(),
                          style: const TextStyle(
                            fontFamily: AppTheme.fontLatoBold,
                            fontSize: 17,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          ...AppData.amenityCards.map(
            (card) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CachedImageBox(
                    imageUrl: card['image']!,
                    width: double.infinity,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      card['name']!,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String title;
  final bool active;
  final VoidCallback onTap;

  const _TabPill({
    required this.title,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.bgSoft,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            fontFamily: AppTheme.fontLatoBold,
            fontSize: 14.5,
            height: 1.2,
            color: active ? AppColors.white : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }
}

class _FacilityCard extends StatelessWidget {
  final Map<String, String> facility;
  final bool small;

  const _FacilityCard({required this.facility, required this.small});

  @override
  Widget build(BuildContext context) {
    final image = facility['image'] ?? '';
    return Container(
      margin: small ? EdgeInsets.zero : const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image.isNotEmpty)
            CachedImageBox(
              imageUrl: image,
              width: double.infinity,
              height: small ? 110 : 170,
              fit: BoxFit.cover,
              placeholderAsset: facility['placeholderAsset'],
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  facility['name'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: small ? 15.5 : 18,
                    color: AppColors.primary,
                  ),
                ),
                if ((facility['description'] ?? '').isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    facility['description']!,
                    maxLines: small ? 3 : 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.mutedSlate,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

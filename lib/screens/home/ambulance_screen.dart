import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/helpline_model.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';

class AmbulanceScreen extends StatefulWidget {
  const AmbulanceScreen({super.key});

  @override
  State<AmbulanceScreen> createState() => _AmbulanceScreenState();
}

class _AmbulanceScreenState extends State<AmbulanceScreen> {
  final _firebase = FirebaseService();
  List<HelplineModel> _helplines =
      List<HelplineModel>.from(FirebaseService.defaultHelplines);

  @override
  void initState() {
    super.initState();
    _loadHelplines();
  }

  Future<void> _loadHelplines({bool forceRefresh = false}) async {
    try {
      final fetched =
          await _firebase.fetchHelplines(forceRefresh: forceRefresh);
      if (mounted && fetched.isNotEmpty) {
        setState(() => _helplines = fetched);
      }
    } catch (_) {
      // Keep defaultHelplines fallback when Firebase is unavailable.
    }
  }

  Future<void> _callHelpline(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      AppToast.show(context, 'Unable to open phone dialer', type: AppToastType.info);
    }
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'helpdesk':
        return Icons.support_agent;
      case 'ambulance':
        return Icons.local_hospital;
      default:
        return Icons.phone_in_talk_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: RefreshIndicator(
        onRefresh: () => _loadHelplines(forceRefresh: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/ambulance.png',
                      width: 66,
                      height: 66,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Helpline',
                            style: TextStyle(
                              color: AppColors.white,
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 22,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '24/7 Emergency Support & Ambulance Dispatch',
                            style: TextStyle(
                              color: Color(0xFFD6E2FF),
                              fontFamily: AppTheme.fontLatoRegular,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Helplines',
                style: TextStyle(
                  fontFamily: AppTheme.fontLatoBold,
                  fontSize: 21,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < _helplines.length; i++) ...[
                _HelplineCard(
                  title: _helplines[i].title,
                  subtitle: _helplines[i].subtitle,
                  phone: _helplines[i].phone,
                  icon: _iconForType(_helplines[i].type),
                  onCall: () => _callHelpline(context, _helplines[i].phone),
                ),
                if (i < _helplines.length - 1) ...[
                  const SizedBox(height: 12),
                  Container(
                    height: 1.2,
                    color: AppColors.divider,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HelplineCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String phone;
  final IconData icon;
  final VoidCallback onCall;

  const _HelplineCard({
    required this.title,
    required this.subtitle,
    required this.phone,
    required this.icon,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 18,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.mutedSlate,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  phone,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 16.5,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onPressed: onCall,
            icon: const Icon(Icons.call, size: 16),
            label: const Text(
              'Call',
              style: TextStyle(fontFamily: AppTheme.fontLatoBold),
            ),
          ),
        ],
      ),
    );
  }
}

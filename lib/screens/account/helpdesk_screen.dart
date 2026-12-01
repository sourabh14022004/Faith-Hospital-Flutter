import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/community_models.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loader_modal.dart';
import '../../widgets/login_required_modal.dart';

class HelpdeskScreen extends StatefulWidget {
  const HelpdeskScreen({super.key});

  @override
  State<HelpdeskScreen> createState() => _HelpdeskScreenState();
}

class _HelpdeskScreenState extends State<HelpdeskScreen> {
  final _firebase = FirebaseService();
  final _messageCtrl = TextEditingController();

  String _type = 'Feedback'; // Feedback | Suggestion
  List<HelpdeskModel> _tickets = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTickets() async {
    final user = context.read<AuthProvider>().user;
    if (user == null || user.isGuest || user.phone.isEmpty) return;
    try {
      final list = await _firebase.fetchHelpdeskTickets(user.phone);
      if (mounted) setState(() => _tickets = list);
    } catch (_) {}
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null || auth.isGuest) {
      LoginRequiredModal.show(
        context,
        message: 'Please login or register to submit Feedback or Suggestions.',
      );
      return;
    }
    final msg = _messageCtrl.text.trim();
    if (msg.isEmpty) {
      AppToast.show(context, 'Please enter your message', type: AppToastType.info);
      return;
    }

    setState(() => _loading = true);
    try {
      await _firebase.submitHelpdeskTicket(
        fullName: user.fullName,
        phone: user.phone,
        type: _type,
        message: msg,
      );
      _messageCtrl.clear();
      if (mounted) {
        AppToast.show(context, 'Submitted successfully', type: AppToastType.success);
      }
      await _loadTickets();
    } catch (e) {
      if (mounted) {
        AppToast.show(context, 'Submission failed: $e', type: AppToastType.error);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmDelete(HelpdeskModel t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Submission'),
        content: const Text('Are you sure you want to delete this submission?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await _firebase.deleteHelpdeskTicket(t.docID);
      if (mounted) {
        AppToast.show(context, 'Submission deleted', type: AppToastType.info);
      }
      _loadTickets();
    }
  }

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return AppColors.emeraldBg;
      case 'in_progress':
        return const Color(0xFFE3F0FF);
      case 'closed':
        return AppColors.redBg;
      case 'open':
      default:
        return AppColors.amberBg;
    }
  }

  Color _statusFg(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return AppColors.emeraldDark;
      case 'in_progress':
        return AppColors.skyBlue;
      case 'closed':
        return AppColors.red;
      case 'open':
      default:
        return AppColors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return LoaderOverlay(
      visible: _loading,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: const AppHeader(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: ['Feedback', 'Suggestion'].map((tab) {
                  final active = _type == tab;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: tab == 'Feedback' ? 8 : 0),
                      child: InkWell(
                        onTap: () => setState(() => _type = tab),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? AppColors.primary : AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              color: active ? AppColors.white : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      initialValue: user?.fullName ?? '',
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: user?.phone ?? '',
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageCtrl,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Your $_type',
                        hintText: 'Write your message...',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                        ),
                        onPressed: _submit,
                        child: const Text(
                          'Submit',
                          style: TextStyle(fontFamily: AppTheme.fontLatoBold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_tickets.isNotEmpty) ...[
                const SizedBox(height: 22),
                const Text(
                  'Your Submissions',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 19,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                ..._tickets.map(
                  (t) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t.type,
                              style: const TextStyle(
                                fontFamily: AppTheme.fontLatoBold,
                                color: AppColors.primary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _statusBg(t.status),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                t.status,
                                style: TextStyle(
                                  fontFamily: AppTheme.fontLatoBold,
                                  fontSize: 13.5,
                                  color: _statusFg(t.status),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(t.message),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => _confirmDelete(t),
                            child: const Text(
                              'Delete',
                              style: TextStyle(
                                color: AppColors.red,
                                fontFamily: AppTheme.fontLatoBold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

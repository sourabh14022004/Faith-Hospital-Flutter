import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/community_models.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/cached_image_box.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  final _firebase = FirebaseService();
  List<NoticeModel> _notices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final uid = context.read<AuthProvider>().user?.userID ?? '';
      if (uid.isNotEmpty) {
        final list = await _firebase.fetchNotices(uid);
        if (mounted) setState(() => _notices = list);
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _accept(NoticeModel notice) async {
    await _firebase.updateNoticeStatus(docID: notice.docID, status: 'Accepted');
    if (mounted) {
      AppToast.show(context, 'Invitation Accepted', type: AppToastType.success);
    }
    _load();
  }

  void _promptDecline(NoticeModel notice) {
    final remarksCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Decline Reason',
          style: TextStyle(fontFamily: AppTheme.fontLatoBold),
        ),
        content: TextField(
          controller: remarksCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter remarks...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _firebase.updateNoticeStatus(
                docID: notice.docID,
                status: 'Rejected',
                remarks: remarksCtrl.text.trim(),
              );
              if (mounted) {
                AppToast.show(context, 'Invitation Declined', type: AppToastType.info);
              }
              _load();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _openImageModal(String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black.withValues(alpha: 0.92),
        child: Stack(
          children: [
            Center(
              child: CachedImageBox(
                imageUrl: url,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: CircleAvatar(
                backgroundColor: Colors.white24,
                child: IconButton(
                  icon: const Icon(Icons.close, color: AppColors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _notices.isEmpty
                  ? ListView(
                      children: [
                        const SizedBox(height: 80),
                        Image.asset(
                          'assets/images/empty.gif',
                          height: 180,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        const Center(
                          child: Text(
                            'No Notices Found',
                            style: TextStyle(
                              fontFamily: AppTheme.fontLatoBold,
                              fontSize: 19,
                              color: AppColors.mutedSlate,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _notices.length,
                      itemBuilder: (_, idx) {
                        final n = _notices[idx];
                        final isInvitation = n.type == 'invitation';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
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
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontLatoBold,
                                        fontSize: 18,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  if (n.dateCreated.isNotEmpty)
                                    Text(
                                      n.dateCreated,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.mutedSlate,
                                      ),
                                    ),
                                ],
                              ),
                              if (n.message.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  n.message,
                                  style: const TextStyle(
                                    color: AppColors.darkText,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              if (isInvitation) ...[
                                if (n.status == 'Accepted' || n.status == 'Rejected')
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: n.status == 'Accepted'
                                          ? AppColors.emeraldBg
                                          : AppColors.redBg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      n.status == 'Accepted' ? 'Accepted' : 'Declined',
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontLatoBold,
                                        color: n.status == 'Accepted'
                                            ? AppColors.emeraldDark
                                            : AppColors.red,
                                      ),
                                    ),
                                  )
                                else
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.emeraldDark,
                                            foregroundColor: AppColors.white,
                                          ),
                                          onPressed: () => _accept(n),
                                          child: const Text('Accept'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: AppColors.red,
                                            side: const BorderSide(color: AppColors.red),
                                          ),
                                          onPressed: () => _promptDecline(n),
                                          child: const Text('Decline'),
                                        ),
                                      ),
                                    ],
                                  ),
                              ] else if (n.file.isNotEmpty) ...[
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.white,
                                  ),
                                  onPressed: () => _openImageModal(n.file),
                                  icon: const Icon(Icons.visibility_outlined, size: 18),
                                  label: const Text('View File'),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

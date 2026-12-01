import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/community_models.dart';
import '../../navigation/app_router.dart';
import '../../services/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({super.key});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  final _firebase = FirebaseService();
  List<PrescriptionModel> _items = [];
  bool _loading = true;
  final Set<String> _expanded = {};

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
        final list = await _firebase.fetchPrescriptions(uid);
        if (mounted) {
          setState(() => _items = list);
          for (final item in list) {
            if (item.photo.startsWith('http')) {
              precacheImage(CachedNetworkImageProvider(item.photo), context);
            }
          }
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _openPreview(String url) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black.withValues(alpha: 0.92),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InteractiveViewer(
                  child: url.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: url,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          fadeInDuration: Duration.zero,
                          placeholder: (_, _) => const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                            ),
                          ),
                          errorWidget: (_, _, _) => const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.white,
                            size: 48,
                          ),
                        )
                      : Image.asset(
                          'assets/images/empty_transparent.png',
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ),
            Positioned(
              top: 50,
              right: 20,
              child: InkWell(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: AppColors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(PrescriptionModel item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Prescription'),
        content: const Text('Are you sure you want to delete this prescription?'),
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
      await _firebase.deletePrescription(item);
      if (mounted) {
        AppToast.show(context, 'Prescription Deleted', type: AppToastType.info);
      }
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Prescriptions',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 24,
                    color: AppColors.primary,
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    await Navigator.of(context).pushNamed(AppRoutes.addPrescription);
                    _load();
                  },
                  child: const Text(
                    'Upload +',
                    style: TextStyle(fontFamily: AppTheme.fontLatoBold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _items.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 70),
                              Image.asset('assets/images/empty.gif', height: 170),
                              const SizedBox(height: 12),
                              const Center(
                                child: Text(
                                  'No  Records',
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
                            itemCount: _items.length,
                            itemBuilder: (_, idx) {
                              final item = _items[idx];
                              final open = _expanded.contains(item.docID);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InkWell(
                                      onTap: () => setState(() {
                                        if (open) {
                                          _expanded.remove(item.docID);
                                        } else {
                                          _expanded.add(item.docID);
                                        }
                                      }),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          ClipOval(
                                            child: Image.asset(
                                              'assets/images/doctor_prescription.png',
                                              width: 44,
                                              height: 44,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Doctor: ${item.doctorName.isEmpty ? 'Other' : item.doctorName}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontFamily:
                                                        AppTheme.fontLatoBold,
                                                    fontSize: 16.5,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .calendar_today_outlined,
                                                      size: 13.5,
                                                      color:
                                                          AppColors.mutedSlate,
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Expanded(
                                                      child: Text(
                                                        item.date,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 13.5,
                                                          color: AppColors
                                                              .mutedSlate,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (item.remarks.isNotEmpty) ...[
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    item.remarks,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: AppColors.darkText,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            open
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                            color: AppColors.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (open) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        height: 1.2,
                                        color: AppColors.divider,
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Description / Remarks:',
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontLatoBold,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.remarks.isEmpty ? '-' : item.remarks,
                                        style: const TextStyle(
                                          color: AppColors.mutedSlate,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primary,
                                                foregroundColor: AppColors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              onPressed: () =>
                                                  _openPreview(item.photo),
                                              child: const Text('View Image'),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.red,
                                              foregroundColor: AppColors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                            onPressed: () => _confirmDelete(item),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

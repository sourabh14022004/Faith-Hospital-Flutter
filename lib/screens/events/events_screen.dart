import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/community_models.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/cached_image_box.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final _firebase = FirebaseService();
  final _searchCtrl = TextEditingController();
  List<EventModel> _events = [];
  bool _loading = true;
  bool _showSearch = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<EventModel> get _filteredEvents {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _events;
    return _events.where((ev) {
      return ev.title.toLowerCase().contains(q) ||
          ev.description.toLowerCase().contains(q) ||
          ev.location.toLowerCase().contains(q) ||
          ev.date.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _load({bool fromRefresh = false}) async {
    if (fromRefresh && mounted) {
      AppToast.show(context, 'Please wait, refreshing data', type: AppToastType.info);
    } else {
      setState(() => _loading = true);
    }
    try {
      final list = await _firebase.fetchEvents();
      if (mounted) setState(() => _events = list);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEvents;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AppHeader(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Events',
                  style: TextStyle(
                    fontFamily: AppTheme.fontLatoBold,
                    fontSize: 22,
                    color: AppColors.darkText,
                  ),
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      _showSearch = !_showSearch;
                      if (!_showSearch) {
                        _searchCtrl.clear();
                        _query = '';
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: Icon(
                      _showSearch ? Icons.close : Icons.search,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search events...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.mutedSlate),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                ),
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _load(fromRefresh: true),
                    child: filtered.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Image.asset('assets/images/empty.gif', height: 170),
                              const Center(
                                child: Text(
                                  'No Upcoming Events',
                                  style: TextStyle(color: AppColors.mutedSlate),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, idx) {
                              final ev = filtered[idx];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.fromLTRB(6, 6, 6, 14),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.borderLight),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0D000000),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (ev.image.isNotEmpty)
                                      Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: AspectRatio(
                                              aspectRatio: 1,
                                              child: CachedImageBox(
                                                imageUrl: ev.image,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                fallbackAsset:
                                                    'assets/images/event_badge.png',
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: InkWell(
                                              onTap: () {
                                                SharePlus.instance.share(
                                                  ShareParams(
                                                    text:
                                                        '${ev.title}\n${ev.date} at ${ev.location}\n\n${ev.description}',
                                                  ),
                                                );
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              child: Container(
                                                width: 36,
                                                height: 36,
                                                decoration: const BoxDecoration(
                                                  color: Color(0x66000000),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.share_outlined,
                                                  color: AppColors.white,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    const SizedBox(height: 10),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  ev.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontFamily:
                                                        AppTheme.fontLatoBold,
                                                    fontSize: 18,
                                                    color: AppColors.darkText,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Icon(
                                                Icons.star,
                                                size: 16,
                                                color: AppColors.amber,
                                              ),
                                              const SizedBox(width: 4),
                                              const Text(
                                                '4.6/5',
                                                style: TextStyle(
                                                  fontFamily:
                                                      AppTheme.fontLatoBold,
                                                  fontSize: 13.5,
                                                  color: AppColors.darkText,
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (ev.description.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              ev.description,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.mutedSlate,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ],
                                          if (ev.date.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 15,
                                                  color: AppColors.mutedSlate,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    ev.date,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      color:
                                                          AppColors.mutedSlate,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                          if (ev.location.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.location_on_outlined,
                                                  size: 15,
                                                  color: AppColors.mutedSlate,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    ev.location,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      color:
                                                          AppColors.mutedSlate,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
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

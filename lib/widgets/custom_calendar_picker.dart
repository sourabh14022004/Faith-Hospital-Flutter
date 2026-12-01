import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';

/// Swipeable inline calendar widget matching `react-native-ui-datepicker` styling
/// used on Profile, Edit Profile, Checkout, MRI Checkout, and Add Prescription screens.
class CustomCalendarPicker extends StatefulWidget {
  final DateTime selectedDate;
  final DateTime minDate;
  final DateTime maxDate;
  final ValueChanged<DateTime> onDateSelected;

  const CustomCalendarPicker({
    super.key,
    required this.selectedDate,
    required this.minDate,
    required this.maxDate,
    required this.onDateSelected,
  });

  @override
  State<CustomCalendarPicker> createState() => _CustomCalendarPickerState();
}

class _CustomCalendarPickerState extends State<CustomCalendarPicker> {
  late DateTime _minMonth;
  late DateTime _maxMonth;
  late int _totalMonths;
  late int _currentPage;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _initBounds();
    _pageController = PageController(initialPage: _currentPage);
  }

  void _initBounds() {
    _minMonth = DateTime(widget.minDate.year, widget.minDate.month, 1);
    final rawMax = DateTime(widget.maxDate.year, widget.maxDate.month, 1);
    _maxMonth = rawMax.isBefore(_minMonth) ? _minMonth : rawMax;
    _totalMonths =
        ((_maxMonth.year - _minMonth.year) * 12 +
            (_maxMonth.month - _minMonth.month)) +
        1;
    final selectedOffset =
        (widget.selectedDate.year - _minMonth.year) * 12 +
        (widget.selectedDate.month - _minMonth.month);
    _currentPage = selectedOffset.clamp(0, _totalMonths - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime _monthForPage(int page) {
    return DateTime(_minMonth.year, _minMonth.month + page, 1);
  }

  void _changeMonth(int delta) {
    final target = _currentPage + delta;
    if (target < 0 || target >= _totalMonths) return;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Widget _buildMonthGrid(DateTime month) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = DateTime(month.year, month.month, 1).weekday % 7;
    final minOnly =
        DateTime(widget.minDate.year, widget.minDate.month, widget.minDate.day);
    final maxOnly =
        DateTime(widget.maxDate.year, widget.maxDate.month, widget.maxDate.day);

    final cells = <Widget>[];
    for (int i = 0; i < firstWeekday; i++) {
      cells.add(const SizedBox());
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final dayOnly = DateTime(month.year, month.month, day);
      final disabled = dayOnly.isBefore(minOnly) || dayOnly.isAfter(maxOnly);
      final selected = dayOnly.year == widget.selectedDate.year &&
          dayOnly.month == widget.selectedDate.month &&
          dayOnly.day == widget.selectedDate.day;

      cells.add(
        GestureDetector(
          onTap: disabled ? null : () => widget.onDateSelected(dayOnly),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              '$day',
              style: TextStyle(
                fontFamily:
                    selected ? AppTheme.fontLatoBold : AppTheme.fontLatoRegular,
                fontSize: 15,
                color: selected
                    ? AppColors.white
                    : (disabled
                        ? AppColors.hintGrey.withValues(alpha: 0.35)
                        : AppColors.darkText),
              ),
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: cells,
    );
  }

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final displayedMonth = _monthForPage(_currentPage);
    final canPrev = _currentPage > 0;
    final canNext = _currentPage < _totalMonths - 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(
                Icons.chevron_left,
                color: canPrev
                    ? AppColors.primary
                    : AppColors.hintGrey.withValues(alpha: 0.4),
              ),
              onPressed: canPrev ? () => _changeMonth(-1) : null,
            ),
            Text(
              DateFormat('MMMM yyyy').format(displayedMonth),
              style: const TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 18,
                color: AppColors.primary,
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.chevron_right,
                color: canNext
                    ? AppColors.primary
                    : AppColors.hintGrey.withValues(alpha: 0.4),
              ),
              onPressed: canNext ? () => _changeMonth(1) : null,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: weekdays
              .map(
                (w) => Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontLatoBold,
                        fontSize: 13.5,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 256,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _totalMonths,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (_, page) => _buildMonthGrid(_monthForPage(page)),
          ),
        ),
      ],
    );
  }
}

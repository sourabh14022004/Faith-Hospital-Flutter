import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';

/// Inline calendar widget matching `react-native-ui-datepicker` styling
/// used on Profile, Checkout, and MRI Checkout screens.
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
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _displayedMonth =
        DateTime(widget.selectedDate.year, widget.selectedDate.month, 1);
  }

  void _changeMonth(int delta) {
    final next = DateTime(_displayedMonth.year, _displayedMonth.month + delta, 1);
    final minM = DateTime(widget.minDate.year, widget.minDate.month, 1);
    final maxM = DateTime(widget.maxDate.year, widget.maxDate.month, 1);
    if (next.isBefore(minM) || next.isAfter(maxM)) return;
    setState(() => _displayedMonth = next);
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth =
        DateUtils.getDaysInMonth(_displayedMonth.year, _displayedMonth.month);
    final firstWeekday =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7;

    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final cells = <Widget>[];
    for (int i = 0; i < firstWeekday; i++) {
      cells.add(const SizedBox());
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final d = DateTime(_displayedMonth.year, _displayedMonth.month, day);
      final dayOnly = DateTime(d.year, d.month, d.day);
      final minOnly = DateTime(widget.minDate.year, widget.minDate.month, widget.minDate.day);
      final maxOnly = DateTime(widget.maxDate.year, widget.maxDate.month, widget.maxDate.day);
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
                fontFamily: selected ? AppTheme.fontLatoBold : AppTheme.fontLatoRegular,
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: AppColors.primary),
              onPressed: () => _changeMonth(-1),
            ),
            Text(
              DateFormat('MMMM yyyy').format(_displayedMonth),
              style: const TextStyle(
                fontFamily: AppTheme.fontLatoBold,
                fontSize: 18,
                color: AppColors.primary,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: AppColors.primary),
              onPressed: () => _changeMonth(1),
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
                        fontSize: 14,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.15,
          children: cells,
        ),
      ],
    );
  }
}

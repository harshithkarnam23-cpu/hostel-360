import 'package:material_ui/material_ui.dart';

/// Hairline UI `@hairline/time-picker` inspired spacious 3D wheel picker for
/// selecting Day/Date + Hour + Minute + AM/PM matching the app's neutral theme.
Future<DateTime?> showHairlineDateTimePicker({
  required BuildContext context,
  required String title,
  required DateTime initialDateTime,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetCtx) => _HairlineDateTimeSheet(
      title: title,
      initialDateTime: initialDateTime,
    ),
  );
}

class _HairlineDateTimeSheet extends StatefulWidget {
  const _HairlineDateTimeSheet({
    required this.title,
    required this.initialDateTime,
  });

  final String title;
  final DateTime initialDateTime;

  @override
  State<_HairlineDateTimeSheet> createState() => _HairlineDateTimeSheetState();
}

class _HairlineDateTimeSheetState extends State<_HairlineDateTimeSheet> {
  static const int _dayCount = 60;

  late final DateTime _baseDate;
  late int _dayIdx;
  late int _hourIdx;
  late int _minIdx;
  late int _ampmIdx;

  late final FixedExtentScrollController _dayCtrl;
  late final FixedExtentScrollController _hourCtrl;
  late final FixedExtentScrollController _minCtrl;
  late final FixedExtentScrollController _ampmCtrl;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _baseDate = DateTime(now.year, now.month, now.day);
    final initDay = DateTime(
      widget.initialDateTime.year,
      widget.initialDateTime.month,
      widget.initialDateTime.day,
    );
    _dayIdx = initDay.difference(_baseDate).inDays.clamp(0, _dayCount - 1);

    final h24 = widget.initialDateTime.hour;
    _ampmIdx = h24 >= 12 ? 1 : 0;
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    _hourIdx = h12 - 1;
    _minIdx = widget.initialDateTime.minute.clamp(0, 59);

    _dayCtrl = FixedExtentScrollController(initialItem: _dayIdx);
    _hourCtrl = FixedExtentScrollController(initialItem: _hourIdx);
    _minCtrl = FixedExtentScrollController(initialItem: _minIdx);
    _ampmCtrl = FixedExtentScrollController(initialItem: _ampmIdx);
  }

  @override
  void dispose() {
    _dayCtrl.dispose();
    _hourCtrl.dispose();
    _minCtrl.dispose();
    _ampmCtrl.dispose();
    super.dispose();
  }

  String _formatDay(int offset) {
    final dt = _baseDate.add(Duration(days: offset));
    if (offset == 0) return 'Today';
    if (offset == 1) return 'Tomorrow';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day}';
  }

  DateTime _buildResult() {
    final dayIdx = _dayCtrl.hasClients
        ? _dayCtrl.selectedItem.clamp(0, _dayCount - 1)
        : _dayIdx;
    final hourIdx = _hourCtrl.hasClients
        ? _hourCtrl.selectedItem.clamp(0, 11)
        : _hourIdx;
    final minIdx = _minCtrl.hasClients
        ? _minCtrl.selectedItem.clamp(0, 59)
        : _minIdx;
    final ampmIdx = _ampmCtrl.hasClients
        ? _ampmCtrl.selectedItem.clamp(0, 1)
        : _ampmIdx;

    final date = _baseDate.add(Duration(days: dayIdx));
    final h12 = hourIdx + 1;
    final h24 =
        (ampmIdx == 1) ? (h12 == 12 ? 12 : h12 + 12) : (h12 == 12 ? 0 : h12);
    return DateTime(date.year, date.month, date.day, h24, minIdx);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF09090B) : const Color(0xFFFAFAFA);
    final borderColor =
        isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7);
    final lensColor = isDark ? const Color(0xFF141414) : Colors.white;
    final foreground =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF09090B);
    final muted = isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: foreground,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, size: 22, color: muted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Clean hairline lens band matching app theme
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: lensColor,
                        border: Border.symmetric(
                          horizontal: BorderSide(color: borderColor),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: _DrumWheel(
                            controller: _dayCtrl,
                            count: _dayCount,
                            onSelected: (i) => setState(() => _dayIdx = i),
                            labelBuilder: _formatDay,
                            foreground: foreground,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _DrumWheel(
                            controller: _hourCtrl,
                            count: 12,
                            onSelected: (i) => setState(() => _hourIdx = i),
                            labelBuilder: (i) => '${i + 1}',
                            foreground: foreground,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _DrumWheel(
                            controller: _minCtrl,
                            count: 60,
                            onSelected: (i) => setState(() => _minIdx = i),
                            labelBuilder: (i) => i.toString().padLeft(2, '0'),
                            foreground: foreground,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _DrumWheel(
                            controller: _ampmCtrl,
                            count: 2,
                            onSelected: (i) => setState(() => _ampmIdx = i),
                            labelBuilder: (i) => i == 0 ? 'AM' : 'PM',
                            foreground: foreground,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_buildResult()),
                  style: FilledButton.styleFrom(
                    backgroundColor: foreground,
                    foregroundColor:
                        isDark ? const Color(0xFF09090B) : Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrumWheel extends StatelessWidget {
  const _DrumWheel({
    required this.controller,
    required this.count,
    required this.onSelected,
    required this.labelBuilder,
    required this.foreground,
  });

  final FixedExtentScrollController controller;
  final int count;
  final ValueChanged<int> onSelected;
  final String Function(int index) labelBuilder;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 46,
      diameterRatio: 1.5,
      perspective: 0.0025,
      overAndUnderCenterOpacity: 0.35,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onSelected,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, index) {
          return Center(
            child: Text(
              labelBuilder(index),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          );
        },
      ),
    );
  }
}

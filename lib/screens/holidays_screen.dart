import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class HolidaysScreen extends StatefulWidget {
  const HolidaysScreen({super.key});

  @override
  State<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends State<HolidaysScreen> {
  final _search = TextEditingController();
  late DateTime _visible;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visible = DateTime(now.year, now.month);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _shift(int months) {
    setState(() {
      _visible = DateTime(_visible.year, _visible.month + months);
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final holidays = AppScope.of(context).holidays;
    final monthHolidays = holidays.where((holiday) {
      return holiday.date.year == _visible.year &&
          holiday.date.month == _visible.month;
    }).toList();
    final query = _search.text.trim();
    final listed =
        (query.isEmpty
              ? monthHolidays
              : holidays.where((holiday) {
                  return holiday.date.year == _visible.year &&
                      matchesQuery(query, [
                        holiday.name,
                        holiday.type,
                        formatFullDate(holiday.date),
                      ]);
                }).toList())
          ..sort((a, b) => a.date.compareTo(b.date));

    return ConnectsPage(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Company Holidays',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'View company holidays and events',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ],
        ),
        ConnectsCard(
          child: Column(
            children: [
              Row(
                children: [
                  const ConnectsIcon(Icons.calendar_today_outlined, size: 16),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Holiday Calendar',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _YearButton(
                    year: _visible.year,
                    onChanged: (year) => setState(() {
                      _visible = DateTime(year, _visible.month);
                      _selected = null;
                    }),
                  ),
                  IconButton(
                    tooltip: 'Previous month',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: () => _shift(-1),
                    icon: const ConnectsIcon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      monthNames[_visible.month - 1],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: () => _shift(1),
                    icon: const ConnectsIcon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _MonthGrid(
                visible: _visible,
                selected: _selected,
                holidays: monthHolidays,
                onSelect: (day) => setState(() => _selected = day),
              ),
            ],
          ),
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Holiday Types',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final type in const [
                    'National',
                    'Religious',
                    'Company',
                    'Optional',
                  ])
                    ConnectsStatusChip(
                      label: type,
                      color: holidayColor(type, colors),
                    ),
                ],
              ),
            ],
          ),
        ),
        ConnectsSearchField(
          hint: 'Search holidays',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        if (listed.isEmpty)
          ConnectsCard(
            child: Text(
              'No holidays in this view.',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          )
        else
          for (final holiday in listed)
            _HolidayTile(
              holiday: holiday,
              highlighted:
                  _selected != null && isSameDay(holiday.date, _selected!),
            ),
      ],
    );
  }
}

class _YearButton extends StatelessWidget {
  const _YearButton({required this.year, required this.onChanged});

  final int year;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.raised,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final picked = await showOptionPicker(
            context,
            title: 'Year',
            options: const ['2025', '2026', '2027'],
            selected: '$year',
          );
          if (picked != null) onChanged(int.parse(picked));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            '$year  ▾',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.visible,
    required this.selected,
    required this.holidays,
    required this.onSelect,
  });

  final DateTime visible;
  final DateTime? selected;
  final List<Holiday> holidays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final first = DateTime(visible.year, visible.month);
    final days = DateTime(visible.year, visible.month + 1, 0).day;
    final leading = first.weekday % 7;
    final cells = leading + days;
    final trailing = (7 - cells % 7) % 7;
    final today = dateOnly(DateTime.now());

    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - 18) / 7;
        final ratio = cell < 40 ? cell / 44 : 1.0;
        return GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 3,
          crossAxisSpacing: 3,
          childAspectRatio: ratio,
          children: [
            for (final label in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Center(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ),
            for (var index = 0; index < leading + days + trailing; index++)
              if (index < leading || index >= leading + days)
                const SizedBox.shrink()
              else
                _DayCell(
                  day: DateTime(
                    visible.year,
                    visible.month,
                    index - leading + 1,
                  ),
                  today: today,
                  selected: selected,
                  holiday: _holidayOn(
                    holidays,
                    DateTime(visible.year, visible.month, index - leading + 1),
                  ),
                  onSelect: onSelect,
                ),
          ],
        );
      },
    );
  }

  Holiday? _holidayOn(List<Holiday> holidays, DateTime day) {
    for (final holiday in holidays) {
      if (isSameDay(holiday.date, day)) return holiday;
    }
    return null;
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.holiday,
    required this.onSelect,
  });

  final DateTime day;
  final DateTime today;
  final DateTime? selected;
  final Holiday? holiday;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isToday = isSameDay(day, today);
    final isSelected = selected != null && isSameDay(day, selected!);
    final accent = holiday == null
        ? colors.primary
        : holidayColor(holiday!.type, colors);
    return Material(
      color: isToday ? colors.soften(colors.primary) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isToday
              ? colors.primary
              : isSelected
              ? colors.textPrimary
              : colors.border,
        ),
      ),
      child: InkWell(
        onTap: () => onSelect(day),
        borderRadius: BorderRadius.circular(6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
            if (holiday != null)
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HolidayTile extends StatelessWidget {
  const _HolidayTile({required this.holiday, required this.highlighted});

  final Holiday holiday;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = holidayColor(holiday.type, colors);
    return ConnectsCard(
      color: highlighted ? colors.soften(colors.primary) : null,
      shadow: !highlighted,
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soften(color),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: Text(
                  '${holiday.date.day}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holiday.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  formatFullDate(holiday.date),
                  style: TextStyle(fontSize: 11, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          ConnectsStatusChip(label: holiday.type, color: color),
        ],
      ),
    );
  }
}

Color holidayColor(String type, ConnectsColors colors) {
  switch (type) {
    case 'National':
      return colors.danger;
    case 'Religious':
      return colors.accent;
    case 'Company':
      return colors.primaryText;
    case 'Optional':
      return colors.success;
    default:
      return colors.primaryText;
  }
}

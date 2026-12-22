import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_record_forms.dart';

/// Live holiday calendar, laid out like the website's management screen.
class AdminHolidays extends StatefulWidget {
  const AdminHolidays({super.key, required this.items});

  final List<AdminHoliday> items;

  @override
  State<AdminHolidays> createState() => _AdminHolidaysState();
}

class _AdminHolidaysState extends State<AdminHolidays> {
  final _search = TextEditingController();
  late DateTime _visible;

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
    setState(() => _visible = DateTime(_visible.year, _visible.month + months));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final yearItems = widget.items.where((item) {
      final start = item.start;
      if (start == null) return false;
      final end = item.end ?? start;
      return start.year <= _visible.year && end.year >= _visible.year;
    }).toList()..sort((a, b) => a.start!.compareTo(b.start!));
    final query = _search.text.trim().toLowerCase();
    final listed = query.isEmpty
        ? yearItems
        : yearItems.where((item) {
            return item.name.toLowerCase().contains(query) ||
                item.description.toLowerCase().contains(query);
          }).toList();
    final monthItems = yearItems
        .where((item) => _daysInMonth(item, _visible).isNotEmpty)
        .toList();
    return AdminCreateFab(
      label: 'Add holiday',
      onPressed: () => editHoliday(context),
      child: ConnectsPage(
        extraBottom: 72,
      children: [
        ConnectsCard(
          child: Column(
            children: [
              Row(
                children: [
                  _YearButton(
                    year: _visible.year,
                    onChanged: (year) => setState(
                      () => _visible = DateTime(year, _visible.month),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous month',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _shift(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      monthNames[_visible.month - 1],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _shift(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _MonthGrid(visible: _visible, holidays: monthItems),
            ],
          ),
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Holiday Types',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
                      color: _typeColor(type, colors),
                    ),
                ],
              ),
            ],
          ),
        ),
        _Heading(icon: Icons.view_list_outlined, label: 'List View'),
        ConnectsSearchField(
          hint: 'Search holidays...',
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        if (listed.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 28,
                  color: colors.textMuted,
                ),
                const SizedBox(height: 8),
                Text(
                  query.isEmpty
                      ? 'No holidays found'
                      : 'No holidays found matching your search',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ],
            ),
          )
        else
          for (final item in listed)
            _HolidayCard(
              item: item,
              actions: AdminWriteBar(
                onEdit: () => editHoliday(context, item),
                onDelete: item.id == null
                    ? null
                    : () => deleteHoliday(context, item),
              ),
            ),
      ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.colors.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
    final now = DateTime.now().year;
    final options = [
      for (var index = 0; index < 10; index++) '${now - 2 + index}',
    ];
    return Material(
      color: colors.raised,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final picked = await showOptionPicker(
            context,
            title: 'Year',
            options: options,
            selected: '$year',
          );
          if (picked != null) onChanged(int.parse(picked));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
  const _MonthGrid({required this.visible, required this.holidays});

  final DateTime visible;
  final List<AdminHoliday> holidays;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final first = DateTime(visible.year, visible.month);
    final days = DateTime(visible.year, visible.month + 1, 0).day;
    final leading = first.weekday % 7;
    final today = dateOnly(DateTime.now());
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - 18) / 7;
        return GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 3,
          crossAxisSpacing: 3,
          childAspectRatio: cell < 48 ? cell / 58 : 0.82,
          children: [
            for (final label in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
              Center(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ),
            for (var index = 0; index < leading; index++)
              const SizedBox.shrink(),
            for (var day = 1; day <= days; day++)
              _DayCell(
                day: DateTime(visible.year, visible.month, day),
                today: today,
                holidays: holidays
                    .where(
                      (item) => item.covers(
                        DateTime(visible.year, visible.month, day),
                      ),
                    )
                    .toList(),
              ),
          ],
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.holidays,
  });

  final DateTime day;
  final DateTime today;
  final List<AdminHoliday> holidays;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final current = isSameDay(day, today);
    final first = holidays.isEmpty ? null : holidays.first;
    final accent = first == null
        ? colors.border
        : _typeColor(first.type, colors);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: current ? colors.soften(colors.primary) : colors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: current ? colors.primary : colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 3, 2, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.center,
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                  color: current ? colors.primary : colors.textPrimary,
                ),
              ),
            ),
            if (first != null) ...[
              const SizedBox(height: 2),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.soften(accent),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  first.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: accent,
                    height: 1.1,
                  ),
                ),
              ),
            ],
            if (holidays.length > 1)
              Text(
                '+${holidays.length - 1}',
                style: TextStyle(fontSize: 8, color: colors.textMuted),
              ),
          ],
        ),
      ),
    );
  }
}

class _HolidayCard extends StatelessWidget {
  const _HolidayCard({required this.item, this.actions});

  final AdminHoliday item;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = _typeColor(item.type, colors);
    final range = _range(item);
    return ConnectsCard(
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (item.recurring) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.repeat, size: 14, color: colors.textMuted),
                    ],
                  ],
                ),
              ),
              if (item.imageUrl != null) ...[
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.imageUrl!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConnectsStatusChip(label: item.type, color: color),
              if (range.isNotEmpty)
                Text(
                  range,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              if (item.spanDays > 1)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.raised,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      '${item.spanDays} days',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

List<DateTime> _daysInMonth(AdminHoliday item, DateTime visible) {
  final start = item.start;
  if (start == null) return const [];
  final end = item.end ?? start;
  final first = DateTime(visible.year, visible.month);
  final last = DateTime(visible.year, visible.month + 1, 0);
  if (end.isBefore(first) || start.isAfter(last)) return const [];
  return [start];
}

Color _typeColor(String type, ConnectsColors colors) {
  switch (type.toLowerCase()) {
    case 'national':
      return colors.danger;
    case 'religious':
      return colors.accent;
    case 'company':
      return colors.primary;
    case 'optional':
      return colors.success;
    default:
      return colors.textMuted;
  }
}

String _range(AdminHoliday item) {
  final start = item.start;
  if (start == null) return '';
  final end = item.end;
  final startText = '${monthShort[start.month - 1]} ${start.day}';
  if (end == null || isSameDay(start, end)) return '$startText, ${start.year}';
  return '$startText - ${monthShort[end.month - 1]} ${end.day}, ${end.year}';
}

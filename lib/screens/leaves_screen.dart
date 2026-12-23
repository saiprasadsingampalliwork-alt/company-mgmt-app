import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class LeavesScreen extends StatefulWidget {
  const LeavesScreen({super.key});

  @override
  State<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends State<LeavesScreen> {
  final _search = TextEditingController();
  String _status = 'All Status';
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final now = DateTime.now();
    final pending = model.leaves
        .where((leave) => leave.status == 'Pending')
        .length;
    final approved = model.leaves
        .where((leave) => leave.status == 'Approved')
        .length;
    final rejected = model.leaves
        .where((leave) => leave.status == 'Rejected')
        .length;
    final takenDays = model.leaves
        .where((leave) => leave.status == 'Approved')
        .where((leave) => overlapsMonth(leave.start, leave.end, now))
        .fold<int>(
          0,
          (sum, leave) => sum + inclusiveDays(leave.start, leave.end),
        );
    final visibleLeaves = model.leaves.where((leave) {
      final statusOk = _status == 'All Status' || leave.status == _status;
      return statusOk &&
          overlapsMonth(leave.start, leave.end, _visible) &&
          matchesQuery(_search.text, [
            leave.employeeName,
            leave.type,
            leave.reason,
            leave.status,
          ]);
    }).toList();

    return ConnectsPage(
      extraBottom: 72,
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: ConnectsSearchField(
                hint: 'Search by name…',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: ConnectsSelectField(
                value: _status,
                options: const [
                  'All Status',
                  'Pending',
                  'Approved',
                  'Rejected',
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
            ),
          ],
        ),
        ConnectsGrid(
          children: [
            _LeaveStat(
              label: 'TOTAL LEAVES',
              value: '${model.leaves.length}',
              color: colors.textPrimary,
            ),
            _LeaveStat(
              label: 'PENDING',
              value: '$pending',
              color: colors.caution,
            ),
            _LeaveStat(
              label: 'APPROVED',
              value: '$approved',
              color: colors.success,
            ),
            _LeaveStat(
              label: 'REJECTED',
              value: '$rejected',
              color: colors.danger,
            ),
          ],
        ),
        ConnectsCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'This Month’s Leaves',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      takenDays == 0
                          ? 'No leaves taken this month.'
                          : '$takenDays day(s) approved this month.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$takenDays',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: colors.primaryText,
                ),
              ),
            ],
          ),
        ),
        ConnectsCard(
          child: Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => setState(() {
                  _visible = DateTime(_visible.year, _visible.month - 1);
                }),
                icon: const ConnectsIcon(Icons.chevron_left),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${monthNames[_visible.month - 1]} ${_visible.year}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${visibleLeaves.length} leave request${visibleLeaves.length == 1 ? '' : 's'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () => setState(() {
                  _visible = DateTime(_visible.year, _visible.month + 1);
                }),
                icon: const ConnectsIcon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        if (visibleLeaves.isEmpty)
          ConnectsCard(
            child: Text(
              'No leave requests for ${monthNames[_visible.month - 1]} ${_visible.year}.',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          )
        else
          for (final leave in visibleLeaves) _LeaveCard(leave: leave),
      ],
    );
  }
}

class _LeaveStat extends StatelessWidget {
  const _LeaveStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10, color: context.colors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.leave});

  final LeaveRequest leave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (leave.status) {
      'Approved' => colors.success,
      'Rejected' => colors.danger,
      _ => colors.warning,
    };
    return ConnectsRecord(
      title: leave.type,
      leading: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.soften(color, 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: SizedBox(
          width: 38,
          height: 38,
          child: ConnectsIcon(Icons.event_busy, size: 18, color: color),
        ),
      ),
      tags: [ConnectsStatusChip(label: leave.status, color: color)],
      subtitle: Text(
        '${formatFullDate(leave.start)} – ${formatFullDate(leave.end)} · ${inclusiveDays(leave.start, leave.end)} day(s)',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      details: [leave.reason],
      footer: leave.documentName == null
          ? null
          : Row(
              children: [
                ConnectsIcon(Icons.attach_file, size: 14, color: colors.textMuted),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    leave.documentName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ),
              ],
            ),
    );
  }
}

class ApplyLeaveForm extends StatefulWidget {
  const ApplyLeaveForm({super.key});

  @override
  State<ApplyLeaveForm> createState() => _ApplyLeaveFormState();
}

class _ApplyLeaveFormState extends State<ApplyLeaveForm> {
  String _type = 'Casual Leave';
  DateTime? _start;
  DateTime? _end;
  final _reason = TextEditingController();
  String? _document;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _datesValid =>
      _start != null &&
      _end != null &&
      !dateOnly(_end!).isBefore(dateOnly(_start!));

  bool get _valid =>
      _type.isNotEmpty && _datesValid && _reason.text.trim().isNotEmpty;

  String? get _dateError {
    if (_start == null || _end == null) return null;
    if (dateOnly(_end!).isBefore(dateOnly(_start!))) {
      return 'End date is before the start date';
    }
    return null;
  }

  void _submit() {
    final model = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    model.addLeave(
      LeaveRequest(
        id: model.nextId('leave'),
        employeeName: model.fullName,
        type: _type,
        start: _start!,
        end: _end!,
        reason: _reason.text.trim(),
        status: 'Pending',
        documentName: _document,
      ),
    );
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Leave request submitted')),
    );
  }

  Future<void> _pickDocument() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Sample files for this prototype'),
                subtitle: Text('PDF, JPG or PNG, up to 10MB'),
              ),
              for (final name in const [
                'medical-note.jpg',
                'approval.pdf',
                'travel.png',
              ])
                ListTile(
                  leading: const ConnectsIcon(Icons.insert_drive_file_outlined),
                  title: Text(name),
                  onTap: () => Navigator.pop(context, name),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) setState(() => _document = picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsSheetFrame(
      title: 'Apply for Leave',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Cancel',
              primary: false,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Submit Request',
              onPressed: _valid ? _submit : null,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConnectsSelectField(
            label: 'Leave Type',
            value: _type,
            options: kLeaveTypes,
            onChanged: (value) => setState(() => _type = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'Start Date',
            value: _start,
            onChanged: (value) => setState(() => _start = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'End Date',
            value: _end,
            error: _dateError,
            onChanged: (value) => setState(() => _end = value),
          ),
          if (_datesValid) ...[
            const SizedBox(height: 6),
            Text(
              '${inclusiveDays(_start!, _end!)} day(s)',
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Reason',
            hint: 'Please provide a reason for your leave…',
            controller: _reason,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: 'Supporting Document ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: '(Optional)',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          CustomPaint(
            painter: _DashedPainter(colors.border),
            child: InkWell(
              onTap: _pickDocument,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: _document == null
                      ? Column(
                          children: [
                            ConnectsIcon(
                              Icons.upload_outlined,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tap to upload · PDF, JPG, PNG (max 10MB)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            ConnectsIcon(
                              Icons.insert_drive_file_outlined,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_document!)),
                            IconButton(
                              tooltip: 'Remove file',
                              onPressed: () => setState(() => _document = null),
                              icon: const ConnectsIcon(Icons.close, size: 18),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 6).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter oldDelegate) =>
      oldDelegate.color != color;
}

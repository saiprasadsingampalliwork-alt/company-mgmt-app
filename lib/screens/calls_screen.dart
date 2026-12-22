import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';

class CallsScreen extends StatefulWidget {
  const CallsScreen({super.key});

  @override
  State<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends State<CallsScreen> {
  final _search = TextEditingController();
  String _status = 'All Status';
  String _service = 'All Services';
  bool _followUpsOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _status != 'All Status' || _service != 'All Services' || _followUpsOnly;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final today = dateOnly(DateTime.now());
    final todays = model.calls
        .where((call) => isSameDay(call.createdAt, today))
        .toList();
    final answered = todays.where((call) => call.status == 'Answered').length;
    final dueFollowUps = model.calls.where((call) {
      final followUp = call.followUp;
      return followUp != null && !dateOnly(followUp).isAfter(today);
    }).length;
    final services = {
      'All Services',
      ...model.calls.expand((call) => call.services),
    }.toList();
    final visible = model.calls.where((call) {
      final statusOk = _status == 'All Status' || call.status == _status;
      final serviceOk =
          _service == 'All Services' || call.services.contains(_service);
      final followOk =
          !_followUpsOnly ||
          (call.followUp != null && !dateOnly(call.followUp!).isAfter(today));
      return statusOk &&
          serviceOk &&
          followOk &&
          matchesQuery(_search.text, [call.name, call.phone, call.company]);
    }).toList();

    return ConnectsPage(
      extraBottom: 72,
      children: [
        ConnectsGrid(
          children: [
            ConnectsStatPill(
              label: 'TODAY CALLS',
              value: '${todays.length}',
              color: colors.primaryText,
              icon: Icons.phone_outlined,
            ),
            ConnectsStatPill(
              label: 'ANSWERED',
              value: '$answered',
              color: colors.success,
              icon: Icons.phone_callback_outlined,
            ),
          ],
        ),
        ConnectsStatPill(
          label: 'FOLLOW-UPS DUE',
          value: '$dueFollowUps',
          color: colors.warning,
          icon: Icons.schedule,
          selected: _followUpsOnly,
          onTap: () => setState(() => _followUpsOnly = !_followUpsOnly),
        ),
        ConnectsCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ConnectsSearchField(
                      hint: 'Search name or phone',
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _FilterButton(
                    active:
                        _status != 'All Status' || _service != 'All Services',
                    onPressed: () async {
                      final result =
                          await showConnectsSheet<
                            ({String status, String service})
                          >(
                            context,
                            _CallFilterSheet(
                              status: _status,
                              service: _service,
                              services: services,
                            ),
                          );
                      if (result == null) return;
                      setState(() {
                        _status = result.status;
                        _service = result.service;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _ToolButton(
                    icon: Icons.download_outlined,
                    tooltip: 'Template',
                    onPressed: () => showConnectsMessage(
                      context,
                      'Template download is not part of this prototype.',
                    ),
                  ),
                  const SizedBox(width: 6),
                  _ToolButton(
                    icon: Icons.upload_outlined,
                    tooltip: 'Import',
                    onPressed: () => showConnectsMessage(
                      context,
                      'Import is not part of this prototype.',
                    ),
                  ),
                  const SizedBox(width: 6),
                  _ToolButton(
                    icon: Icons.download_outlined,
                    tooltip: 'Export',
                    onPressed: () => showConnectsMessage(
                      context,
                      'Export is not part of this prototype.',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_filtered)
          Text(
            '${visible.length} call(s)',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        if (visible.isEmpty)
          ConnectsCard(
            child: Text(
              'No calls match this search.',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          )
        else
          for (final call in visible)
            _CallCard(
              call: call,
              onTap: () => showConnectsSheet(context, _CallDetail(call: call)),
            ),
      ],
    );
  }
}

class _CallCard extends StatelessWidget {
  const _CallCard({required this.call, required this.onTap});

  final CallRecord call;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  call.name.isEmpty ? call.phone : call.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ConnectsStatusChip(
                label: call.status,
                color: callStatusColor(call.status, colors),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ConnectsPhone(
            call.phone,
            style: const TextStyle(fontSize: 12),
          ),
          if (call.followUp != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: colors.textMuted),
                const SizedBox(width: 4),
                Text(
                  followUpLabel(call.followUp!),
                  style: TextStyle(fontSize: 11, color: colors.textMuted),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final service in call.services)
                ConnectsStatusChip(label: service, color: colors.primaryText),
            ],
          ),
        ],
      ),
    );
  }
}

class _CallDetail extends StatelessWidget {
  const _CallDetail({required this.call});

  final CallRecord call;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsSheetFrame(
      title: call.name.isEmpty ? 'Call' : call.name,
      footer: ConnectsButton(
        label: 'Close',
        primary: false,
        onPressed: () => Navigator.pop(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConnectsStatusChip(
            label: call.status,
            color: callStatusColor(call.status, colors),
          ),
          const SizedBox(height: 12),
          _DetailRow('Company', call.company.isEmpty ? '—' : call.company),
          _DetailRow('Phone', call.phone, dial: true),
          _DetailRow('Email', call.email.isEmpty ? '—' : call.email),
          _DetailRow('Services', call.services.join(' · ')),
          _DetailRow(
            'Follow-up',
            call.followUp == null ? '—' : formatSlashTime(call.followUp!),
          ),
          if (call.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Notes',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(call.notes, style: const TextStyle(fontSize: 13)),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.dial = false});

  final String label;
  final String value;
  final bool dial;

  @override
  Widget build(BuildContext context) {
    const valueStyle = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: context.colors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: dial
                ? Align(
                    alignment: Alignment.centerRight,
                    child: ConnectsPhone(value, style: valueStyle),
                  )
                : Text(value, textAlign: TextAlign.end, style: valueStyle),
          ),
        ],
      ),
    );
  }
}

class _CallFilterSheet extends StatefulWidget {
  const _CallFilterSheet({
    required this.status,
    required this.service,
    required this.services,
  });

  final String status;
  final String service;
  final List<String> services;

  @override
  State<_CallFilterSheet> createState() => _CallFilterSheetState();
}

class _CallFilterSheetState extends State<_CallFilterSheet> {
  late String _status = widget.status;
  late String _service = widget.service;

  @override
  Widget build(BuildContext context) {
    return ConnectsSheetFrame(
      title: 'Filters',
      footer: Row(
        children: [
          Expanded(
            child: ConnectsButton(
              label: 'Clear All',
              primary: false,
              onPressed: () => setState(() {
                _status = 'All Status';
                _service = 'All Services';
              }),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Apply',
              onPressed: () =>
                  Navigator.pop(context, (status: _status, service: _service)),
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsSelectField(
            label: 'Call Status',
            value: _status,
            options: const ['All Status', ...kCallStatuses],
            onChanged: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Service',
            value: _service,
            options: widget.services,
            onChanged: (value) => setState(() => _service = value),
          ),
        ],
      ),
    );
  }
}

class AddCallForm extends StatefulWidget {
  const AddCallForm({super.key});

  @override
  State<AddCallForm> createState() => _AddCallFormState();
}

class _AddCallFormState extends State<AddCallForm> {
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _notes = TextEditingController();
  String _status = 'Pending';
  DateTime? _followUp;
  final _services = <String>{};

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _phone.dispose();
    _email.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool get _phoneValid => phoneDigitCount(_phone.text) >= 8;

  void _changed() => setState(() {});

  void _create() {
    final model = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final phone = formatPhone(_phone.text);
    model.addCall(
      CallRecord(
        id: model.nextId('call'),
        name: _name.text.trim(),
        company: _company.text.trim(),
        phone: phone,
        email: _email.text.trim(),
        status: _status,
        services: _services.toList(),
        createdAt: DateTime.now(),
        followUp: _followUp,
        notes: _notes.text.trim(),
      ),
    );
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Call created')));
  }

  @override
  Widget build(BuildContext context) {
    return ConnectsSheetFrame(
      title: 'Add New ASE Call',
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
              label: 'Create Call',
              onPressed: _phoneValid ? _create : null,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConnectsTextField(
            label: 'Contact Name',
            controller: _name,
            onChanged: (_) => _changed(),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Company Name',
            hint: 'Enter contact’s company name…',
            controller: _company,
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Phone Number *',
            controller: _phone,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _changed(),
            error: _phone.text.isEmpty || _phoneValid
                ? null
                : 'Enter a phone number with at least 8 digits',
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Call Status',
            value: _status,
            options: kCallStatuses,
            onChanged: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'Follow-up Date (IST)',
            value: _followUp,
            withTime: true,
            onChanged: (value) => setState(() => _followUp = value),
          ),
          const SizedBox(height: 12),
          ConnectsCheckGroup(
            label: 'Service interest',
            options: kServiceInterests,
            selected: _services,
            onChanged: (value) => setState(() {
              _services
                ..clear()
                ..addAll(value);
            }),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Notes',
            hint: 'What was discussed?',
            controller: _notes,
            maxLines: 4,
            maxLength: 500,
            onChanged: (_) => _changed(),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.active, required this.onPressed});

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.raised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: active ? colors.primary : colors.border),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list,
                  size: 18,
                  color: active ? colors.primary : colors.textPrimary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? colors.primary : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, size: 18, color: colors.textPrimary),
          ),
        ),
      ),
    );
  }
}

Color callStatusColor(String status, ConnectsColors colors) {
  switch (status) {
    case 'Answered':
      return colors.success;
    case 'Pending':
      return colors.warning;
    case 'Not answered':
      return colors.danger;
    default:
      return colors.primaryText;
  }
}

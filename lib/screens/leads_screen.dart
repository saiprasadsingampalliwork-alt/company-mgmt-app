import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'lead_detail_screen.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  final _search = TextEditingController();
  bool _board = false;
  String _stage = 'All Stages';
  String _priority = 'All Priority';
  _LeadSort _sort = _LeadSort.recent;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Lead> _visible(List<Lead> leads) {
    final items = leads.where((lead) {
      final stageOk = _stage == 'All Stages' || lead.stage == _stage;
      final priorityOk =
          _priority == 'All Priority' || lead.priority == _priority;
      return stageOk &&
          priorityOk &&
          matchesQuery(_search.text, [
            lead.company,
            lead.contact,
            ...lead.services,
          ]);
    }).toList();
    switch (_sort) {
      case _LeadSort.company:
        items.sort((a, b) => a.company.compareTo(b.company));
      case _LeadSort.followUp:
        items.sort((a, b) {
          final left = a.nextFollowUp ?? DateTime(9999);
          final right = b.nextFollowUp ?? DateTime(9999);
          return left.compareTo(right);
        });
      case _LeadSort.recent:
        break;
    }
    return items;
  }

  void _open(Lead lead) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => LeadDetailScreen(leadId: lead.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final leads = _visible(model.leads);
    final filtered = _stage != 'All Stages' || _priority != 'All Priority';
    return ConnectsPage(
      extraBottom: 72,
      children: [
        ConnectsGrid(
          children: [
            ConnectsStatPill(
              label: 'TOTAL LEADS',
              value: '${model.leads.length}',
              color: colors.primaryText,
              icon: Icons.phone_in_talk_outlined,
            ),
            ConnectsStatPill(
              label: 'NEW',
              value: '${model.newLeads}',
              color: colors.success,
              icon: Icons.check_circle_outline,
            ),
            ConnectsStatPill(
              label: 'DEMO DONE',
              value: '${model.demoDoneLeads}',
              color: colors.primaryText,
              icon: Icons.arrow_forward,
            ),
            ConnectsStatPill(
              label: 'PRESENTATION',
              value: '${model.presentationLeads}',
              color: colors.warning,
              icon: Icons.more_time,
            ),
          ],
        ),
        ConnectsCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ConnectsSearchField(
                      hint: 'Search name, company',
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SquareIcon(
                    icon: Icons.filter_list,
                    tooltip: 'Filters',
                    active: filtered,
                    onPressed: () async {
                      final result =
                          await showConnectsSheet<
                            ({String stage, String priority})
                          >(
                            context,
                            _LeadFilterSheet(
                              stage: _stage,
                              priority: _priority,
                            ),
                          );
                      if (result == null) return;
                      setState(() {
                        _stage = result.stage;
                        _priority = result.priority;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _ViewToggle(
                    board: _board,
                    onChanged: (value) => setState(() => _board = value),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    onSelected: (value) {
                      switch (value) {
                        case 'company':
                          setState(() => _sort = _LeadSort.company);
                        case 'follow-up':
                          setState(() => _sort = _LeadSort.followUp);
                        case 'recent':
                          setState(() => _sort = _LeadSort.recent);
                        case 'export':
                          showConnectsMessage(
                            context,
                            'Export is not part of this prototype.',
                          );
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'recent',
                        child: Text('Recently added'),
                      ),
                      PopupMenuItem(
                        value: 'company',
                        child: Text('Sort by company'),
                      ),
                      PopupMenuItem(
                        value: 'follow-up',
                        child: Text('Sort by follow-up'),
                      ),
                      PopupMenuItem(value: 'export', child: Text('Export')),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_board)
          _LeadBoard(leads: leads, onOpen: _open)
        else if (leads.isEmpty)
          ConnectsCard(
            child: Text(
              'No leads match this search.',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          )
        else
          for (final lead in leads)
            _LeadCard(lead: lead, onTap: () => _open(lead)),
      ],
    );
  }
}

enum _LeadSort { recent, company, followUp }

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.onTap});

  final Lead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final contact = _shown(lead.contact);
    final phone = _shown(lead.phone);
    return ConnectsRecord(
      title: lead.company,
      avatar: lead.company,
      onTap: onTap,
      tags: [
        ConnectsStatusChip(
          label: lead.stage,
          color: _stageColor(lead.stage, colors),
        ),
      ],
      subtitle: contact == null && phone == null
          ? null
          : ConnectsInline(
              children: [
                if (contact != null && phone != null)
                  Flexible(
                    child: Text(
                      contact,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else if (contact != null)
                  Text(contact, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (phone != null)
                  ConnectsPhone(phone, style: const TextStyle(fontSize: 13)),
              ],
            ),
      details: [lead.services.join(', '), _shown(lead.budget)],
      footer: lead.nextFollowUp == null
          ? null
          : Row(
              children: [
                ConnectsIcon(Icons.event_outlined, size: 14, color: colors.textMuted),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    followUpLabel(lead.nextFollowUp!),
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

class _LeadBoard extends StatelessWidget {
  const _LeadBoard({required this.leads, required this.onOpen});

  final List<Lead> leads;
  final ValueChanged<Lead> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 460,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kLeadStages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final stage = kLeadStages[index];
          final column = leads.where((lead) => lead.stage == stage).toList();
          return SizedBox(
            width: 260,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.raised,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            stage,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${column.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: column.isEmpty
                          ? Text(
                              'No leads',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textMuted,
                              ),
                            )
                          : ListView.separated(
                              primary: false,
                              itemCount: column.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, itemIndex) => _LeadCard(
                                lead: column[itemIndex],
                                onTap: () => onOpen(column[itemIndex]),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LeadFilterSheet extends StatefulWidget {
  const _LeadFilterSheet({required this.stage, required this.priority});

  final String stage;
  final String priority;

  @override
  State<_LeadFilterSheet> createState() => _LeadFilterSheetState();
}

class _LeadFilterSheetState extends State<_LeadFilterSheet> {
  late String _stage = widget.stage;
  late String _priority = widget.priority;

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
                _stage = 'All Stages';
                _priority = 'All Priority';
              }),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ConnectsButton(
              label: 'Apply',
              onPressed: () =>
                  Navigator.pop(context, (stage: _stage, priority: _priority)),
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsSelectField(
            label: 'Stage',
            value: _stage,
            options: const ['All Stages', ...kLeadStages],
            onChanged: (value) => setState(() => _stage = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Priority',
            value: _priority,
            options: const ['All Priority', ...kPriorities],
            onChanged: (value) => setState(() => _priority = value),
          ),
        ],
      ),
    );
  }
}

class AddLeadForm extends StatefulWidget {
  const AddLeadForm({super.key});

  @override
  State<AddLeadForm> createState() => _AddLeadFormState();
}

class _AddLeadFormState extends State<AddLeadForm> {
  final _company = TextEditingController();
  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _budget = TextEditingController();
  final _value = TextEditingController();
  String _stage = 'New';
  String _priority = 'Medium';
  DateTime? _followUp;
  final _services = <String>{};

  @override
  void dispose() {
    _company.dispose();
    _contact.dispose();
    _phone.dispose();
    _email.dispose();
    _budget.dispose();
    _value.dispose();
    super.dispose();
  }

  bool get _valid =>
      _company.text.trim().isNotEmpty && _contact.text.trim().isNotEmpty;

  void _create() {
    final model = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    model.addLead(
      Lead(
        id: model.nextId('lead'),
        company: _company.text.trim(),
        contact: _contact.text.trim(),
        phone: _phone.text.trim().isEmpty ? '—' : formatPhone(_phone.text),
        email: _email.text.trim(),
        stage: _stage,
        services: _services.isEmpty ? const ['SEO'] : _services.toList(),
        budget: _budget.text.trim().isEmpty ? '—' : _budget.text.trim(),
        priority: _priority,
        projectValue: _value.text.trim().isEmpty ? '—' : _value.text.trim(),
        nextFollowUp: _followUp,
      ),
    );
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Lead added')));
  }

  @override
  Widget build(BuildContext context) {
    return ConnectsSheetFrame(
      title: 'Add Lead',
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
              label: 'Create Lead',
              onPressed: _valid ? _create : null,
            ),
          ),
        ],
      ),
      child: Column(
        children: [
          ConnectsTextField(
            label: 'Company Name *',
            controller: _company,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Contact Name *',
            controller: _contact,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Phone',
            controller: _phone,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Stage',
            value: _stage,
            options: kLeadStages,
            onChanged: (value) => setState(() => _stage = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Priority',
            value: _priority,
            options: kPriorities,
            onChanged: (value) => setState(() => _priority = value),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(label: 'Budget', controller: _budget),
          const SizedBox(height: 12),
          ConnectsTextField(label: 'Project value', controller: _value),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'Next follow-up',
            value: _followUp,
            onChanged: (value) => setState(() => _followUp = value),
          ),
          const SizedBox(height: 12),
          ConnectsCheckGroup(
            label: 'Services',
            options: kServiceInterests,
            selected: _services,
            onChanged: (value) => setState(() {
              _services
                ..clear()
                ..addAll(value);
            }),
          ),
        ],
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.board, required this.onChanged});

  final bool board;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleIcon(
            icon: Icons.view_list,
            tooltip: 'List',
            selected: !board,
            onTap: () => onChanged(false),
          ),
          _ToggleIcon(
            icon: Icons.view_kanban_outlined,
            tooltip: 'Board',
            selected: board,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ToggleIcon extends StatelessWidget {
  const _ToggleIcon({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? colors.primary : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            width: 48,
            height: 40,
            child: ConnectsIcon(
              icon,
              size: 18,
              color: selected ? Colors.white : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareIcon extends StatelessWidget {
  const _SquareIcon({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: active ? colors.primary : colors.border),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 48,
            height: 48,
            child: ConnectsIcon(
              icon,
              size: 18,
              color: active ? colors.primary : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

String? _shown(String value) {
  final text = value.trim();
  if (text == 'Not provided' || RegExp(r'^[₹0\s\-–—]*$').hasMatch(text)) {
    return null;
  }
  return text;
}

Color _stageColor(String stage, ConnectsColors colors) {
  switch (stage) {
    case 'New':
      return colors.success;
    case 'Presentation':
      return colors.warning;
    case 'Quote':
      return colors.accent;
    default:
      return colors.primaryText;
  }
}

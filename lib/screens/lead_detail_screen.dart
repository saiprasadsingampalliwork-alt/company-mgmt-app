import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';

class LeadDetailScreen extends StatelessWidget {
  const LeadDetailScreen({super.key, required this.leadId});

  final String leadId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final lead = model.leads.cast<Lead?>().firstWhere(
      (item) => item!.id == leadId,
      orElse: () => null,
    );
    return ConnectsScaffold(
      title: lead?.company ?? 'Lead',
      showBell: false,
      leading: IconButton(
        tooltip: 'Back',
        onPressed: () => Navigator.pop(context),
        icon: const ConnectsIcon(Icons.arrow_back, size: 22),
      ),
      body: lead == null
          ? const Center(child: Text('This lead is no longer available.'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                ConnectsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lead.company,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  lead.contact,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ConnectsStatusChip(
                            label: lead.stage,
                            color: colors.primaryText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ConnectsButton(
                              label: 'Call',
                              icon: Icons.phone_outlined,
                              onPressed: () => showConnectsMessage(
                                context,
                                'Calling ${lead.contact} · ${lead.phone}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ConnectsButton(
                              label: 'Task',
                              icon: Icons.checklist_outlined,
                              primary: false,
                              onPressed: () => showConnectsMessage(
                                context,
                                'Open Tasks to follow up with ${lead.company}.',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConnectsButton(
                            icon: Icons.mail_outline,
                            tooltip: 'Email',
                            primary: false,
                            expand: false,
                            onPressed: () => showConnectsMessage(
                              context,
                              'Email ${lead.email}',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ConnectsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pipeline',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (
                            var index = 0;
                            index < kLeadStages.length;
                            index++
                          )
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: _Step(
                                  label: kStageShort[index],
                                  filled:
                                      index <= kLeadStages.indexOf(lead.stage),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ConnectsCard(
                  child: Column(
                    children: [
                      _InfoRow('Services', lead.services.join(' · ')),
                      _InfoRow('Budget', lead.budget),
                      _InfoRow('Priority', lead.priority),
                      _InfoRow(
                        'Next follow-up',
                        lead.nextFollowUp == null
                            ? '—'
                            : formatFullDate(lead.nextFollowUp!),
                      ),
                      _InfoRow('Project value', lead.projectValue),
                      _InfoRow('Phone', lead.phone, dial: true),
                      _InfoRow('Email', lead.email, last: true),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.filled});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: filled ? colors.primary : colors.border,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: filled ? colors.primaryText : colors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.last = false, this.dial = false});

  final String label;
  final String value;
  final bool last;
  final bool dial;

  @override
  Widget build(BuildContext context) {
    const valueStyle = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 8),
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
          const SizedBox(width: 12),
          Flexible(
            child: dial
                ? ConnectsPhone(value, style: valueStyle)
                : Text(value, textAlign: TextAlign.end, style: valueStyle),
          ),
        ],
      ),
    );
  }
}

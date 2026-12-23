import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Accounts waiting on `GET /auth/users/pending/`.
///
/// Approve and reject use the live user endpoints.
class AdminPendingUsers extends StatelessWidget {
  const AdminPendingUsers({super.key, required this.people});

  final List<AdminPerson> people;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = people.length;
    return ConnectsPage(
      children: [
        ConnectsCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Users Pending Approval',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review and approve users created by HR',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _CountPill(count: count),
                ],
              ),
              if (people.isEmpty) ...[
                const SizedBox(height: 28),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.success.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: ConnectsIcon(
                      Icons.check_rounded,
                      size: 32,
                      color: colors.success,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'All Caught Up!',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'No users pending approval at the moment',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 16),
                for (var index = 0; index < people.length; index++) ...[
                  if (index > 0) const SizedBox(height: 12),
                  _PendingCard(
                    person: people[index],
                    actions: AdminWriteBar(
                      inline: true,
                      onApprove: people[index].recordId == null
                          ? null
                          : () => approveUser(context, people[index]),
                      onReject: people[index].recordId == null
                          ? null
                          : () => rejectUser(context, people[index]),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 76),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          Text(
            'Pending',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.person, this.actions});

  final AdminPerson person;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = person.name.isEmpty ? 'Unnamed' : person.name;
    final created = person.createdAt?.toLocal();
    final designation = person.designation.trim() == '-'
        ? ''
        : person.designation.trim();
    return ConnectsRecord(
      title: name,
      avatar: name,
      tags: [
        if (person.role.isNotEmpty)
          ConnectsStatusChip(
            label: person.role,
            color: _roleColor(colors, person.role),
          ),
      ],
      subtitle: designation.isEmpty && person.phone.isEmpty
          ? null
          : ConnectsInline(
              children: [
                if (designation.isNotEmpty)
                  Flexible(
                    child: Text(
                      designation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (person.phone.isNotEmpty)
                  ConnectsPhone(
                    person.phone,
                    style: const TextStyle(fontSize: 13),
                  ),
              ],
            ),
      details: [
        if (person.username.isNotEmpty) '@${person.username}',
        person.email,
        person.company,
        if (person.joiningDate != null)
          'Joining ${formatFullDate(person.joiningDate!)}',
        if (created != null) 'Created ${formatFullDate(created)}',
      ],
      footer: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                const ConnectsStatusChip(
                  label: 'Pending Approval',
                  color: Color(0xFFA16207),
                ),
                if (!person.active)
                  ConnectsStatusChip(label: 'Inactive', color: colors.danger),
              ],
            ),
          ),
          if (actions != null) ...[const SizedBox(width: 8), actions!],
        ],
      ),
    );
  }
}

Color _roleColor(ConnectsColors colors, String role) {
  switch (role.toLowerCase()) {
    case 'admin':
      return colors.accent;
    case 'hr':
      return colors.primary;
    case 'manager':
      return colors.primary;
    default:
      return colors.textSecondary;
  }
}

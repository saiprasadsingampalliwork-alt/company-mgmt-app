import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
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
                    child: Icon(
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E2A8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConnectsSoftIcon(
                  icon: Icons.person_outline,
                  color: colors.primary,
                  size: 44,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (person.role.isNotEmpty)
                            ConnectsStatusChip(
                              label: person.role,
                              color: _roleColor(colors, person.role),
                            ),
                          ConnectsStatusChip(
                            label: 'Pending Approval',
                            color: const Color(0xFFA16207),
                          ),
                          if (!person.active)
                            ConnectsStatusChip(
                              label: 'Inactive',
                              color: colors.danger,
                            ),
                        ],
                      ),
                      if (person.username.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '@${person.username}',
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (person.email.isNotEmpty)
              _Fact(icon: Icons.mail_outline, text: person.email),
            if (person.phone.isNotEmpty)
              _Fact(icon: Icons.phone_outlined, text: person.phone),
            if (person.designation.isNotEmpty)
              _Fact(icon: Icons.badge_outlined, text: person.designation),
            if (person.joiningDate != null)
              _Fact(
                icon: Icons.calendar_today_outlined,
                text: 'Joining: ${formatFullDate(person.joiningDate!)}',
              ),
            if (person.company.isNotEmpty)
              _Fact(
                icon: Icons.apartment_outlined,
                text: 'Company: ${person.company}',
              ),
            if (created != null)
              _Fact(
                icon: Icons.calendar_today_outlined,
                text: 'Created: ${formatFullDate(created)}',
              ),
            ?actions,
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ),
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

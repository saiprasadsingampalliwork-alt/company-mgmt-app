import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import '../widgets/connects_phone.dart';
import 'admin_record_forms.dart';

/// Eswari Capital loans. The book is already loaded, and filters stay on the device.
class AdminCapitalLoans extends StatefulWidget {
  const AdminCapitalLoans({
    super.key,
    required this.loans,
    this.people = const [],
  });

  final List<CapitalLoan> loans;
  final List<AdminPerson> people;

  @override
  State<AdminCapitalLoans> createState() => _AdminCapitalLoansState();
}

class _AdminCapitalLoansState extends State<AdminCapitalLoans> {
  final _search = TextEditingController();
  String _status = 'all';
  String _type = 'all';
  String _assignee = 'all';
  String _bank = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _type != 'all' ||
      _assignee != 'all' ||
      _bank != 'all';

  List<CapitalLoan> get _visible {
    final query = _search.text.trim().toLowerCase();
    return widget.loans.where((loan) {
      final named =
          query.isEmpty ||
          loan.name.toLowerCase().contains(query) ||
          loan.phone.toLowerCase().contains(query) ||
          loan.email.toLowerCase().contains(query) ||
          loan.address.toLowerCase().contains(query) ||
          loan.bank.toLowerCase().contains(query);
      final status = _status == 'all' || loan.status == _status;
      final type = _type == 'all' || loan.type == _type;
      final assignee =
          _assignee == 'all' ||
          (_assignee == 'unassigned' && loan.assignee.trim().isEmpty) ||
          loan.assigneeId?.toString() == _assignee;
      final bank = _bank == 'all' || loan.bank == _bank;
      return named && status && type && assignee && bank;
    }).toList();
  }

  List<({String id, String name})> get _assigneeChoices {
    final seen = <String>{};
    final choices = <({String id, String name})>[];
    for (final person in widget.people) {
      final id = person.recordId?.toString();
      if (id == null || person.name.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: person.name));
    }
    for (final loan in widget.loans) {
      final id = loan.assigneeId?.toString();
      if (id == null || loan.assignee.isEmpty || !seen.add(id)) continue;
      choices.add((id: id, name: loan.assignee));
    }
    choices.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return choices;
  }

  List<String> get _types {
    final types = widget.loans
        .map((loan) => loan.type)
        .where((type) => type.isNotEmpty)
        .toSet()
        .toList();
    types.sort(
      (a, b) =>
          _typeName(a).toLowerCase().compareTo(_typeName(b).toLowerCase()),
    );
    return types;
  }

  List<String> get _banks {
    final banks = widget.loans
        .map((loan) => loan.bank.trim())
        .where((bank) => bank.isNotEmpty)
        .toSet()
        .toList();
    banks.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return banks;
  }

  String _filterLabel() {
    return [
      _statusName(_status),
      _type == 'all' ? 'All types' : _typeName(_type),
      _assigneeName(_assignee),
      _bank == 'all' ? 'All banks' : _bank,
    ].join(' · ');
  }

  String _assigneeName(String id) {
    if (id == 'all') return 'All assignees';
    if (id == 'unassigned') return 'Unassigned';
    for (final person in _assigneeChoices) {
      if (person.id == id) return person.name;
    }
    return 'Assignee';
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<_LoanFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        status: _status,
        type: _type,
        assignee: _assignee,
        bank: _bank,
        types: _types,
        assignees: _assigneeChoices,
        banks: _banks,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _type = picked.type;
      _assignee = picked.assignee;
      _bank = picked.bank;
    });
  }

  Future<void> _openLoan(CapitalLoan loan) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.6,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return _LoanDetail(loan: loan, scrollController: scrollController);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final loans = _visible;
    final caption = loans.length == 1 ? '1 loan' : '${loans.length} loans';
    return AdminCreateFab(
      label: 'Add loan',
      onPressed: () => editCapitalLoan(context),
      importLabel: 'Import loans',
      onImport: () => importCapitalLoans(context),
      child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ConnectsSearchField(
                hint: 'Search by name or phone...',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ConnectsFilterBar(
                label: _filterLabel(),
                active: _filtered && _search.text.trim().isEmpty,
                onTap: _openFilters,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Loan List',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    caption,
                    style: TextStyle(fontSize: 13, color: colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
        if (loans.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Text(
                  widget.loans.isEmpty
                      ? 'No loans available'
                      : 'No loans found',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index.isOdd) return const SizedBox(height: 8);
                final loan = loans[index ~/ 2];
                return _LoanCard(
                  loan: loan,
                  onTap: () => _openLoan(loan),
                  actions: AdminWriteBar(
                    onEdit: () => editCapitalLoan(context, loan),
                    onDelete: () => deleteCapitalLoan(context, loan),
                  ),
                );
              }, childCount: loans.length * 2 - 1),
            ),
          ),
      ],
      ),
    );
  }
}

class _LoanFilter {
  const _LoanFilter({
    required this.status,
    required this.type,
    required this.assignee,
    required this.bank,
  });

  final String status;
  final String type;
  final String assignee;
  final String bank;
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.loan, required this.onTap, this.actions});

  final CapitalLoan loan;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(loan.status, colors);
    final amount = loan.amount == null ? '' : _rupee(loan.amount!);
    return ConnectsCard(
      onTap: onTap,
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  loan.name.isEmpty ? 'Unnamed loan' : loan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _Pill(label: loan.statusLabel, tone: tone),
            ],
          ),
          if (loan.phone.isNotEmpty) ...[
            const SizedBox(height: 2),
            ConnectsPhone(
              loan.phone,
              style: const TextStyle(fontSize: 13),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  loan.typeLabel.isEmpty ? 'Loan' : loan.typeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              if (amount.isNotEmpty)
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.success,
                  ),
                ),
            ],
          ),
          if (loan.bank.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              loan.bank,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            loan.assignee.trim().isEmpty
                ? 'Unassigned'
                : 'Assigned: ${loan.assignee}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _LoanDetail extends StatelessWidget {
  const _LoanDetail({required this.loan, required this.scrollController});

  final CapitalLoan loan;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(loan.status, colors);
    final emi = loan.monthlyEmi;
    return Material(
      color: colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  loan.name.isEmpty ? 'Unnamed loan' : loan.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          if (loan.phone.isNotEmpty)
            ConnectsPhone(
              loan.phone,
              style: const TextStyle(fontSize: 14),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill(label: loan.statusLabel, tone: tone),
              if (loan.typeName.isNotEmpty)
                _Pill(label: loan.typeName, tone: colors.primary),
            ],
          ),
          if (loan.email.isNotEmpty) _Fact('Email', loan.email),
          if (loan.address.isNotEmpty) _Fact('Address', loan.address),
          if (loan.amount != null)
            _Fact(
              'Loan amount',
              _rupee(loan.amount!),
              valueColor: colors.success,
            ),
          if (loan.tenureLabel.isNotEmpty) _Fact('Tenure', loan.tenureLabel),
          if (loan.interestLabel.isNotEmpty)
            _Fact('Interest rate', loan.interestLabel),
          if (loan.bank.isNotEmpty) _Fact('Bank', loan.bank),
          if (emi != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: colors.raised,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _EmiRow(
                    'Monthly EMI',
                    _rupee(emi, cents: true),
                    color: colors.primary,
                  ),
                  _EmiRow(
                    'Total payment',
                    _rupee(loan.totalPayment!, cents: true),
                  ),
                  _EmiRow(
                    'Total interest',
                    _rupee(loan.totalInterest!, cents: true),
                    color: colors.warning,
                  ),
                ],
              ),
            ),
          ],
          _Fact(
            'Assigned to',
            loan.assignee.trim().isEmpty ? 'Unassigned' : loan.assignee,
          ),
          if (loan.createdBy.isNotEmpty) _Fact('Created by', loan.createdBy),
          if (loan.createdAt != null)
            _Fact('Created', formatFullDate(loan.createdAt!.toLocal())),
          if (loan.updatedAt != null)
            _Fact('Last updated', formatFullDate(loan.updatedAt!.toLocal())),
          if (loan.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'NOTES',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(loan.notes, style: const TextStyle(fontSize: 14, height: 1.4)),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: colors.textMuted)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmiRow extends StatelessWidget {
  const _EmiRow(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color ?? colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.status,
    required this.type,
    required this.assignee,
    required this.bank,
    required this.types,
    required this.assignees,
    required this.banks,
  });

  final String status;
  final String type;
  final String assignee;
  final String bank;
  final List<String> types;
  final List<({String id, String name})> assignees;
  final List<String> banks;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _type = widget.type;
  late String _assignee = widget.assignee;
  late String _bank = widget.bank;

  @override
  Widget build(BuildContext context) {
    final selectedName = _assignee == 'all'
        ? 'All assignees'
        : _assignee == 'unassigned'
        ? 'Unassigned'
        : widget.assignees
                  .where((person) => person.id == _assignee)
                  .map((person) => person.name)
                  .firstOrNull ??
              'Assignee';
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(
        context,
        _LoanFilter(
          status: _status,
          type: _type,
          assignee: _assignee,
          bank: _bank,
        ),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('Inquiry', 'inquiry'),
            FilterOption('Documents Pending', 'documents_pending'),
            FilterOption('Under Review', 'under_review'),
            FilterOption('Approved', 'approved'),
            FilterOption('Disbursed', 'disbursed'),
            FilterOption('Rejected', 'rejected'),
            FilterOption('Closed', 'closed'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Type',
            value: _type == 'all' ? 'All types' : _typeName(_type),
            options: [
              'All types',
              for (final type in widget.types) _typeName(type),
            ],
            onChanged: (value) {
              setState(() {
                if (value == 'All types') {
                  _type = 'all';
                  return;
                }
                _type = widget.types.firstWhere(
                  (type) => _typeName(type) == value,
                  orElse: () => 'all',
                );
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Assignee',
            value: selectedName,
            options: [
              'All assignees',
              'Unassigned',
              for (final person in widget.assignees) person.name,
            ],
            onChanged: (value) {
              setState(() {
                if (value == 'All assignees') {
                  _assignee = 'all';
                } else if (value == 'Unassigned') {
                  _assignee = 'unassigned';
                } else {
                  _assignee = widget.assignees
                      .firstWhere((person) => person.name == value)
                      .id;
                }
              });
            },
          ),
        ),
        if (widget.banks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ConnectsSelectField(
              label: 'Bank',
              value: _bank == 'all' ? 'All banks' : _bank,
              options: ['All banks', ...widget.banks],
              onChanged: (value) {
                setState(() => _bank = value == 'All banks' ? 'all' : value);
              },
            ),
          ),
      ],
    );
  }
}

String _statusName(String status) {
  return const {
        'all': 'All status',
        'inquiry': 'Inquiry',
        'documents_pending': 'Documents Pending',
        'under_review': 'Under Review',
        'approved': 'Approved',
        'disbursed': 'Disbursed',
        'rejected': 'Rejected',
        'closed': 'Closed',
      }[status] ??
      'All status';
}

String _typeName(String type) {
  return const {
        'personal': 'Personal',
        'business': 'Business',
        'home': 'Home',
        'vehicle': 'Vehicle',
        'education': 'Education',
        'gold': 'Gold',
        'mortgage': 'Mortgage',
        'property': 'Property',
        'other': 'Other',
      }[type] ??
      type;
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'inquiry' => colors.primary,
    'documents_pending' => colors.caution,
    'under_review' => colors.accent,
    'approved' => colors.success,
    'disbursed' => colors.success,
    'rejected' => colors.danger,
    _ => colors.textSecondary,
  };
}

/// Indian grouping. [cents] keeps two decimals, then drops trailing zeros.
String _rupee(num value, {bool cents = false}) {
  var scaled = value.toDouble();
  if (cents) scaled = (scaled * 100).roundToDouble() / 100;
  final negative = scaled < 0;
  final absValue = scaled.abs();
  var whole = absValue.truncate();
  var fraction = ((absValue - whole) * 100).round();
  if (fraction == 100) {
    whole += 1;
    fraction = 0;
  }
  final digits = whole.toString();
  final grouped = StringBuffer();
  if (digits.length <= 3) {
    grouped.write(digits);
  } else {
    final head = digits.length - 3;
    final lead = head % 2;
    if (lead > 0) grouped.write(digits.substring(0, lead));
    for (var index = lead; index < head; index += 2) {
      if (grouped.isNotEmpty) grouped.write(',');
      grouped.write(digits.substring(index, index + 2));
    }
    if (grouped.isNotEmpty) grouped.write(',');
    grouped.write(digits.substring(head));
  }
  var text = grouped.toString();
  if (fraction > 0) {
    final decimals = fraction
        .toString()
        .padLeft(2, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    text = '$text.$decimals';
  }
  return '${negative ? '-' : ''}₹$text';
}

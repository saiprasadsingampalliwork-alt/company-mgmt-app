import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';

/// Eswari Capital calculators. The EMI figures follow the website formula.
class AdminCapitalTools extends StatefulWidget {
  const AdminCapitalTools({super.key});

  @override
  State<AdminCapitalTools> createState() => _AdminCapitalToolsState();
}

class _AdminCapitalToolsState extends State<AdminCapitalTools> {
  final _amount = TextEditingController(text: '500000');
  final _rate = TextEditingController(text: '10.5');
  final _tenure = TextEditingController(text: '60');
  var _compare = false;
  var _loanType = '';
  var _loadingRates = false;
  String? _rateError;
  List<CapitalBankRate> _rates = const [];

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _tenure.dispose();
    super.dispose();
  }

  Future<void> _loadRates() async {
    setState(() {
      _loadingRates = true;
      _rateError = null;
    });
    try {
      final rates = await AppScope.of(context).capitalBankRates(
        loanType: _loanType.isEmpty ? null : _loanType,
      );
      rates.sort((a, b) {
        final left = a.minRate ?? a.maxRate ?? double.infinity;
        final right = b.minRate ?? b.maxRate ?? double.infinity;
        final byRate = left.compareTo(right);
        if (byRate != 0) return byRate;
        return a.bank.compareTo(b.bank);
      });
      if (!mounted) return;
      setState(() {
        _rates = rates;
        _loadingRates = false;
      });
    } on AdminApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _rates = const [];
        _rateError = error.message;
        _loadingRates = false;
      });
    }
  }

  void _openCompare() {
    setState(() => _compare = true);
    _loadRates();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsPage(
      children: [
        Text(
          'Financial calculators and bank rate comparison tools',
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
        Row(
          children: [
            Expanded(
              child: _Tab(
                icon: Icons.calculate_outlined,
                label: 'EMI Calculator',
                selected: !_compare,
                onTap: () => setState(() => _compare = false),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Tab(
                icon: Icons.account_balance_outlined,
                label: 'Compare Bank Rates',
                selected: _compare,
                onTap: _openCompare,
              ),
            ),
          ],
        ),
        if (_compare) ..._ratesView(colors) else ..._calculator(colors),
      ],
    );
  }

  List<Widget> _calculator(ConnectsColors colors) {
    final quote = _quote(_amount.text, _rate.text, _tenure.text);
    return [
      ConnectsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ConnectsSoftIcon(
                  icon: Icons.calculate_outlined,
                  color: colors.primary,
                ),
                const SizedBox(width: 10),
                const Text(
                  'EMI Calculator',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ConnectsTextField(
              label: 'Loan Amount (₹)',
              controller: _amount,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ConnectsTextField(
              label: 'Interest Rate (% per annum)',
              controller: _rate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ConnectsTextField(
              label: 'Tenure (Months)',
              controller: _tenure,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      if (quote == null)
        ConnectsCard(
          child: Text(
            'Enter a loan amount, interest rate, and tenure.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        )
      else ...[
        _ResultCard(
          icon: Icons.currency_rupee,
          label: 'Monthly EMI',
          value: _rupee(quote.monthly),
          color: colors.primary,
        ),
        _ResultCard(
          icon: Icons.trending_up,
          label: 'Total Payment',
          value: _rupee(quote.total),
          color: colors.success,
        ),
        _ResultCard(
          icon: Icons.show_chart,
          label: 'Total Interest',
          value: _rupee(quote.interest),
          color: colors.warning,
        ),
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Breakdown',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              _Fact('Principal Amount:', _rupee(quote.principal)),
              _Fact('Interest Rate:', '${_trim(quote.rate)}% p.a.'),
              _Fact('Loan Tenure:', _tenureLabel(quote.months)),
              _Fact(
                'Interest Percentage:',
                '${quote.interestShare.toStringAsFixed(2)}%',
              ),
            ],
          ),
        ),
      ],
      ConnectsCard(
        color: colors.soften(colors.primary, 0.08),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConnectsIcon(Icons.description_outlined, color: colors.primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Document Checklist',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track required documents for each loan application. View document checklist in the loan details page.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ConnectsCard(
        color: colors.soften(colors.success, 0.1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConnectsIcon(Icons.account_tree_outlined, color: colors.success, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Approval Workflow',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Multi-stage approval process for loans. Track progress from initial review to disbursement.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _ratesView(ConnectsColors colors) {
    return [
      ConnectsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Loan type',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in _loanTypes)
                  ConnectsFilterChip(
                    label: option.$2,
                    selected: _loanType == option.$1,
                    onTap: () {
                      setState(() => _loanType = option.$1);
                      _loadRates();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
      if (_loadingRates)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        )
      else if (_rateError != null)
        ConnectsCard(
          child: Text(
            _rateError!,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.danger),
          ),
        )
      else if (_rates.isEmpty)
        ConnectsCard(
          child: Text(
            'No bank rates found',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        )
      else
        for (final rate in _rates) _BankCard(rate: rate),
    ];
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primary : colors.textSecondary;
    return Material(
      color: selected ? colors.soften(colors.primary, 0.1) : colors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConnectsIcon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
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

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      color: colors.soften(color, 0.12),
      shadow: false,
      child: Row(
        children: [
          ConnectsIcon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _BankCard extends StatelessWidget {
  const _BankCard({required this.rate});

  final CapitalBankRate rate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final span = _rateSpan(rate.minRate, rate.maxRate);
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rate.bank.isEmpty ? 'Bank' : rate.bank,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                span,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            rate.loanLabel,
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          if (rate.feePercent != null) ...[
            const SizedBox(height: 6),
            Text(
              'Processing fee ${_trim(rate.feePercent!)}%',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ],
          if (rate.minTenure != null || rate.maxTenure != null) ...[
            const SizedBox(height: 2),
            Text(
              'Tenure ${_tenureSpan(rate.minTenure, rate.maxTenure)}',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
          ],
          if (rate.features.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              rate.features,
              style: TextStyle(fontSize: 12, height: 1.4, color: colors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

const _loanTypes = [
  ('', 'All'),
  ('personal', 'Personal'),
  ('business', 'Business'),
  ('home', 'Home'),
  ('vehicle', 'Vehicle'),
  ('education', 'Education'),
  ('gold', 'Gold'),
  ('mortgage', 'Mortgage'),
];

class _Quote {
  const _Quote({
    required this.principal,
    required this.rate,
    required this.months,
    required this.monthly,
    required this.total,
    required this.interest,
    required this.interestShare,
  });

  final int principal;
  final double rate;
  final int months;
  final int monthly;
  final int total;
  final int interest;
  final double interestShare;
}

_Quote? _quote(String amountText, String rateText, String tenureText) {
  final principal = num.tryParse(amountText.trim());
  final rate = num.tryParse(rateText.trim());
  final months = int.tryParse(tenureText.trim());
  if (principal == null || rate == null || months == null) return null;
  if (principal <= 0 || rate < 0 || months <= 0) return null;
  final monthlyExact = _monthly(principal.toDouble(), rate.toDouble(), months);
  final total = (monthlyExact * months).round();
  final interest = total - principal.round();
  return _Quote(
    principal: principal.round(),
    rate: rate.toDouble(),
    months: months,
    monthly: monthlyExact.round(),
    total: total,
    interest: interest,
    interestShare: principal == 0 ? 0 : interest / principal * 100,
  );
}

double _monthly(double principal, double annualPercent, int months) {
  final monthlyRate = annualPercent / 12 / 100;
  if (monthlyRate == 0) return principal / months;
  final growth = math.pow(1 + monthlyRate, months).toDouble();
  return principal * monthlyRate * growth / (growth - 1);
}

String _tenureLabel(int months) {
  if (months % 12 != 0) return '$months months';
  final years = months ~/ 12;
  final unit = years == 1 ? 'year' : 'years';
  return '$months months ($years $unit)';
}

String _tenureSpan(int? min, int? max) {
  if (min != null && max != null && min != max) return '$min–$max months';
  final value = min ?? max;
  return value == null ? '' : '$value months';
}

String _rateSpan(double? min, double? max) {
  if (min != null && max != null && min != max) {
    return '${_trim(min)}–${_trim(max)}%';
  }
  final value = min ?? max;
  return value == null ? 'Rate unavailable' : '${_trim(value)}%';
}

String _trim(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

String _rupee(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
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
  return '${negative ? '-' : ''}₹$grouped';
}

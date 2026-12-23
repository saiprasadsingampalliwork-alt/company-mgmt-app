import 'package:flutter/material.dart';

import '../data/admin_api.dart';
import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import 'admin_record_forms.dart';

/// Global and per-company branding.
///
/// Colours and the app name save through `PUT /app-settings/update/`.
/// Logo and favicon stay as uploaded files.
class AdminBranding extends StatefulWidget {
  const AdminBranding({super.key, required this.companies, this.load});

  final List<AdminCompany> companies;
  final Future<AppBranding> Function()? load;

  @override
  State<AdminBranding> createState() => _AdminBrandingState();
}

class _AdminBrandingState extends State<AdminBranding> {
  static const _tabs = ['Global Branding', 'Company Branding'];

  String _tab = _tabs.first;
  AppBranding? _branding;
  bool _loading = true;
  String? _error;
  int? _companyId;
  int _ticket = 0;

  @override
  void initState() {
    super.initState();
    if (widget.companies.isNotEmpty) {
      _companyId = widget.companies.first.id;
    }
    _load();
  }

  Future<void> _load() async {
    final load = widget.load;
    final ticket = ++_ticket;
    if (load == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final branding = await load();
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _branding = branding;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || ticket != _ticket) return;
      setState(() {
        _error = shownError(error, 'Could not load branding.');
        _loading = false;
      });
    }
  }

  AdminCompany? get _company {
    for (final company in widget.companies) {
      if (company.id == _companyId) return company;
    }
    return widget.companies.isEmpty ? null : widget.companies.first;
  }

  @override
  Widget build(BuildContext context) {
    return ConnectsPage(
      children: [
        ConnectsGrid(
          gap: 8,
          children: [
            for (final tab in _tabs)
              _Tab(
                label: tab,
                selected: tab == _tab,
                onTap: () => setState(() => _tab = tab),
              ),
          ],
        ),
        if (_tab == _tabs.first)
          ..._global(context)
        else
          ..._companies(context),
      ],
    );
  }

  List<Widget> _global(BuildContext context) {
    final colors = context.colors;
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Loading branding...', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      ];
    }
    if (_error != null) {
      return [
        ConnectsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _error!,
                style: TextStyle(fontSize: 13, color: colors.danger),
              ),
              const SizedBox(height: 8),
              ConnectsButton(label: 'Retry', expand: false, onPressed: _load),
            ],
          ),
        ),
      ];
    }
    final branding = _branding;
    if (branding == null) {
      return [
        ConnectsCard(
          child: Text(
            'No branding saved yet',
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        ),
      ];
    }
    return [
      _Identity(branding: branding),
      _Palette(branding: branding),
      if (branding.customCss.trim().isNotEmpty) _Css(css: branding.customCss),
      if (adminCanWrite(context)) ...[
        ConnectsButton(
          label: 'Edit branding',
          onPressed: () async {
            await editBranding(context, branding);
            if (mounted) _load();
          },
        ),
        const SizedBox(height: 8),
        ConnectsButton(
          label: 'Reset branding',
          primary: false,
          onPressed: () async {
            await resetBranding(context);
            if (mounted) _load();
          },
        ),
      ],
    ];
  }

  List<Widget> _companies(BuildContext context) {
    final colors = context.colors;
    if (widget.companies.isEmpty) {
      return [
        ConnectsCard(
          child: Text(
            'No companies found.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
        ),
      ];
    }
    final selected = _company;
    return [
      for (final company in widget.companies)
        _CompanyChoice(
          company: company,
          selected: company.id == selected?.id,
          onTap: () => setState(() => _companyId = company.id),
        ),
      if (selected != null) _CompanyBrand(company: selected),
    ];
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.soften(colors.primary) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? colors.primary : colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  color: selected ? colors.primaryText : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.branding});

  final AppBranding branding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = branding.name.isEmpty ? 'Not set' : branding.name;
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'App Identity',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            'Application Name',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          _ImageRow(label: 'Logo', url: branding.logoUrl, size: 64),
          const SizedBox(height: 14),
          _ImageRow(label: 'Favicon', url: branding.faviconUrl, size: 48),
        ],
      ),
    );
  }
}

class _Palette extends StatelessWidget {
  const _Palette({required this.branding});

  final AppBranding branding;

  @override
  Widget build(BuildContext context) {
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Color Palette',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _Swatch(label: 'Primary Color', value: branding.primary),
          const SizedBox(height: 10),
          _Swatch(label: 'Accent Color', value: branding.accent),
          const SizedBox(height: 10),
          _Swatch(label: 'Sidebar Color', value: branding.sidebar),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = AppBranding.colorOf(value);
    final shown = AppBranding.labelOf(value);
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color ?? colors.raised,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: colors.textSecondary),
              ),
              Text(
                shown.isEmpty ? 'Not set' : shown,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Css extends StatelessWidget {
  const _Css({required this.css});

  final String css;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Custom CSS',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.raised,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                css.trim(),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageRow extends StatelessWidget {
  const _ImageRow({
    required this.label,
    required this.url,
    required this.size,
  });

  final String label;
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: colors.raised,
            child: SizedBox(
              width: size,
              height: size,
              child: url.isEmpty
                  ? ConnectsIcon(
                      Icons.image_outlined,
                      color: colors.textMuted,
                      size: size * 0.4,
                    )
                  : Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) => ConnectsIcon(
                        Icons.image_outlined,
                        color: colors.textMuted,
                        size: size * 0.4,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _CompanyChoice extends StatelessWidget {
  const _CompanyChoice({
    required this.company,
    required this.selected,
    required this.onTap,
  });

  final AdminCompany company;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? colors.primary : colors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Mark(url: company.logoUrl, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      company.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (company.code.isNotEmpty)
                      Text(
                        company.code,
                        style: TextStyle(fontSize: 12, color: colors.textMuted),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompanyBrand extends StatelessWidget {
  const _CompanyBrand({required this.company});

  final AdminCompany company;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = company.name;
    return ConnectsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    if (company.code.isNotEmpty)
                      Text(
                        'Code: ${company.code}',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              ConnectsStatusChip(
                label: company.active ? 'Active' : 'Inactive',
                color: company.active ? colors.success : colors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Company Logo',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 8),
          _Mark(url: company.logoUrl, size: 72),
          const SizedBox(height: 8),
          Text(
            'This logo will be displayed to $name employees and managers in the sidebar and as favicon.',
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soften(colors.primary),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How it works',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final line in [
                    'Employees and managers of $name will see this logo in the sidebar',
                    'The company name "$name" will appear as the app title',
                    'The browser tab will show "$name" as the page title',
                    'The company logo will be used as the favicon (browser tab icon)',
                    'Admin and HR users will continue to see the global branding',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $line',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: colors.primaryText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.url, required this.size});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: colors.raised,
        child: SizedBox(
          width: size,
          height: size,
          child: url.isEmpty
              ? ConnectsIcon(
                  Icons.apartment_outlined,
                  size: size * 0.4,
                  color: colors.textMuted,
                )
              : Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => ConnectsIcon(
                    Icons.apartment_outlined,
                    size: size * 0.4,
                    color: colors.textMuted,
                  ),
                ),
        ),
      ),
    );
  }
}

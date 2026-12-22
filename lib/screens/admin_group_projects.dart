import 'package:flutter/material.dart';

import '../models/admin_snapshot.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';
import 'admin_record_forms.dart';

/// Eswari Group projects. The book is already on the device, so filters stay here.
class AdminGroupProjects extends StatefulWidget {
  const AdminGroupProjects({super.key, required this.projects});

  final List<GroupProject> projects;

  @override
  State<AdminGroupProjects> createState() => _AdminGroupProjectsState();
}

class _AdminGroupProjectsState extends State<AdminGroupProjects> {
  final _search = TextEditingController();
  String _status = 'all';
  String _type = 'all';
  String _location = 'all';

  static const _locations = [
    'Vizag',
    'Gajuwaka',
    'Kakinada',
    'Rajamundry',
    'Vijayawada',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _search.text.trim().isNotEmpty ||
      _status != 'all' ||
      _type != 'all' ||
      _location != 'all';

  List<GroupProject> get _visible {
    final query = _search.text.trim().toLowerCase();
    final city = _location.toLowerCase();
    return widget.projects.where((project) {
      final named =
          query.isEmpty ||
          project.name.toLowerCase().contains(query) ||
          project.location.toLowerCase().contains(query);
      final status = _status == 'all' || project.status == _status;
      final type = _type == 'all' || project.type == _type;
      final location =
          _location == 'all' || project.location.toLowerCase().contains(city);
      return named && status && type && location;
    }).toList();
  }

  String _filterLabel() {
    return [
      _statusName(_status),
      _typeName(_type),
      _location == 'all' ? 'All locations' : _location,
    ].join(' · ');
  }

  Future<void> _openFilters() async {
    final picked = await showModalBottomSheet<_ProjectFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => _FilterSheet(
        status: _status,
        type: _type,
        location: _location,
        locations: _locations,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _status = picked.status;
      _type = picked.type;
      _location = picked.location;
    });
  }

  Future<void> _openProject(GroupProject project) {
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
            return _ProjectDetail(
              project: project,
              scrollController: scrollController,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final projects = _visible;
    final caption = projects.length == 1
        ? '1 project'
        : '${projects.length} projects';
    final admin = adminCanWrite(context);
    return AdminCreateFab(
      label: 'Add project',
      forManager: true,
      onPressed: () => editProject(context),
      child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              ConnectsSearchField(
                hint: 'Search projects...',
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
                      'Project List',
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
        if (projects.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            sliver: SliverToBoxAdapter(
              child: ConnectsCard(
                child: Text(
                  widget.projects.isEmpty
                      ? 'No projects available'
                      : 'No projects found',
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
                final project = projects[index ~/ 2];
                return _ProjectCard(
                  project: project,
                  onTap: () => _openProject(project),
                  actions: AdminWriteBar(
                    forManager: true,
                    onEdit: () => editProject(context, project),
                    onDelete: admin ? () => deleteProject(context, project) : null,
                  ),
                );
              }, childCount: projects.length * 2 - 1),
            ),
          ),
      ],
      ),
    );
  }
}

class _ProjectFilter {
  const _ProjectFilter({
    required this.status,
    required this.type,
    required this.location,
  });

  final String status;
  final String type;
  final String location;
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.onTap,
    this.actions,
  });

  final GroupProject project;
  final VoidCallback onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(project.status, colors);
    final photo = project.coverUrl;
    return ConnectsCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      actions: actions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (photo != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 148,
                width: double.infinity,
                child: Image.network(
                  photo,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                      const _PhotoFallback(),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        project.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (project.statusLabel.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _Pill(label: project.statusLabel, tone: tone),
                    ],
                  ],
                ),
                if (project.location.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    project.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        project.typeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      project.priceLabel,
                      style: TextStyle(fontSize: 12, color: colors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Launch ${_monthYear(project.launchDate)} · Possession ${_monthYear(project.possessionDate)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectDetail extends StatelessWidget {
  const _ProjectDetail({required this.project, required this.scrollController});

  final GroupProject project;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = _statusTone(project.status, colors);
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
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          _Gallery(
            photos: project.photos,
            status: project.statusLabel,
            tone: tone,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project.name,
                  style: const TextStyle(
                    fontSize: 20,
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
          if (project.location.isNotEmpty)
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    project.location,
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.apartment_outlined, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  project.typeLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                project.priceLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (project.description.isNotEmpty) ...[
            const _Section('Description'),
            Text(
              project.description,
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
          ],
          if (project.towerDetails.isNotEmpty) ...[
            const _Section('Tower details'),
            _Note(project.towerDetails, icon: Icons.domain_outlined),
          ],
          if (project.landmarks.isNotEmpty) ...[
            const _Section('Nearby landmarks'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final landmark in project.landmarks) _Amenity(landmark),
              ],
            ),
          ],
          if (project.amenities.isNotEmpty) ...[
            const _Section('Amenities'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final amenity in project.amenities) _Amenity(amenity),
              ],
            ),
          ],
          const _Section('Timeline'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _When(
                  label: 'Launch',
                  value: _monthYear(project.launchDate),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _When(
                  label: 'Possession',
                  value: _monthYear(project.possessionDate),
                ),
              ),
            ],
          ),
          if (project.availability.isNotEmpty) ...[
            const _Section('Flat availability'),
            const SizedBox(height: 8),
            _Note(project.availability),
          ],
        ],
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.photos,
    required this.status,
    required this.tone,
  });

  final List<String> photos;
  final String status;
  final Color tone;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  void _step(int delta) {
    final count = widget.photos.length;
    if (count < 2) return;
    setState(() => _index = (_index + delta + count) % count);
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final url = photos.isEmpty ? null : photos[_index % photos.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 196,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url == null)
              const _PhotoFallback()
            else
              Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const _PhotoFallback(),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0x73000000)],
                  stops: [0.5, 1],
                ),
              ),
            ),
            if (widget.status.isNotEmpty)
              Positioned(
                top: 10,
                right: 10,
                child: _Pill(
                  label: widget.status,
                  tone: widget.tone,
                  solid: true,
                ),
              ),
            if (photos.length > 1) ...[
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _GalleryButton(
                    icon: Icons.chevron_left,
                    tooltip: 'Previous photo',
                    onTap: () => _step(-1),
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _GalleryButton(
                    icon: Icons.chevron_right,
                    tooltip: 'Next photo',
                    onTap: () => _step(1),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < photos.length; i++)
                      Container(
                        width: i == _index ? 14 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _index
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GalleryButton extends StatelessWidget {
  const _GalleryButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Colors.black.withValues(alpha: 0.45),
        foregroundColor: Colors.white,
        minimumSize: const Size(32, 32),
        fixedSize: const Size(32, 32),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon, size: 18),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 2),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w700,
          color: colors.textMuted,
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Amenity extends StatelessWidget {
  const _Amenity(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _When extends StatelessWidget {
  const _When({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 15,
              color: colors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: colors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.border.withValues(alpha: 0.45),
      child: Icon(Icons.apartment, size: 40, color: colors.textMuted),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.tone, this.solid = false});

  final String label;
  final Color tone;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final onSolid =
        ThemeData.estimateBrightnessForColor(tone) == Brightness.dark
        ? Colors.white
        : const Color(0xFF1B2B23);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: solid ? tone : tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: solid ? tone : tone.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: solid ? onSolid : tone,
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.status,
    required this.type,
    required this.location,
    required this.locations,
  });

  final String status;
  final String type;
  final String location;
  final List<String> locations;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _status = widget.status;
  late String _type = widget.type;
  late String _location = widget.location;

  @override
  Widget build(BuildContext context) {
    return ConnectsFilterSheet(
      onApply: () => Navigator.pop(
        context,
        _ProjectFilter(status: _status, type: _type, location: _location),
      ),
      children: [
        ConnectsChoiceGroup(
          label: 'Status',
          selected: _status,
          options: const [
            FilterOption('All status', 'all'),
            FilterOption('Pre Launch', 'pre_launch'),
            FilterOption('Launch', 'launch'),
            FilterOption('Under Construction', 'under_construction'),
            FilterOption('Mid Stage', 'mid_stage'),
            FilterOption('Ready to Move', 'ready_to_go'),
          ],
          onChanged: (value) => setState(() => _status = value),
        ),
        ConnectsChoiceGroup(
          label: 'Type',
          selected: _type,
          options: const [
            FilterOption('All types', 'all'),
            FilterOption('Apartment', 'apartment'),
            FilterOption('Villa', 'villa'),
            FilterOption('Plots', 'plots'),
          ],
          onChanged: (value) => setState(() => _type = value),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ConnectsSelectField(
            label: 'Location',
            value: _location == 'all' ? 'All locations' : _location,
            options: ['All locations', ...widget.locations],
            onChanged: (value) {
              setState(() {
                _location = value == 'All locations' ? 'all' : value;
              });
            },
          ),
        ),
      ],
    );
  }
}

String _statusName(String id) {
  return switch (id) {
    'pre_launch' => 'Pre Launch',
    'launch' => 'Launch',
    'under_construction' => 'Under Construction',
    'mid_stage' => 'Mid Stage',
    'ready_to_go' => 'Ready to Move',
    _ => 'All status',
  };
}

String _typeName(String id) {
  return switch (id) {
    'apartment' => 'Apartment',
    'villa' => 'Villa',
    'plots' => 'Plots',
    _ => 'All types',
  };
}

Color _statusTone(String status, ConnectsColors colors) {
  return switch (status) {
    'pre_launch' => colors.primary,
    'launch' => colors.success,
    'under_construction' => colors.caution,
    'mid_stage' => colors.accent,
    'ready_to_go' => colors.success,
    _ => colors.textSecondary,
  };
}

String _monthYear(DateTime? day) {
  if (day == null) return '-';
  final local = day.toLocal();
  return '${monthShort[local.month - 1]} ${local.year}';
}

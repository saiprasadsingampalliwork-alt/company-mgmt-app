import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import '../utils/format.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _search = TextEditingController();
  String _status = 'All Status';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final openId = model.openProjectId;
    if (openId != null) return _ProjectDetail(projectId: openId);
    return _buildList(model);
  }

  Widget _buildList(AppModel model) {
    final colors = context.colors;
    final projects = model.projects.where((project) {
      final statusOk = _status == 'All Status' || project.status == _status;
      return statusOk &&
          matchesQuery(_search.text, [
            project.name,
            project.location,
            project.type,
            project.status,
            ...project.amenities,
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
                hint: 'Search projects',
                controller: _search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: ConnectsSelectField(
                value: _status,
                options: const ['All Status', ...kProjectStatuses],
                onChanged: (value) => setState(() => _status = value),
              ),
            ),
          ],
        ),
        if (projects.isEmpty)
          ConnectsCard(
            child: Text(
              'No projects match this search.',
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          )
        else
          for (final project in projects)
            _ProjectCard(
              project: project,
              onTap: () => model.showProject(project.id),
            ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, required this.onTap});

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: SizedBox(
              height: 148,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ProjectCover(seed: project.name, url: project.coverUrl),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _StatusPill(status: project.status),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ConnectsIcon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        project.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _TypePriceLine(
                  type: project.type,
                  price: formatPriceRange(project.minPrice, project.maxPrice),
                  typeStyle: TextStyle(
                    fontSize: 12,
                    color: colors.textSecondary,
                  ),
                  priceStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  iconColor: colors.textMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectDetail extends StatefulWidget {
  const _ProjectDetail({required this.projectId});

  final String projectId;

  @override
  State<_ProjectDetail> createState() => _ProjectDetailState();
}

class _ProjectDetailState extends State<_ProjectDetail> {
  int _slide = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final model = AppScope.of(context);
    final project = model.projects.cast<Project?>().firstWhere(
      (item) => item!.id == widget.projectId,
      orElse: () => null,
    );
    if (project == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('This project is no longer available.'),
            TextButton(
              onPressed: () => model.showProject(null),
              child: const Text('Back to projects'),
            ),
          ],
        ),
      );
    }

    final hasPhoto = project.coverUrl != null && project.coverUrl!.isNotEmpty;
    final slides = hasPhoto ? 1 : project.galleryCount.clamp(1, 4);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
          child: Row(
            children: [
              ConnectsIcon(Icons.apartment_outlined, size: 18, color: colors.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Project Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => model.showProject(null),
                icon: const ConnectsIcon(Icons.close, size: 20),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ProjectCover(
                        seed: project.name,
                        variant: _slide,
                        url: hasPhoto ? project.coverUrl : null,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0x99000000)],
                            stops: [0.45, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: _StatusPill(status: project.status),
                      ),
                      if (slides > 1) ...[
                        Positioned(
                          left: 8,
                          top: 0,
                          bottom: 0,
                          child: _CoverArrow(
                            center: true,
                            icon: Icons.chevron_left,
                            tooltip: 'Previous photo',
                            onPressed: () => setState(() {
                              _slide = (_slide - 1 + slides) % slides;
                            }),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 0,
                          bottom: 0,
                          child: _CoverArrow(
                            center: true,
                            icon: Icons.chevron_right,
                            tooltip: 'Next photo',
                            onPressed: () => setState(() {
                              _slide = (_slide + 1) % slides;
                            }),
                          ),
                        ),
                      ],
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.name.toUpperCase(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const ConnectsIcon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    project.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 10,
                        top: 10,
                        child: _CoverArrow(
                          icon: Icons.zoom_out_map,
                          tooltip: 'Zoom',
                          onPressed: () => _zoom(context, project, hasPhoto),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _TypePriceLine(
                type: project.type,
                price: formatPriceRange(project.minPrice, project.maxPrice),
                typeStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                priceStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
                iconColor: colors.textSecondary,
              ),
              const SizedBox(height: 16),
              _DetailBlock(
                icon: Icons.notes_outlined,
                title: 'Description',
                child: Text(
                  project.description.isEmpty
                      ? 'No description yet.'
                      : project.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              _DetailBlock(
                icon: Icons.domain_outlined,
                title: 'Tower Details',
                child: Text(
                  project.towerDetails.isEmpty
                      ? 'Not added.'
                      : project.towerDetails,
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
              ),
              if (project.amenities.isNotEmpty)
                _DetailBlock(
                  icon: Icons.home_outlined,
                  title: 'Amenities',
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final amenity in project.amenities)
                        ConnectsStatusChip(
                          label: amenity,
                          color: colors.textSecondary,
                        ),
                    ],
                  ),
                ),
              _DetailBlock(
                icon: Icons.event_outlined,
                title: 'Dates',
                child: Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    _DateFact(label: 'Launch', date: project.launchDate),
                    if (project.possessionDate != null)
                      _DateFact(
                        label: 'Possession',
                        date: project.possessionDate!,
                      ),
                  ],
                ),
              ),
              if (project.flatAvailability.isNotEmpty)
                _DetailBlock(
                  icon: Icons.meeting_room_outlined,
                  title: 'Flat Availability',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.raised,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        project.flatAvailability,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              if (project.landmarks.isNotEmpty)
                _DetailBlock(
                  icon: Icons.place_outlined,
                  title: 'Nearby Landmarks',
                  child: Text(
                    project.landmarks.join(' · '),
                    style: TextStyle(fontSize: 13, color: colors.textSecondary),
                  ),
                ),
              if (project.blueprintUrl != null &&
                  project.blueprintUrl!.isNotEmpty)
                _DetailBlock(
                  icon: Icons.architecture_outlined,
                  title: 'Blueprint',
                  child: ConnectsButton(
                    label: 'View blueprint',
                    icon: Icons.open_in_new,
                    primary: false,
                    expand: false,
                    onPressed: () => _showImage(context, project.blueprintUrl!),
                  ),
                ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: _TypePriceLine(
              type: project.type,
              price: formatPriceRange(project.minPrice, project.maxPrice),
              typeStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              priceStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              iconColor: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  void _zoom(BuildContext context, Project project, bool hasPhoto) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: _dialogImageHeight(context),
              child: ProjectCover(
                seed: project.name,
                variant: _slide,
                url: hasPhoto ? project.coverUrl : null,
              ),
            ),
          ),
        );
      },
    );
  }

  void _showImage(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: _dialogImageHeight(context),
              child: ProjectCover(seed: url, url: url),
            ),
          ),
        );
      },
    );
  }
}

double _dialogImageHeight(BuildContext context) {
  return math.min(360, math.max(120, MediaQuery.sizeOf(context).height - 80));
}

class _TypePriceLine extends StatelessWidget {
  const _TypePriceLine({
    required this.type,
    required this.price,
    required this.typeStyle,
    required this.priceStyle,
    required this.iconColor,
  });

  final String type;
  final String price;
  final TextStyle typeStyle;
  final TextStyle priceStyle;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          children: [
            ConnectsIcon(Icons.apartment_outlined, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                type,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typeStyle,
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.62,
              ),
              child: Text(
                price,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: priceStyle,
              ),
            ),
          ],
        );
      },
    );
  }
}

class ProjectCover extends StatelessWidget {
  const ProjectCover({
    super.key,
    required this.seed,
    this.variant = 0,
    this.url,
    this.height,
  });

  final String seed;
  final int variant;
  final String? url;
  final double? height;

  static const _palettes = <List<Color>>[
    [Color(0xFF8FB4D4), Color(0xFF1E3A5F)],
    [Color(0xFFE4C9A4), Color(0xFF7A5436)],
    [Color(0xFFA9C7B4), Color(0xFF1F4A42)],
    [Color(0xFFD2C3E4), Color(0xFF463864)],
    [Color(0xFFF0C2AE), Color(0xFF8A4638)],
    [Color(0xFFC5D0D8), Color(0xFF3A4854)],
  ];

  @override
  Widget build(BuildContext context) {
    final photo = url;
    final child = photo != null && photo.isNotEmpty
        ? Image.network(
            photo,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _art(),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return _art();
            },
          )
        : _art();
    if (height == null) return child;
    return SizedBox(height: height, width: double.infinity, child: child);
  }

  Widget _art() {
    final index = (seed.hashCode.abs() + variant) % _palettes.length;
    final colors = _palettes[index];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: const Center(
        child: ConnectsIcon(Icons.apartment, size: 46, color: Color(0xCCFFFFFF)),
      ),
    );
  }
}

class AddProjectForm extends StatefulWidget {
  const AddProjectForm({super.key});

  @override
  State<AddProjectForm> createState() => _AddProjectFormState();
}

class _AddProjectFormState extends State<AddProjectForm> {
  final _name = TextEditingController();
  final _location = TextEditingController();
  final _towers = TextEditingController();
  final _min = TextEditingController();
  final _max = TextEditingController();
  final _description = TextEditingController();
  final _availability = TextEditingController();
  String _type = 'Apartment';
  String _status = 'Pre-Launch';
  DateTime? _launch;
  DateTime? _possession;
  String? _coverUrl;
  String? _blueprintUrl;
  final _amenities = <String>[];
  final _landmarks = <String>[];

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _towers.dispose();
    _min.dispose();
    _max.dispose();
    _description.dispose();
    _availability.dispose();
    super.dispose();
  }

  bool get _priceOrder {
    final min = parseRupees(_min.text);
    final max = parseRupees(_max.text);
    if (min == null || max == null) return true;
    return max >= min;
  }

  bool get _valid {
    final min = parseRupees(_min.text);
    final max = parseRupees(_max.text);
    return _name.text.trim().isNotEmpty &&
        _location.text.trim().isNotEmpty &&
        min != null &&
        max != null &&
        max >= min &&
        _launch != null;
  }

  void _create() {
    final model = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    model.addProject(
      Project(
        id: model.nextId('project'),
        name: _name.text.trim(),
        location: _location.text.trim(),
        type: _type,
        status: _status,
        towerDetails: _towers.text.trim(),
        minPrice: parseRupees(_min.text)!,
        maxPrice: parseRupees(_max.text)!,
        launchDate: _launch!,
        possessionDate: _possession,
        description: _description.text.trim(),
        flatAvailability: _availability.text.trim(),
        amenities: List<String>.from(_amenities),
        landmarks: List<String>.from(_landmarks),
        coverUrl: _coverUrl,
        blueprintUrl: _blueprintUrl,
      ),
    );
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Project added')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConnectsSheetFrame(
      title: 'Add New Project',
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
              label: 'Add Project',
              onPressed: _valid ? _create : null,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a new real estate project',
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
          const SizedBox(height: 14),
          _ImagePicker(
            label: 'Cover image',
            hint: 'Main project image for display',
            url: _coverUrl,
            onUrl: (value) => setState(() => _coverUrl = value),
          ),
          const SizedBox(height: 12),
          _ImagePicker(
            label: 'Blueprint image',
            hint: 'Architectural plan or sales layout',
            url: _blueprintUrl,
            onUrl: (value) => setState(() => _blueprintUrl = value),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Project Name',
            hint: 'e.g., Skyline Towers',
            controller: _name,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Location',
            hint: 'e.g., Downtown Financial District',
            controller: _location,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Property Type',
            value: _type,
            options: kProjectTypes,
            onChanged: (value) => setState(() => _type = value),
          ),
          const SizedBox(height: 12),
          ConnectsSelectField(
            label: 'Status',
            value: _status,
            options: kProjectStatuses,
            onChanged: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Tower / Building Details',
            hint: 'e.g., 3 towers, 45 floors each',
            controller: _towers,
            optional: true,
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Minimum Price (₹)',
            hint: 'e.g., 4500000',
            controller: _min,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Maximum Price (₹)',
            hint: 'e.g., 12000000',
            controller: _max,
            keyboardType: TextInputType.number,
            error: _priceOrder
                ? null
                : 'Maximum should be at least the minimum.',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'Launch Date',
            value: _launch,
            placeholder: 'dd/mm/yyyy',
            onChanged: (value) => setState(() => _launch = value),
          ),
          const SizedBox(height: 12),
          ConnectsDateField(
            label: 'Possession Date',
            value: _possession,
            placeholder: 'dd/mm/yyyy',
            onChanged: (value) => setState(() => _possession = value),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Description',
            hint: 'Describe the project features, highlights.',
            controller: _description,
            maxLines: 4,
            optional: true,
          ),
          const SizedBox(height: 12),
          _TagField(
            label: 'Amenities',
            hint: 'Add amenity (e.g., Swimming Pool)',
            values: _amenities,
            onChanged: (values) => setState(() {
              _amenities
                ..clear()
                ..addAll(values);
            }),
          ),
          const SizedBox(height: 12),
          _TagField(
            label: 'Nearby Landmarks',
            hint: 'Add landmark (e.g., Central Mall)',
            values: _landmarks,
            onChanged: (values) => setState(() {
              _landmarks
                ..clear()
                ..addAll(values);
            }),
          ),
          const SizedBox(height: 12),
          ConnectsTextField(
            label: 'Flat Availability',
            hint: 'e.g., Floor 1 east 2BHK available',
            controller: _availability,
            maxLines: 3,
            optional: true,
          ),
        ],
      ),
    );
  }
}

class _ImagePicker extends StatefulWidget {
  const _ImagePicker({
    required this.label,
    required this.hint,
    required this.url,
    required this.onUrl,
  });

  final String label;
  final String hint;
  final String? url;
  final ValueChanged<String?> onUrl;

  @override
  State<_ImagePicker> createState() => _ImagePickerState();
}

class _ImagePickerState extends State<_ImagePicker> {
  final _input = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final url = _input.text.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      setState(() => _error = 'Enter a URL that starts with http.');
      return;
    }
    setState(() => _error = null);
    widget.onUrl(url);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          widget.hint,
          style: TextStyle(fontSize: 11, color: colors.textMuted),
        ),
        const SizedBox(height: 8),
        ConnectsButton(
          label: 'Upload file',
          icon: Icons.upload_outlined,
          primary: false,
          onPressed: () => showConnectsMessage(
            context,
            'Upload from the device is not part of this prototype. Paste an image URL instead.',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ConnectsTextField(
                hint: 'https://example.com/image.jpg',
                controller: _input,
                error: _error,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
            ),
            const SizedBox(width: 8),
            ConnectsButton(label: 'Add URL', expand: false, onPressed: _add),
          ],
        ),
        if (widget.url != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              ConnectsIcon(Icons.link, size: 14, color: colors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.url!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              IconButton(
                tooltip: 'Remove image',
                onPressed: () => widget.onUrl(null),
                icon: ConnectsIcon(Icons.close, size: 16, color: colors.textMuted),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TagField extends StatefulWidget {
  const _TagField({
    required this.label,
    required this.hint,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_TagField> createState() => _TagFieldState();
}

class _TagFieldState extends State<_TagField> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final value = _input.text.trim();
    if (value.isEmpty || widget.values.contains(value)) return;
    widget.onChanged([...widget.values, value]);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: ConnectsTextField(
                hint: widget.hint,
                controller: _input,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Add',
              onPressed: _input.text.trim().isEmpty ? null : _add,
              icon: const ConnectsIcon(Icons.add, size: 18),
            ),
          ],
        ),
        if (widget.values.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final value in widget.values)
                InputChip(
                  label: Text(value, style: const TextStyle(fontSize: 12)),
                  onDeleted: () => widget.onChanged(
                    widget.values.where((item) => item != value).toList(),
                  ),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: colors.soften(colors.primary, 0.12),
                  side: BorderSide.none,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (status) {
      'Ready To Go' => colors.success,
      'Ongoing' => colors.primaryText,
      'Upcoming' => colors.caution,
      _ => colors.accent,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: ConnectsStatusChip(label: status, color: color),
      ),
    );
  }
}

class _CoverArrow extends StatelessWidget {
  const _CoverArrow({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.center = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.white.withValues(alpha: 0.88),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: ConnectsIcon(icon, size: 18, color: const Color(0xFF1B2B23)),
      ),
    );
    if (!center) return button;
    return Center(child: button);
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ConnectsIcon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _DateFact extends StatelessWidget {
  const _DateFact({required this.label, required this.date});

  final String label;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConnectsIcon(Icons.calendar_today_outlined, size: 14, color: colors.textMuted),
        const SizedBox(width: 6),
        Text(
          '$label: ${formatMonthYear(date)}',
          style: TextStyle(fontSize: 13, color: colors.textSecondary),
        ),
      ],
    );
  }
}

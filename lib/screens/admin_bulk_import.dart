import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/bulk_import.dart';
import '../state/app_model.dart';
import '../theme/connects_theme.dart';
import 'admin_editor.dart';

/// Rewrites rows just before sending. Returns the rows and lines to show with the result.
typedef ImportRowLinker =
    Future<(List<Map<String, dynamic>>, List<String>)> Function(
      List<Map<String, dynamic>> rows,
      List<int> lines,
    );

/// Opens the spreadsheet import for [spec].
/// [rowDefaults] is merged into every JSON row; [formFields] go with an uploaded file.
/// [rowPath] creates rows one POST at a time there instead of using the bulk endpoint.
Future<void> showBulkImport(
  BuildContext context,
  ImportSpec spec, {
  Map<String, dynamic> rowDefaults = const {},
  Map<String, String> formFields = const {},
  Map<String, Map<String, int>> lookups = const {},
  String? rowPath,
  ImportRowLinker? linkRows,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (context) => _BulkImportSheet(
      spec: spec,
      rowDefaults: rowDefaults,
      formFields: formFields,
      lookups: lookups,
      rowPath: rowPath,
      linkRows: linkRows,
    ),
  );
}

class _BulkImportSheet extends StatefulWidget {
  const _BulkImportSheet({
    required this.spec,
    required this.rowDefaults,
    required this.formFields,
    required this.lookups,
    this.rowPath,
    this.linkRows,
  });

  final ImportSpec spec;
  final Map<String, dynamic> rowDefaults;
  final Map<String, String> formFields;
  final Map<String, Map<String, int>> lookups;
  final String? rowPath;
  final ImportRowLinker? linkRows;

  @override
  State<_BulkImportSheet> createState() => _BulkImportSheetState();
}

class _BulkImportSheetState extends State<_BulkImportSheet> {
  String? _filename;
  List<int>? _bytes;
  ImportPreview? _preview;
  ImportOutcome? _outcome;
  String? _error;
  var _busy = false;

  ImportSpec get _spec => widget.spec;
  Future<void> _pick() async {
    if (_busy) return;
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'xlsx'],
    );
    if (!mounted || file == null) return;
    late final List<int> bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not read that file.');
      return;
    }
    if (!mounted) return;
    if (bytes.length > maxImportBytes) {
      setState(() => _error = 'The file should be smaller than 5 MB.');
      return;
    }
    try {
      final preview = prepareImport(
        _spec,
        readSheet(bytes, file.name),
        lookups: widget.lookups,
      );
      setState(() {
        _filename = file.name;
        _bytes = bytes;
        _preview = preview;
        _error = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _filename = null;
        _bytes = null;
        _preview = null;
        _error = error.message;
      });
    }
  }

  int get _sendCount => _preview?.rows.length ?? 0;

  Future<void> _import() async {
    final preview = _preview;
    final bytes = _bytes;
    if (preview == null || bytes == null || _busy || _sendCount == 0) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final model = AppScope.of(context);
    final listKey = _spec.listKey;
    final outcome = await runWithAdminBusy(context, () async {
      if (listKey == null) {
        return model.importAdmin(
          path: _spec.path,
          bytes: importCsv(_spec, preview.rows),
          filename: 'import.csv',
          field: _spec.fileField,
          fields: {
            ...widget.formFields,
            if (_spec.fileTypeField != null) _spec.fileTypeField!: 'csv',
          },
        );
      }
      var rows = [for (final row in preview.rows) {...widget.rowDefaults, ...row}];
      var notes = const <String>[];
      final link = widget.linkRows;
      if (link != null) (rows, notes) = await link(rows, preview.lines);
      final rowPath = widget.rowPath;
      final sent = rowPath == null
          ? await model.importAdmin(path: _spec.path, body: {listKey: rows})
          : await model.importEachRow(path: rowPath, rows: rows, lines: preview.lines);
      final result = sent.result;
      if (result == null) return sent;
      return ImportOutcome(result: result.withNotes(notes), refreshed: sent.refreshed);
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (outcome.result == null) {
        _error = outcome.error ?? 'The import could not be sent.';
      } else {
        _outcome = outcome;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = MediaQuery.sizeOf(context).height * 0.92;
    final outcome = _outcome;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Material(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: SizedBox(
          height: height,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Import ${_spec.noun}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _busy ? null : () => Navigator.pop(context),
                      icon: const ConnectsIcon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: outcome == null ? _pickerBody(context) : _resultBody(context, outcome),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _pickerBody(BuildContext context) {
    final colors = context.colors;
    final preview = _preview;
    final muted = TextStyle(fontSize: 13, color: colors.textSecondary);
    return [
      Text(
        'Choose a CSV or Excel (.xlsx) file. The first row must hold the column names.',
        style: muted,
      ),
      const SizedBox(height: 12),
      _ColumnList(columns: _spec.columns),
      const SizedBox(height: 16),
      if (preview != null) ...[
        _Panel(
          children: [
            Text(
              _filename ?? '',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(_readyLine(preview), style: muted),
            if (preview.ignoredHeaders.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Ignored columns: ${preview.ignoredHeaders.join(', ')}', style: muted),
            ],
            if (preview.rows.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final row in preview.rows.take(3)) _RowLine(row: row, columns: _spec.columns),
              if (preview.rows.length > 3)
                Text('and ${preview.rows.length - 3} more', style: muted),
            ],
          ],
        ),
        if (preview.problems.isNotEmpty) ...[
          const SizedBox(height: 12),
          _Problems(title: 'These rows will not be sent', lines: preview.problems),
        ],
        const SizedBox(height: 16),
      ],
      if (_error != null) ...[
        Text(_error!, style: TextStyle(color: colors.danger, fontSize: 13)),
        const SizedBox(height: 12),
      ],
      if (preview != null) ...[
        ConnectsButton(
          key: const ValueKey('bulk-import-send'),
          label: _busy
              ? 'Importing...'
              : 'Import $_sendCount ${_sendCount == 1 ? 'row' : 'rows'}',
          onPressed: _busy || _sendCount == 0 ? null : _import,
        ),
        const SizedBox(height: 10),
      ],
      ConnectsButton(
        key: const ValueKey('bulk-import-pick'),
        label: preview == null ? 'Choose file' : 'Choose another file',
        icon: Icons.upload_file_outlined,
        primary: preview == null,
        onPressed: _busy ? null : _pick,
      ),
    ];
  }

  String _readyLine(ImportPreview preview) {
    final rows = preview.totalRows == 1 ? '1 row' : '${preview.totalRows} rows';
    if (preview.problems.isEmpty) return '$rows ready to import.';
    return '$rows found. ${preview.rows.length} ready, ${preview.problems.length} left out.';
  }

  List<Widget> _resultBody(BuildContext context, ImportOutcome outcome) {
    final colors = context.colors;
    final result = outcome.result!;
    final imported = result.imported;
    return [
      _Panel(
        children: [
          Text(
            imported == null ? 'Import finished.' : 'Imported $imported ${_spec.noun}.',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (result.duplicates > 0 || result.skipped > 0) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (result.duplicates > 0) 'Duplicates: ${result.duplicates}',
                if (result.skipped > 0) 'Skipped: ${result.skipped}',
              ].join(' · '),
              style: TextStyle(fontSize: 13, color: colors.textSecondary),
            ),
          ],
          if (result.message != null) ...[
            const SizedBox(height: 4),
            Text(result.message!, style: TextStyle(fontSize: 13, color: colors.textSecondary)),
          ],
        ],
      ),
      if (result.errors.isNotEmpty) ...[
        const SizedBox(height: 12),
        _Problems(title: 'The server reported', lines: result.errors),
      ],
      if (result.notes.isNotEmpty) ...[
        const SizedBox(height: 12),
        _Problems(title: 'Check these rows', lines: result.notes),
      ],
      if (!outcome.refreshed) ...[
        const SizedBox(height: 12),
        Text(
          'Imported, but the list could not be refreshed.',
          style: TextStyle(color: colors.danger, fontSize: 13),
        ),
      ],
      const SizedBox(height: 16),
      ConnectsButton(
        key: const ValueKey('bulk-import-done'),
        label: 'Done',
        onPressed: () => Navigator.pop(context),
      ),
    ];
  }
}

class _ColumnList extends StatelessWidget {
  const _ColumnList({required this.columns});

  final List<ImportColumn> columns;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final column in columns)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: column.required
                  ? colors.primary.withValues(alpha: 0.12)
                  : colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: column.required ? Colors.transparent : colors.border),
            ),
            child: Text(
              column.required ? '${column.label} (required)' : column.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: column.required ? FontWeight.w600 : FontWeight.w500,
                color: column.required ? colors.primary : colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine({required this.row, required this.columns});

  final Map<String, dynamic> row;
  final List<ImportColumn> columns;

  @override
  Widget build(BuildContext context) {
    final parts = [
      for (final column in columns)
        if (row[column.key] != null) '${row[column.key]}',
    ].take(3);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        parts.join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}

class _Problems extends StatelessWidget {
  const _Problems({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  static const _shown = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = TextStyle(fontSize: 12, color: colors.textSecondary);
    return _Panel(
      children: [
        Text(
          '$title (${lines.length})',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.danger),
        ),
        const SizedBox(height: 6),
        for (final line in lines.take(_shown))
          Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(line, style: style)),
        if (lines.length > _shown) Text('and ${lines.length - _shown} more', style: style),
      ],
    );
  }
}

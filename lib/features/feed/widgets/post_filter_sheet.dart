import 'package:flutter/material.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/models/post_filter.dart';

/// The most common non-empty locations in [posts], for one-tap suggestions.
List<String> commonLocations(List<PostModel> posts, {int max = 10}) {
  final counts = <String, int>{};
  final display = <String, String>{};
  for (final p in posts) {
    final l = p.location.trim();
    if (l.isEmpty) continue;
    final k = l.toLowerCase();
    counts[k] = (counts[k] ?? 0) + 1;
    display.putIfAbsent(k, () => l);
  }
  final keys = counts.keys.toList()
    ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  return keys.take(max).map((k) => display[k]!).toList();
}

String formatRange(DateTimeRange r) {
  String d(DateTime x) => '${x.year}-${x.month.toString().padLeft(2, '0')}-'
      '${x.day.toString().padLeft(2, '0')}';
  return '${d(r.start)} → ${d(r.end)}';
}

Future<void> showPostFilterSheet(
  BuildContext context, {
  required PostFilter initial,
  required List<String> suggestions,
  required ValueChanged<PostFilter> onApply,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => _FilterSheet(
        initial: initial, suggestions: suggestions, onApply: onApply),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(
      {required this.initial,
      required this.suggestions,
      required this.onApply});
  final PostFilter initial;
  final List<String> suggestions;
  final ValueChanged<PostFilter> onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final TextEditingController _location =
      TextEditingController(text: widget.initial.location);
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    _range = widget.initial.range;
  }

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.filter, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _location,
              decoration: InputDecoration(
                labelText: l.filterByLocation,
                prefixIcon: const Icon(Icons.place_outlined),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (widget.suggestions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in widget.suggestions)
                    ActionChip(
                      label: Text(s),
                      onPressed: () => setState(() => _location.text = s),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickRange,
              icon: const Icon(Icons.date_range),
              label:
                  Text(_range == null ? l.filterByDate : formatRange(_range!)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      widget.onApply(const PostFilter());
                      Navigator.pop(context);
                    },
                    child: Text(l.clearFilters),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      widget.onApply(
                          PostFilter(location: _location.text, range: _range));
                      Navigator.pop(context);
                    },
                    child: Text(l.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../core/extensions/url_launcher_extension.dart';
import '../../../../core/layout/responsive_center.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/learning_resource.dart';

class LearningHubScreen extends StatefulWidget {
  const LearningHubScreen({this.initialCategory, super.key});

  /// Category filter selected when the screen opens; null shows all.
  final LearningCategory? initialCategory;

  @override
  State<LearningHubScreen> createState() => _LearningHubScreenState();
}

class _LearningHubScreenState extends State<LearningHubScreen> {
  List<LearningResource>? _resources;
  bool _loadFailed = false;

  late LearningCategory? _category = widget.initialCategory;
  String? _language;

  /// Web loads flag/CJK fonts late; rebuilding the chips re-measures labels.
  int _fontsGeneration = 0;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
    _load();
  }

  void _retry() {
    setState(() => _loadFailed = false);
    _load();
  }

  Future<void> _load() async {
    try {
      final resources = await loadLearningResources();
      if (mounted) setState(() => _resources = resources);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    super.dispose();
  }

  void _onFontsChanged() {
    if (mounted) setState(() => _fontsGeneration++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final resources = _resources;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.learningHubTitle), centerTitle: true),
      body: _loadFailed
          ? _buildLoadError(context, l10n)
          : resources == null
          ? const Center(child: CircularProgressIndicator())
          : _buildList(context, l10n, resources),
    );
  }

  Widget _buildLoadError(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.learningHubLoadFailed,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    AppLocalizations l10n,
    List<LearningResource> resources,
  ) {
    final categories = LearningCategory.values
        .where((c) => resources.any((r) => r.category == c))
        .toList();
    final languages = learningLanguages.keys
        .where((code) => resources.any((r) => r.language == code))
        .toList();

    final visible = resources
        .where((r) => _category == null || r.category == _category)
        .where((r) => _language == null || r.language == _language)
        .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        ResponsiveCenter(child: _FilterLabel(l10n.filterCategories)),
        ResponsiveCenter(
          child: _ChipRow(
            key: ValueKey(('categories', _fontsGeneration)),
            children: [
              ChoiceChip(
                label: Text(l10n.filterAll),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              for (final category in categories)
                ChoiceChip(
                  label: Text(_categoryLabel(l10n, category)),
                  selected: _category == category,
                  onSelected: (selected) =>
                      setState(() => _category = selected ? category : null),
                ),
            ],
          ),
        ),
        ResponsiveCenter(child: _FilterLabel(l10n.filterLanguages)),
        ResponsiveCenter(
          child: _ChipRow(
            key: ValueKey(('languages', _fontsGeneration)),
            children: [
              ChoiceChip(
                label: Text(l10n.filterAll),
                selected: _language == null,
                onSelected: (_) => setState(() => _language = null),
              ),
              for (final code in languages)
                ChoiceChip(
                  label: Text(
                    '${learningLanguages[code]!.flag} '
                    '${learningLanguages[code]!.name}',
                  ),
                  selected: _language == code,
                  onSelected: (selected) =>
                      setState(() => _language = selected ? code : null),
                ),
            ],
          ),
        ),
        ResponsiveCenter(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton.icon(
                onPressed: _category == null && _language == null
                    ? null
                    : () => setState(() {
                        _category = null;
                        _language = null;
                      }),
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: Text(l10n.clearFilters),
              ),
            ),
          ),
        ),
        if (visible.isEmpty)
          ResponsiveCenter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.noResourcesMatch,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        for (final category in LearningCategory.values)
          ..._section(
            _categoryLabel(l10n, category),
            visible.where((r) => r.category == category),
          ),
      ],
    );
  }

  List<Widget> _section(String title, Iterable<LearningResource> items) {
    if (items.isEmpty) return const [];
    return [
      ResponsiveCenter(child: _SectionHeader(title)),
      for (final resource in items)
        ResponsiveCenter(child: _ResourceCard(resource: resource)),
    ];
  }

  String _categoryLabel(AppLocalizations l10n, LearningCategory category) =>
      switch (category) {
        LearningCategory.footwork => l10n.categoryFootwork,
        LearningCategory.technique => l10n.categoryTechnique,
        LearningCategory.tactics => l10n.categoryTactics,
        LearningCategory.fitness => l10n.categoryFitness,
        LearningCategory.proMatches => l10n.categoryProMatches,
      };
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(spacing: 8, children: children),
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource});

  final LearningResource resource;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final spokenLanguage = learningLanguages[resource.language];
    final subtitleNames = resource.subtitles
        .map((code) => learningLanguages[code]?.name)
        .nonNulls
        .join(', ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => context.openExternalUrl(resource.url),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  resource.isChannel
                      ? Icons.subscriptions_outlined
                      : Icons.play_circle_outline,
                  color: cs.error,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            resource.title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (subtitleNames.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Tooltip(
                            message: AppLocalizations.of(
                              context,
                            )!.subtitlesAvailable(subtitleNames),
                            child: Icon(
                              Icons.closed_caption_outlined,
                              size: 20,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (spokenLanguage != null) ...[
                          const SizedBox(width: 8),
                          Tooltip(
                            message: spokenLanguage.name,
                            child: Text(spokenLanguage.flag),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      resource.localizedDescription(languageCode),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.open_in_new, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

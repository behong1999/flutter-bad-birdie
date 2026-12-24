import 'package:flutter/material.dart';
import '../../../../core/extensions/l10n_extension.dart';
import '../../domain/match_rhythm.dart';
import '../../domain/training_preset.dart';

class PresetListSheet extends StatelessWidget {
  const PresetListSheet({
    required this.presets,
    required this.onSelect,
    required this.onDelete,
    required this.onSelectMatchRhythm,
    super.key,
  });

  final List<TrainingPreset> presets;
  final ValueChanged<TrainingPreset> onSelect;
  final ValueChanged<TrainingPreset> onDelete;
  final VoidCallback onSelectMatchRhythm;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // One scroll list, so short sheets (e.g. landscape) scroll instead of overflow.
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              context.l10n.presets,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(
              context.l10n.recommended,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: Text(context.l10n.matchRhythmPreset),
            subtitle: Text(
              '${context.l10n.matchRhythmDescription}\n'
              '${context.l10n.presetSummary(matchRhythmSets, matchRhythmShotsPerSet, matchRhythmSpeed.toStringAsFixed(1), matchRhythmRestSeconds)}',
            ),
            isThreeLine: true,
            onTap: onSelectMatchRhythm,
          ),
          const Divider(),
          if (presets.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Text(
                context.l10n.noPresetsYet,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final p in presets)
              Dismissible(
                key: ValueKey(p.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: cs.errorContainer,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
                ),
                onDismissed: (_) => onDelete(p),
                child: ListTile(
                  title: Text(p.name),
                  subtitle: Text(
                    context.l10n.presetSummary(
                      p.sets,
                      p.shotsPerSet,
                      p.speed.toStringAsFixed(1),
                      p.restSeconds,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: context.l10n.delete,
                    color: cs.error,
                    onPressed: () => onDelete(p),
                  ),
                  onTap: () => onSelect(p),
                ),
              ),
        ],
      ),
    );
  }
}

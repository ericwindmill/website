// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../../utils/data_utils.dart';

/// Visual breakdown of the Flutter Bench launch task spectrum,
/// contrasting targeted app modifications (`SHT-*`) against
/// end-to-end application development (`LHT-*`).
///
/// Reads live task entries from `content/flutterbench/dataset_tasks.json`.
/// Used from Markdown as `<TaskSpectrum />`.
class TaskSpectrum extends StatelessComponent {
  const TaskSpectrum({super.key});

  @override
  Component build(BuildContext context) {
    final data = context.decodeJsonObject(
      'flutterbench.dataset_tasks',
      (json) => json,
    );
    final tasks = [
      for (final item
          in (data['tasks'] as List<Object?>? ?? const [])
              .whereType<Map<String, Object?>>())
        (
          id: item['id'] as String? ?? '',
          name: item['name'] as String? ?? '',
        ),
    ];

    final targeted = [
      for (final task in tasks)
        if (!task.id.startsWith('LHT-')) task,
    ];
    final endToEnd = [
      for (final task in tasks)
        if (task.id.startsWith('LHT-')) task,
    ];
    final total = tasks.length;
    if (total == 0) return const .empty();

    return div(
      classes: 'task-spectrum-card',
      attributes: {
        'role': 'figure',
        'aria-label':
            'Launch task spectrum: ${targeted.length} targeted app '
            'modifications and ${endToEnd.length} end-to-end application '
            'task across $total total tasks.',
      },
      [
        div(classes: 'spectrum-header', [
          const h4([.text('Launch suite spectrum')]),
          span(classes: 'spectrum-total-pill', [.text('$total tasks')]),
        ]),
        const div(classes: 'spectrum-axis-labels', [
          span([.text('Focused scope · Existing app')]),
          span(classes: 'spectrum-axis-line', []),
          span([.text('Open-ended · Greenfield app')]),
        ]),
        div(classes: 'spectrum-bar', [
          if (targeted.isNotEmpty)
            div(
              classes: 'spectrum-segment targeted',
              styles: Styles(flex: Flex(grow: targeted.length.toDouble())),
              [
                span(classes: 'segment-count', [.text('${targeted.length}')]),
                const span(classes: 'segment-label', [
                  .text('Targeted modifications'),
                ]),
              ],
            ),
          if (endToEnd.isNotEmpty)
            div(
              classes: 'spectrum-segment end-to-end',
              styles: Styles(
                // Ensure the narrower end-to-end segment remains legible.
                flex: Flex(grow: endToEnd.length.toDouble(), basis: 8.5.rem),
              ),
              [
                span(classes: 'segment-count', [.text('${endToEnd.length}')]),
                const span(classes: 'segment-label', [.text('End-to-end')]),
              ],
            ),
        ]),
        div(classes: 'spectrum-groups', [
          div(classes: 'spectrum-group targeted', [
            div(classes: 'group-heading', [
              const span(classes: 'group-dot', []),
              span(classes: 'group-title', [
                .text('Targeted app modifications (${targeted.length})'),
              ]),
            ]),
            div(classes: 'task-chip-list', [
              for (final task in targeted)
                span(classes: 'task-chip', [.text(task.name)]),
            ]),
          ]),
          div(classes: 'spectrum-group end-to-end', [
            div(classes: 'group-heading', [
              const span(classes: 'group-dot', []),
              span(classes: 'group-title', [
                .text('End-to-end app development (${endToEnd.length})'),
              ]),
            ]),
            div(classes: 'task-chip-list', [
              for (final task in endToEnd)
                span(classes: 'task-chip', [.text(task.name)]),
            ]),
          ]),
        ]),
      ],
    );
  }
}

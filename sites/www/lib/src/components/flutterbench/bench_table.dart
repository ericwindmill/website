// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:site_shared/components/common/material_icon.dart';

import '../../models/content/flutter_bench.dart';
import '../../utils/bench_format.dart';
import 'bench_controls.dart';

enum SortColumn {
  agentModel,
  avgScore,
  passAt1,
  passRate,
  passAtK,
  tokens,
  cost,
}

/// Primary Leaderboard table component with sortable headers, right-aligned formatted numbers,
/// distinct variant rendering, and row selection handlers.
class BenchTable extends StatelessComponent {
  const BenchTable({
    required this.entries,
    required this.snapshot,
    required this.variant,
    required this.sortColumn,
    required this.sortAscending,
    required this.onSort,
    required this.onRowSelected,
    super.key,
  });

  final List<BenchComparisonEntry> entries;

  /// Snapshot metadata, used for the scoring weights.
  final BenchSnapshot snapshot;

  final DisplayVariant variant;
  final SortColumn sortColumn;
  final bool sortAscending;
  final ValueChanged<SortColumn> onSort;
  final ValueChanged<BenchComparisonEntry> onRowSelected;

  @override
  Component build(BuildContext context) {
    // Labels don't include `snapshot.trialsPerTask`, because some tasks
    // run fewer trials than planned.
    final scoring = snapshot.scoring;

    return div(classes: 'bench-table-card', [
      div(classes: 'bench-table-scroll', [
        table(classes: 'bench-table', [
          thead([
            tr([
              _buildHeader(
                label: 'Agent / Model',
                column: SortColumn.agentModel,
                isNum: false,
                tooltip:
                    'The coding agent and model evaluated. '
                    'The value in parentheses is the reasoning effort level.',
              ),
              _buildHeader(
                label: 'Pass^K (%)',
                column: SortColumn.passRate,
                isNum: true,
                tooltip:
                    'Percentage of tasks where every trial passed '
                    '(Outcome = 1.0). Measures consistency.',
              ),
              _buildHeader(
                label: 'Pass@K (%)',
                column: SortColumn.passAtK,
                isNum: true,
                tooltip:
                    'Percentage of tasks where at least one trial passed '
                    '(Outcome = 1.0).',
              ),
              _buildHeader(
                label: 'Avg Result Score (%)',
                column: SortColumn.avgScore,
                isNum: true,
                tooltip:
                    'Mean Result Score across tasks: '
                    'Outcome (${scoring.outcomePercent}%) + '
                    'Quality (${scoring.qualityPercent}%), '
                    'shown with standard deviation (± SD).',
              ),
              _buildHeader(
                label: 'Avg Tokens',
                column: SortColumn.tokens,
                isNum: true,
                tooltip:
                    'Average token usage to run the full benchmark once: '
                    "the sum of each task's mean tokens across trials.",
              ),
              _buildHeader(
                label: 'Avg Cost',
                column: SortColumn.cost,
                isNum: true,
                tooltip:
                    'Average cost in USD to run the full benchmark once: '
                    "the sum of each task's mean cost across trials.",
              ),
            ]),
          ]),
          tbody([
            for (final entry in entries)
              tr(
                classes: 'bench-row',
                events: events(onClick: () => onRowSelected(entry)),
                [
                  // Agent / Model
                  td(classes: 'agent-model-cell', [
                    span(classes: 'agent-name', [.text(entry.agent)]),
                    span(classes: 'model-name', [.text(entry.model)]),
                  ]),

                  // Pass^K
                  td(classes: 'num', [
                    _buildMetricCell(
                      entry,
                      (m) => formatPercent(m?.passRate),
                    ),
                  ]),

                  // Pass@K
                  td(classes: 'num', [
                    _buildMetricCell(
                      entry,
                      (m) => formatPercent(m?.passAtKRate),
                    ),
                  ]),

                  // Average Result Score
                  td(classes: 'num', [
                    _buildMetricCell(
                      entry,
                      (m) => formatScoreWithSd(m?.avgScore, m?.scoreSd),
                    ),
                  ]),

                  // Avg Tokens
                  td(classes: 'num', [
                    _buildMetricCell(
                      entry,
                      (m) => formatTokens(m?.totalTokens),
                    ),
                  ]),

                  // Avg Cost
                  td(classes: 'num', [
                    _buildMetricCell(
                      entry,
                      (m) => formatCost(m?.totalCost),
                    ),
                  ]),
                ],
              ),
          ]),
        ]),
      ]),
      p(classes: 'bench-table-footnote', [
        .text(
          'K = ${snapshot.trialsPerTask} for this dataset: '
          'each task runs ${snapshot.trialsPerTask} independent trials.',
        ),
      ]),
    ]);
  }

  /// Builds a sortable column header with a [tooltip]
  /// that appears on hover or when its info icon has keyboard focus.
  Component _buildHeader({
    required String label,
    required SortColumn column,
    required bool isNum,
    required String tooltip,
  }) {
    final isSelected = sortColumn == column;
    final arrow = isSelected
        ? (sortAscending ? ' ▲' : ' ▼')
        : '';
    final tooltipId = 'bench-th-tooltip-${column.name}';

    return th(
      classes: isNum ? 'num' : '',
      events: events(onClick: () => onSort(column)),
      [
        .text(label),
        span(
          classes: 'bench-th-info',
          attributes: {
            'tabindex': '0',
            'role': 'img',
            'aria-label': 'About $label',
            'aria-describedby': tooltipId,
          },
          const [MaterialIcon('info', size: '16px')],
        ),
        if (isSelected) span(classes: 'sort-indicator', [.text(arrow)]),
        span(
          id: tooltipId,
          classes: 'bench-th-tooltip',
          attributes: const {'role': 'tooltip'},
          [.text(tooltip)],
        ),
      ],
    );
  }

  /// Renders a metric for the active variant,
  /// or both variants stacked in Both mode.
  Component _buildMetricCell(
    BenchComparisonEntry entry,
    String Function(BenchRunMetrics?) format,
  ) {
    final baselineVal = format(entry.baselineMetrics);
    final enhancedVal = format(entry.enhancedMetrics);

    switch (variant) {
      case DisplayVariant.baseline:
        return .text(baselineVal);
      case DisplayVariant.enhanced:
        return .text(enhancedVal);
      case DisplayVariant.both:
        return div(classes: 'both-cell-container', [
          div(classes: 'variant-item', [
            const span(classes: 'variant-badge badge-ai', [
              .text('Enhanced'),
            ]),
            span([.text(enhancedVal)]),
          ]),
          div(classes: 'variant-item', [
            const span(classes: 'variant-badge badge-baseline', [
              .text('Base'),
            ]),
            span([.text(baselineVal)]),
          ]),
        ]);
    }
  }
}

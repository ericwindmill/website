// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:site_shared/components/common/material_icon.dart';

// Card components for the Flutter Bench methodology page, ported from the
// FlutterBench methodology page in flutter/website
// (sites/www/lib/src/components/flutterbench/methodology_components.dart).
//
// Unlike the originals, these take their body content as Markdown children
// so the copy stays in `content/flutterbench/methodology.md`.
//
// Note: jaspr_content matches custom component names by prefix,
// so wrapper and card names intentionally don't share a prefix.

/// A responsive grid of [DimensionCard]s, optionally preceded by a proportional
/// weight bar parsed from `weights="Outcome:65:outcome,Quality:35:quality"`.
///
/// Used from Markdown as `<ScoreDimensions>...</ScoreDimensions>`.
class ScoreDimensions extends StatelessComponent {
  const ScoreDimensions({this.weights = const [], this.child, super.key});

  /// Creates a [ScoreDimensions] from Markdown element attributes.
  static ScoreDimensions fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => ScoreDimensions(
    weights: _parseWeights(attrs['weights']),
    child: child,
  );

  /// Optional weighted segments shown as a stacked proportion bar.
  final List<({String label, int percent, String category})> weights;

  /// The [DimensionCard]s to lay out.
  final Component? child;

  static List<({String label, int percent, String category})> _parseWeights(
    String? raw,
  ) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final result = <({String label, int percent, String category})>[];
    for (final entry in raw.split(',')) {
      final parts = entry.split(':');
      if (parts.length >= 2) {
        final percent = int.tryParse(parts[1].trim());
        if (percent != null && percent > 0) {
          result.add((
            label: parts[0].trim(),
            percent: percent,
            category: parts.length >= 3 ? parts[2].trim() : 'outcome',
          ));
        }
      }
    }
    return result;
  }

  @override
  Component build(BuildContext context) =>
      div(classes: 'dimension-cards-grid', [
        if (weights.isNotEmpty)
          div(
            classes: 'score-weight-bar',
            attributes: {
              'role': 'img',
              'aria-label': [
                for (final w in weights) '${w.label} ${w.percent}%',
              ].join(', '),
            },
            [
              for (final w in weights)
                div(
                  classes: 'weight-segment ${w.category}',
                  styles: Styles(flex: Flex(grow: w.percent.toDouble())),
                  [
                    span(classes: 'weight-label', [
                      .text('${w.label} · ${w.percent}%'),
                    ]),
                  ],
                ),
            ],
          ),
        ?child,
      ]);
}

/// A card describing one scoring dimension, such as Outcome or Code Quality.
///
/// Used from Markdown as:
///
/// ```md
/// <DimensionCard title="1. Outcome" icon="check_circle"
///     category="outcome" badge="60% weight">
///
/// Markdown body...
///
/// </DimensionCard>
/// ```
///
/// The [category] (`outcome`, `quality`, or `dx`) sets the accent color.
class DimensionCard extends StatelessComponent {
  const DimensionCard({
    required this.title,
    this.icon,
    this.category,
    this.footer,
    this.badge,
    this.child,
    super.key,
  });

  /// Creates a [DimensionCard] from Markdown element attributes.
  static DimensionCard fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => DimensionCard(
    title: attrs['title'] ?? '',
    icon: attrs['icon'],
    category: attrs['category'],
    footer: attrs['footer'],
    badge: attrs['badge'],
    child: child,
  );

  final String title;

  /// The Material Symbols icon name.
  final String? icon;

  /// The accent color category: `outcome`, `quality`, or `dx`.
  final String? category;

  /// Optional text shown at the start of the card footer.
  final String? footer;

  /// Optional badge shown at the end of the card footer.
  final String? badge;

  /// The card body.
  final Component? child;

  @override
  Component build(BuildContext context) {
    final categoryClass = category ?? '';
    return div(classes: 'dimension-card $categoryClass'.trim(), [
      div(classes: 'card-header-row', [
        if (icon case final icon?)
          div(classes: 'card-icon-wrap $categoryClass', [MaterialIcon(icon)]),
        h4([.text(title)]),
      ]),
      div(classes: 'card-body', [?child]),
      if (footer != null || badge != null)
        div(classes: 'card-footer-info', [
          if (footer case final footer?) span([.text(footer)]),
          if (badge case final badge?)
            span(classes: 'badge $categoryClass', [.text(badge)]),
        ]),
    ]);
  }
}

/// A responsive grid of [RollupCard]s.
///
/// Used from Markdown as `<RollupMetrics>...</RollupMetrics>`.
class RollupMetrics extends StatelessComponent {
  const RollupMetrics({this.child, super.key});

  /// Creates a [RollupMetrics] from Markdown element attributes.
  static RollupMetrics fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => RollupMetrics(child: child);

  /// The [RollupCard]s to lay out.
  final Component? child;

  @override
  Component build(BuildContext context) =>
      div(classes: 'rollup-cards-grid', [?child]);
}

/// A card describing one leaderboard rollup metric.
///
/// Used from Markdown as:
///
/// ```md
/// <RollupCard title="Pass Rate (%)" pill="Outcome = 1.0" highlight="true">
///
/// Markdown body...
///
/// </RollupCard>
/// ```
///
/// Set `highlight="true"` to render the card with the dark featured style.
class RollupCard extends StatelessComponent {
  const RollupCard({
    required this.title,
    this.tag,
    this.tagIcon,
    this.pill,
    this.isHighlighted = false,
    this.child,
    super.key,
  });

  /// Creates a [RollupCard] from Markdown element attributes.
  static RollupCard fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => RollupCard(
    title: attrs['title'] ?? '',
    tag: attrs['tag'],
    tagIcon: attrs['tagicon'],
    pill: attrs['pill'],
    isHighlighted: attrs['highlight'] == 'true',
    child: child,
  );

  final String title;

  /// Optional uppercase eyebrow text, such as `'Ceiling metric'`.
  final String? tag;

  /// Optional Material Symbols icon shown before [tag].
  final String? tagIcon;

  /// Optional monospace pill shown at the end of the header row.
  final String? pill;

  /// Whether to render the card with the dark featured style.
  final bool isHighlighted;

  /// The card body.
  final Component? child;

  @override
  Component build(BuildContext context) {
    return div(
      classes: isHighlighted ? 'rollup-card highlight' : 'rollup-card',
      [
        if (title.isNotEmpty || tag != null || pill != null)
          div(classes: 'rollup-header', [
            h4([.text(title)]),
            if (tag case final tag?)
              span(classes: 'tag', [
                if (tagIcon case final tagIcon?) MaterialIcon(tagIcon),
                .text(tag),
              ]),
            if (pill case final pill?)
              span(classes: 'math-pill', [.text(pill)]),
          ]),
        div(classes: 'card-body', [?child]),
      ],
    );
  }
}

/// A 2×2 grid of [AuditOutcome] cards describing how human reviewers
/// classify initial trial runs during task audits.
///
/// Used from Markdown as `<AuditGrid>...</AuditGrid>`.
class AuditGrid extends StatelessComponent {
  const AuditGrid({this.child, super.key});

  /// Creates an [AuditGrid] from Markdown element attributes.
  static AuditGrid fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => AuditGrid(child: child);

  /// The [AuditOutcome] cards to lay out.
  final Component? child;

  @override
  Component build(BuildContext context) => div(classes: 'audit-grid', [?child]);
}

/// A single classification card inside an [AuditGrid].
///
/// Used from Markdown as:
///
/// ```md
/// <AuditOutcome title="Working as intended (Pass)" icon="check_circle"
///     status="pass" badge="Accurate">
///
/// Markdown body...
///
/// </AuditOutcome>
/// ```
///
/// The [status] (`pass`, `fail`, `false-positive`, or `false-negative`)
/// sets the card's semantic color accent.
class AuditOutcome extends StatelessComponent {
  const AuditOutcome({
    required this.title,
    this.icon,
    this.status,
    this.badge,
    this.child,
    super.key,
  });

  /// Creates an [AuditOutcome] from Markdown element attributes.
  static AuditOutcome fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => AuditOutcome(
    title: attrs['title'] ?? '',
    icon: attrs['icon'],
    status: attrs['status'],
    badge: attrs['badge'],
    child: child,
  );

  final String title;

  /// The Material Symbols icon name.
  final String? icon;

  /// Semantic tone: `pass`, `fail`, `false-positive`, or `false-negative`.
  final String? status;

  /// Optional status pill shown at the end of the header row.
  final String? badge;

  /// The card body.
  final Component? child;

  @override
  Component build(BuildContext context) {
    final statusClass = status ?? '';
    return div(classes: 'audit-outcome $statusClass'.trim(), [
      div(classes: 'audit-outcome-header', [
        if (icon case final icon?)
          span(classes: 'audit-icon-wrap', [MaterialIcon(icon, size: '20px')]),
        h4([.text(title)]),
        if (badge case final badge?)
          span(classes: 'audit-badge', [.text(badge)]),
      ]),
      div(classes: 'card-body', [?child]),
    ]);
  }
}

/// A vertical spectrum card showing how Result Scores map from `1.00`
/// down to `0.00` across conceptual [ScaleBand]s.
///
/// Used from Markdown as `<ResultScale>...</ResultScale>`.
class ResultScale extends StatelessComponent {
  const ResultScale({this.child, super.key});

  /// Creates a [ResultScale] from Markdown element attributes.
  static ResultScale fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => ResultScale(child: child);

  /// The [ScaleBand] rows in descending score order.
  final Component? child;

  @override
  Component build(BuildContext context) =>
      div(classes: 'result-scale-card', [?child]);
}

/// One band inside a [ResultScale], pairing an optional score anchor
/// (such as `1.00` or `0.00`) with a classification label and description.
///
/// Used from Markdown as:
///
/// ```md
/// <ScaleBand title="Perfect success" score="1.00" level="perfect">
///
/// Compiles, passes all functional and visual checks...
///
/// </ScaleBand>
/// ```
class ScaleBand extends StatelessComponent {
  const ScaleBand({
    required this.title,
    this.score,
    this.level,
    this.child,
    super.key,
  });

  /// Creates a [ScaleBand] from Markdown element attributes.
  static ScaleBand fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => ScaleBand(
    title: attrs['title'] ?? '',
    score: attrs['score'],
    level: attrs['level'],
    child: child,
  );

  final String title;

  /// Optional exact score anchor, such as `'1.00'` or `'0.00'`.
  final String? score;

  /// Visual tier along the gradient:
  /// `perfect`, `minor`, `partial`, `poor`, or `failure`.
  final String? level;

  /// The band description.
  final Component? child;

  @override
  Component build(BuildContext context) {
    final levelClass = level ?? '';
    return div(classes: 'scale-band $levelClass'.trim(), [
      div(classes: 'scale-score-col', [
        if (score case final score? when score.isNotEmpty)
          span(classes: 'scale-score-pill', [.text(score)])
        else
          const span(
            classes: 'scale-score-dot',
            attributes: {'aria-hidden': 'true'},
            [],
          ),
      ]),
      div(classes: 'scale-band-content', [
        h4([.text(title)]),
        div(classes: 'card-body', [?child]),
      ]),
    ]);
  }
}

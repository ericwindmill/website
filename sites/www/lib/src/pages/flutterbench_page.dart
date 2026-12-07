// Copyright 2026, the Flutter authors. All rights reserved. Use of this source
// code is governed by a BSD-style license that can be found in the LICENSE
// file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../components/flutterbench/bench_tabbar.dart';
import '../components/flutterbench/flutterbench_interactive.dart';
import '../models/content/flutter_bench.dart';
import '../utils/asset_utils.dart';
import '../utils/data_utils.dart';

/// Server-side page component for `/flutterbench`.
///
/// Renders the shared heading and sub-navigation, then loads benchmark results
/// from `content/flutterbench/results.json` and passes the raw JSON to the
/// client-hydrated [FlutterBenchInteractive] component.
///
/// Any Markdown content wrapped by the component renders below the
/// leaderboard, inside the same container:
///
/// ```md
/// <FlutterBenchPage>
///
/// Markdown content...
///
/// </FlutterBenchPage>
/// ```
class FlutterBenchPage extends StatelessComponent {
  const FlutterBenchPage({this.child, super.key});

  /// Creates a [FlutterBenchPage] from Markdown element attributes.
  static FlutterBenchPage fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => FlutterBenchPage(child: child);

  /// Static content rendered below the interactive leaderboard.
  final Component? child;

  @override
  Component build(BuildContext context) {
    // Parse on the server so malformed results fail the build,
    // then pass the validated raw JSON across to the client.
    final (:rawJson, :results) = context.decodeJsonObject(
      'flutterbench.results',
      (json) => (rawJson: json, results: BenchResults.fromJson(json)),
    );
    final snapshot = results.snapshot;
    final environment = snapshot.environment;
    final pageData = context.page.data.page;
    final title =
        _nonEmpty(pageData['heading']) ??
        _nonEmpty(pageData['title']) ??
        'Flutter Bench';
    final subtitle =
        _nonEmpty(pageData['subtitle']) ?? _nonEmpty(pageData['description']);

    return main_(classes: 'flutterbench-page has-hero', [
      // Hero: title, subtitle, and snapshot details beside the illustration.
      section(classes: 'bench-hero', [
        div(classes: 'container bench-hero-inner', [
          div(classes: 'bench-header', [
            h1(classes: 'bench-title', [.text(title)]),
            if (subtitle case final subtitle?)
              p(classes: 'bench-subtitle', [.text(subtitle)]),
            p(classes: 'bench-snapshot-meta', [
              .text(
                '${snapshot.label} results · '
                'Flutter ${environment.flutterVersion} · '
                'Dart ${environment.dartVersion}',
              ),
            ]),
          ]),
          img(
            classes: 'bench-hero-art',
            src: context.asset('images/background_image.png'),
            attributes: {
              'srcset':
                  '${context.asset('images/background_image.png')} 1x, '
                  '${context.asset('images/background_image2x.png')} 2x',
            },
            // Decorative, so screen readers skip it.
            alt: '',
            width: 1440,
            height: 612,
          ),
        ]),
      ]),

      // Sub-navigation tabs: Leaderboard · Methodology · Dataset
      const div(classes: 'container', [
        BenchSubnav(activePage: 'leaderboard'),
      ]),

      // Client-hydrated interactive leaderboard
      FlutterBenchInteractive(
        rawResultsJson: rawJson,
        rawDatasetJson: context.decodeJsonObject(
          'flutterbench.dataset_tasks',
          (json) => json,
        ),
      ),

      // Static content from Markdown, such as the methodology card and legend.
      if (child case final child?) div(classes: 'container', [child]),
    ]);
  }

  static String? _nonEmpty(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

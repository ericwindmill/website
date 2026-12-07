// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'bench_tabbar.dart';

/// Shared page header for non-hero Flutter Bench pages.
///
/// Rendered automatically by [FlutterBenchLayout] using the page's frontmatter
/// (`heading` or `title`, and `subtitle` or `description`), followed by the
/// Flutter Bench sub-navigation tabs.
class FlutterBenchHeader extends StatelessComponent {
  const FlutterBenchHeader({
    required this.title,
    required this.activePage,
    this.subtitle,
    super.key,
  });

  /// The visible `<h1>` heading for the page.
  final String title;

  /// The active sub-navigation tab identifier.
  final String activePage;

  /// Optional subtitle rendered beneath [title].
  final String? subtitle;

  @override
  Component build(BuildContext context) {
    return div(classes: 'flutterbench-page', [
      div(classes: 'container', [
        div(classes: 'bench-header', [
          h1(classes: 'bench-title', [.text(title)]),
          if (subtitle case final subtitle? when subtitle.isNotEmpty)
            p(classes: 'bench-subtitle', [.text(subtitle)]),
        ]),
        BenchSubnav(activePage: activePage),
      ]),
    ]);
  }
}

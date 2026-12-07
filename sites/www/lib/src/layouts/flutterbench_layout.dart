// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart';

import '../components/flutterbench/flutterbench_header.dart';
import 'default_layout.dart';

/// Page layout for `/flutterbench/*` pages.
///
/// Extends [DefaultLayout] to apply shared Flutter Bench body tags and render
/// the page title, subtitle (from `heading` / `title` and `subtitle` /
/// `description` frontmatter), and sub-navigation tabs for non-hero pages.
/// Pages that render their own hero banner (such as the leaderboard page)
/// set `hasHero: true` in frontmatter.
class FlutterBenchLayout extends DefaultLayout {
  FlutterBenchLayout();

  @override
  String get name => 'flutterbench';

  @override
  List<String> get defaultBodyTags => const ['interior', 'flutterbench'];

  @override
  Component buildLayout(Page page, Component child) {
    final pageData = page.data.page;
    final activePage = _activePageFor(page.url);
    final hasHero = pageData['hasHero'] == true;
    final title =
        _nonEmpty(pageData['heading']) ??
        _nonEmpty(pageData['title']) ??
        'Flutter Bench';
    final subtitle =
        _nonEmpty(pageData['subtitle']) ?? _nonEmpty(pageData['description']);

    return super.buildLayout(
      page,
      hasHero
          ? child
          : .fragment([
              FlutterBenchHeader(
                title: title,
                subtitle: subtitle,
                activePage: activePage,
              ),
              child,
            ]),
    );
  }

  static String? _nonEmpty(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _activePageFor(String url) {
    if (url.startsWith('/flutterbench/methodology')) return 'methodology';
    if (url.startsWith('/flutterbench/dataset')) return 'dataset';
    if (url.startsWith('/flutterbench/archive')) return 'archive';
    return 'leaderboard';
  }
}

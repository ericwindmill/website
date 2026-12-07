// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_content/jaspr_content.dart';

/// Metadata for a single [StoryChapter] on a page,
/// extracted by [StoryChapterTocExtension] and rendered by [ChapterNav].
final class StoryChapterEntry {
  const StoryChapterEntry({
    required this.number,
    required this.title,
    required this.id,
  });

  final String number;
  final String title;
  final String id;
}

/// Extracts every `<StoryChapter>` element on a page so [ChapterNav]
/// can render in-page jump links without duplicating titles or IDs.
final class StoryChapterTocExtension implements PageExtension {
  const StoryChapterTocExtension();

  static const dataKey = 'storyChapters';

  @override
  Future<List<Node>> apply(Page page, List<Node> nodes) async {
    final chapters = <StoryChapterEntry>[];
    _collectChapters(nodes, chapters);
    if (chapters.isNotEmpty) {
      page.apply(data: {dataKey: chapters});
    }
    return nodes;
  }

  static void _collectChapters(
    List<Node> nodes,
    List<StoryChapterEntry> out,
  ) {
    for (final node in nodes) {
      if (node is! ElementNode) continue;
      if (node.tag.toLowerCase() == 'storychapter') {
        final number = node.attributes['number'] ?? '';
        final title = node.attributes['title'] ?? '';
        if (title.isNotEmpty) {
          out.add(
            StoryChapterEntry(
              number: number,
              title: title,
              id: node.attributes['id'] ?? _slugify(title),
            ),
          );
        }
      }
      if (node.children case final children?) {
        _collectChapters(children, out);
      }
    }
  }
}

/// Renders a horizontal jump-link bar for all [StoryChapter]s on the page.
///
/// Requires [StoryChapterTocExtension] to be registered.
/// Renders nothing when a page has fewer than two chapters.
/// Used from Markdown as `<ChapterNav />`.
class ChapterNav extends StatelessComponent {
  const ChapterNav({super.key});

  @override
  Component build(BuildContext context) {
    final page = context.page;
    final rawChapters = page.data[StoryChapterTocExtension.dataKey];
    if (rawChapters is! List<StoryChapterEntry> || rawChapters.length < 2) {
      return const .empty();
    }

    return nav(
      classes: 'chapter-nav',
      attributes: const {'aria-label': 'Sections on this page'},
      [
        const span(classes: 'chapter-nav-label', [.text('On this page')]),
        div(classes: 'chapter-nav-links', [
          for (final chapter in rawChapters)
            a(
              href: '${page.url}#${chapter.id}',
              target: Target.self,
              classes: 'chapter-nav-link',
              attributes: {'data-chapter': chapter.number},
              [
                if (chapter.number.isNotEmpty)
                  span(classes: 'chapter-nav-num', [.text(chapter.number)]),
                span(classes: 'chapter-nav-title', [.text(chapter.title)]),
              ],
            ),
        ]),
      ],
    );
  }
}

/// Renders one numbered "story chapter" section for long-form
/// Flutter Bench pages, such as the methodology page.
///
/// Each chapter has a numbered kicker, an anchored `h2` heading,
/// and a per-chapter accent color that tints its background.
///
/// Used from Markdown as:
///
/// ```md
/// <StoryChapter number="01" title="Overview">
///
/// Markdown content...
///
/// </StoryChapter>
/// ```
class StoryChapter extends StatelessComponent {
  const StoryChapter({
    required this.number,
    required this.title,
    this.anchorId,
    this.child,
    super.key,
  });

  /// Creates a [StoryChapter] from Markdown element attributes.
  ///
  /// Attribute names are lowercased by the Markdown parser.
  static StoryChapter fromAttrs(
    Map<String, String> attrs,
    Component? child,
  ) => StoryChapter(
    number: attrs['number'] ?? '',
    title: attrs['title'] ?? '',
    anchorId: attrs['id'],
    child: child,
  );

  /// The two-digit chapter number, such as `'01'`.
  final String number;

  /// The chapter heading text.
  final String title;

  /// The heading's `id`, defaulting to a slug of [title].
  final String? anchorId;

  /// The chapter's body content.
  final Component? child;

  @override
  Component build(BuildContext context) {
    final headingId = anchorId ?? _slugify(title);
    final pageUrl = context.page.url;
    return section(
      classes: 'story-chapter',
      attributes: {'data-chapter': number},
      [
        div(classes: 'chapter-header-group', [
          div(classes: 'chapter-kicker', [
            span(classes: 'chapter-number', [.text(number)]),
            const span(classes: 'chapter-rule', []),
          ]),
          div(classes: 'header-wrapper', [
            h2(id: headingId, [.text(title)]),
            a(
              href: '$pageUrl#$headingId',
              target: Target.self,
              classes: 'heading-link',
              const [.text('#')],
            ),
          ]),
        ]),
        if (child case final child?) div(classes: 'chapter-content', [child]),
      ],
    );
  }
}

String _slugify(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
    .trim()
    .replaceAll(RegExp(r'\s+'), '-');

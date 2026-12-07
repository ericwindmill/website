// Copyright 2026, the Flutter authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that
// can be found in the LICENSE file.

import 'dart:io';

import 'package:flutter_website/src/components/flutterbench/dataset_table.dart';
import 'package:flutter_website/src/components/flutterbench/flutterbench_header.dart';
import 'package:flutter_website/src/components/flutterbench/methodology_cards.dart';
import 'package:flutter_website/src/components/flutterbench/story_chapter.dart';
import 'package:flutter_website/src/components/flutterbench/task_spectrum.dart';
import 'package:jaspr_content/components/file_tree.dart';
import 'package:jaspr_content/jaspr_content.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:site_shared/components/utils/define_component.dart';
import 'package:site_shared/markdown.dart';
import 'package:test/test.dart';

void main() {
  group('methodology.md', () {
    test(
      'extracts all chapters and builds every custom component cleanly',
      () async {
        final raw = File(
          'content/flutterbench/methodology.md',
        ).readAsStringSync();
        final components = [
          defineComponentWithAttrs(
            'FlutterBenchHeader',
            FlutterBenchHeader.fromAttrs,
          ),
          defineComponent('ChapterNav', const ChapterNav()),
          defineComponentWithChild('StoryChapter', StoryChapter.fromAttrs),
          defineComponent('TaskSpectrum', const TaskSpectrum()),
          defineComponentWithAttrs('DatasetTable', DatasetTable.fromAttrs),
          defineComponentWithChild(
            'ScoreDimensions',
            ScoreDimensions.fromAttrs,
          ),
          defineComponentWithChild('DimensionCard', DimensionCard.fromAttrs),
          defineComponentWithChild('RollupMetrics', RollupMetrics.fromAttrs),
          defineComponentWithChild('RollupCard', RollupCard.fromAttrs),
          defineComponentWithChild('AuditGrid', AuditGrid.fromAttrs),
          defineComponentWithChild('AuditOutcome', AuditOutcome.fromAttrs),
          defineComponentWithChild('ResultScale', ResultScale.fromAttrs),
          defineComponentWithChild('ScaleBand', ScaleBand.fromAttrs),
          const FileTree(),
        ];

        final page = Page(
          path: 'flutterbench/methodology.md',
          url: '/flutterbench/methodology',
          content: raw,
          config: PageConfig(
            parsers: [
              MarkdownParser(
                documentBuilder: (_) => md.Document(
                  blockSyntaxes: [
                    ...MarkdownParser.defaultBlockSyntaxes,
                    const MermaidBlockSyntax(),
                    const AlertBlockSyntax(),
                  ],
                  extensionSet: md.ExtensionSet.gitHubWeb,
                ),
              ),
            ],
            extensions: const [StoryChapterTocExtension()],
            components: components,
          ),
          loader: MemoryLoader(pages: const []),
        );

        page.parseFrontmatter();
        final nodes = page.parseNodes();
        await const StoryChapterTocExtension().apply(page, nodes);

        final chapters =
            page.data[StoryChapterTocExtension.dataKey]
                as List<StoryChapterEntry>?;
        expect(chapters, isNotNull);
        expect(
          [for (final c in chapters!) (c.number, c.title, c.id)],
          [
            ('01', 'Overview and goals', 'overview-goals'),
            ('02', 'Dataset design', 'dataset-design'),
            (
              '03',
              'Evaluation harness and execution',
              'evaluation-harness-execution',
            ),
            ('04', 'Grading and scoring design', 'grading-scoring-design'),
            ('05', 'Limitations and caveats', 'limitations-caveats'),
          ],
        );

        // Verify every custom component tag resolves cleanly without throwing.
        expect(_findElements(nodes, 'FileTree'), hasLength(1));
        expect(_findElements(nodes, 'TaskSpectrum'), hasLength(1));
        expect(_findElements(nodes, 'AuditGrid'), hasLength(1));
        expect(_findElements(nodes, 'AuditOutcome'), hasLength(4));
        expect(_findElements(nodes, 'ResultScale'), hasLength(1));
        expect(_findElements(nodes, 'ScaleBand'), hasLength(5));

        final built = NodesBuilder(components).build(nodes);
        expect(built, isNotNull);
      },
    );
  });

  group('ScoreDimensions', () {
    test('parses weight segments from attributes', () {
      final dimensions = ScoreDimensions.fromAttrs(
        const {'weights': 'Outcome:65:outcome,Quality:35:quality'},
        null,
      );

      expect(dimensions.weights, [
        (label: 'Outcome', percent: 65, category: 'outcome'),
        (label: 'Quality', percent: 35, category: 'quality'),
      ]);
    });
  });
}

List<ElementNode> _findElements(List<Node> nodes, String tag) => [
  for (final node in nodes)
    if (node is ElementNode) ...[
      if (node.tag == tag) node,
      if (node.children case final children?) ..._findElements(children, tag),
    ],
];

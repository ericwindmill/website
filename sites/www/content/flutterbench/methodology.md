---
title: Flutter Bench methodology
bodyTags: interior flutterbench flutterbench-methodology
description: >-
  Technical methodology and evaluation specification for Flutter Bench,
  measuring AI coding agent capability across Flutter and Dart applications.
---

<FlutterBenchHeader activePage="methodology" />

<StoryChapter number="01" title="Overview and goals" id="overview-goals">

As AI coding agents and LLMs increasingly assist software engineers,
measuring their real-world competence on multi-platform 
application development has become essential.
General-purpose software engineering benchmarks frequently emphasize 
algorithmic puzzles or single-file backend scripts in Python or JavaScript.
They don't assess the specialized skills needed to develop modern 
graphical user interfaces: reactive widget composition, 
lifecycle and state management, asynchronous streams, 
cross-platform compilation targets, and framework-specific toolchains.

Flutter Bench provides an objective and repeatable evaluation standard
for how effectively AI coding agents build, refactor, and debug
Dart and Flutter applications.

### Core questions answered

Flutter Bench is designed to answer two questions:

- **Functional correctness**: Can the model produce code that
  compiles without errors, runs cleanly,
  and satisfies user acceptance criteria
  across mobile, web, and desktop form factors?
- **Architectural fidelity and code quality**: Does the generated code follow
  idiomatic Flutter conventions
  ([Effective Dart](https://dart.dev/effective-dart)
  and standard architectural patterns like layered state isolation),
  or does it introduce anti-patterns, memory leaks, and brittle workarounds?

</StoryChapter>

<StoryChapter number="02" title="Dataset design">

Evaluation tasks derive directly from
Flutter's canonical Critical User Journeys (CUJs),
which are the core workflows that developers perform regularly.
This approach ensures that evaluations reflect real-world developer needs
rather than synthetic puzzles.

:::note Working in the open
Publishing the full evaluation tasks would contaminate the benchmark.
Instead, we publish our canonical list of CUJs,
which shows our evaluation philosophy for Flutter Bench.
:::

### Critical User Journeys (CUJs)

Each CUJ represents a combination of:

- A Flutter developer persona
  (for example, app developer, plugin developer, or full-stack developer)
- A high-level goal
- The specific sequential steps required to achieve that goal

We convert CUJs into tasks for Harbor, the framework that runs 
our containerized evaluations. CUJs and Harbor tasks don't map 
cleanly one-to-one. Instead, the CUJ list serves as a guide to verify 
that core developer workflows are evaluated. In some cases, 
several CUJs combine into a single task, and vice versa.
Our most ambitious evaluations combine multiple Harbor tasks,
and thus cover many CUJs.

For the canonical list of Flutter and Dart CUJs, 
visit the [CUJ list](https://docs.flutter.dev/ai/flutter-bench/cujs).
We'll continue to add tasks to Flutter Bench to increase coverage of 
the CUJ list.

### Dataset

The following table shows two example tasks from the dataset.
For each task, **Developer request** summarizes
what a developer asks the agent to do,
and **What we evaluate** describes what the task grades
and, where relevant, what's out of scope.

<DatasetTable limit="2" />

To review every task the dataset currently includes,
visit the [Dataset](/flutterbench/dataset) page.

</StoryChapter>

<StoryChapter number="03" title="Grading and scoring design" id="grading-scoring-design">

We run each task several independent times,
each from a clean workspace,
to account for nondeterministic model output.
The number of trials can vary between tasks and snapshots.

### Two-dimension evaluation rubric

Rather than reducing model performance to a pass/fail binary,
we score each trial on a normalized 0.0 to 1.0 scale
across two weighted dimensions:

<p class="formula">Result Score = (Outcome × 0.65) + (Quality × 0.35)</p>

<ScoreDimensions>

<DimensionCard title="1. Outcome" icon="check_circle" category="outcome" badge="65% weight">

Outcome measures whether the application compiles
and completely fulfills the functional requirements of the CUJ.

- **Automated test suites**: Unit, widget, and integration test executions.
- **Visual and interaction verification**: Golden file rendering comparisons
  and driver automation confirming UI responsiveness and layout constraints.
- **Scoring**: A score of `1.0` indicates that
  all requirements and assertions passed cleanly.

</DimensionCard>

<DimensionCard title="2. Quality" icon="code" category="quality" badge="35% weight">

Quality measures whether the implementation adheres to
production-grade engineering standards.

- **Static analysis and lints**: Measured with `dart analyze`
  using strict rules from `package:flutter_lints`
  and `package:dart_flutter_team_lints`.
- **Architectural adherence**: Evaluated using automated AST inspection
  and model-based rubrics graded against human-authored golden solutions.
- **Penalties**: The grader penalizes dead code, raw unchecked mutations,
  missing type annotations, and widget rebuild anti-patterns.

</DimensionCard>

</ScoreDimensions>

### Timed-out and errored trials

A trial that times out or hits an infrastructure error
never counts as a pass.
These trials are also excluded from a task's average
Outcome, Quality, and Result Score,
so those averages reflect only trials that ran to completion.

### Grader architecture

Three complementary verification tiers assign grades:

- **Code-based graders**: Hermetic terminal test runners
   executing deterministic tooling like `dart analyze` and `flutter test`
   in sandboxed runtime containers.
- **Model-based graders**: Multi-turn evaluation prompts
   with calibrated rubric checklists
   inspecting code style, maintainability, and naming conventions.
- **Golden solution verification**: AST diff comparison
   against human-verified reference implementations
   to confirm idiomatic patterns.

### Rollup metrics

The leaderboard aggregates task-level trials into these metrics:

<div class="table-wrapper">
<table class="rollup-metrics-table">
  <tbody>
    <tr>
      <td><strong>Average Result Score (%)</strong></td>
      <td><code>± SD</code></td>
      <td>Average Result Score = (Sum of Task Result Scores ÷ Total Tasks) × 100 (± Standard Deviation)</td>
    </tr>
    <tr>
      <td><strong>Pass^K (%)</strong></td>
      <td><code>pass^K</code></td>
      <td>Pass^K = (Tasks where every trial passed ÷ Total Tasks) × 100</td>
    </tr>
    <tr>
      <td><strong>Pass@K (%)</strong></td>
      <td><code>pass@K</code></td>
      <td>Pass@K = (Tasks where at least one trial passed ÷ Total Tasks) × 100</td>
    </tr>
    <tr>
      <td><strong>Avg Tokens</strong></td>
      <td><code>tokens</code></td>
      <td>Avg Tokens = Sum of each task's mean tokens across its trials (the tokens to run the full benchmark once)</td>
    </tr>
    <tr>
      <td><strong>Avg Cost</strong></td>
      <td><code>USD</code></td>
      <td>Avg Cost = Sum of each task's mean cost across its trials (the cost to run the full benchmark once)</td>
    </tr>
  </tbody>
</table>
</div>

A trial passes when its Outcome is `1.0`, regardless of Quality.
A passed trial can therefore have a Result Score below `1.0`.
Pass^K and Pass@K depend on how many trials each task ran:
fewer trials make Pass^K easier to reach and Pass@K harder.
The leaderboard ranks models by Average Result Score by default.

</StoryChapter>

<StoryChapter number="04" title="Limitations and caveats" id="limitations-caveats">

Flutter Bench provides a standardized assessment of agent performance,
but keep these caveats in mind when you interpret results:

- **Dataset contamination**: Leading foundation models
  are periodically trained on public GitHub repositories.
  Although task prompts and CUJs in Flutter Bench are novel and proprietary,
  foundational APIs (such as `StatefulWidget` or `AnimationController`)
  are ubiquitous in training corpora.
- **Cost and token variance**: Inference costs fluctuate
  based on vendor pricing models and prompt caching optimizations.
  Reported costs represent standard public API token rates
  at the time of evaluation.
- **Synthetic boundary conditions**: Real-world application engineering
  involves ambiguous stakeholder requests and legacy technical debt.
  Flutter Bench CUJs provide clear specifications,
  which might not capture an agent's ability
  to clarify underspecified human intent.
- **Platform-specific runtime nuances**: Benchmarks run
  on Linux and macOS build runners.
  Certain platform-specific features
  (such as native Android NDK code or iOS Metal shaders)
  are evaluated through abstraction layers
  rather than physical mobile device farms.

To review active agent scores, consult the [Flutter Bench leaderboard](/flutterbench).

</StoryChapter>

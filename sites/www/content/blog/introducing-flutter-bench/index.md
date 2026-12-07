---
title: "Introducing Flutter Bench"
description: >-
  AI benchmarks for writing Dart and Flutter code.
publishDate: 2026-12-10
author: 
 - mariam_hasnany
 - ericwindmill
coverImage:
  alt: ""
  url: images/blogheader.webp
category: deep-dive
layout: blog
---

# Introducing FlutterBench

Today, we're introducing [FlutterBench](https://flutter.dev/flutterbench), a
benchmark for evaluating how well AI coding agents build, debug, and maintain
Flutter and Dart applications. You can explore the live leaderboard, dataset
overview, and methodology details on
[flutter.dev/flutterbench](https://flutter.dev/flutterbench).

The data we collect will guide future decisions across the Flutter and Dart
ecosystem, including our tooling, documentation, packages, and even the SDK
itself. For Flutter developers—and anyone curious about building with Flutter in
the agentic era—FlutterBench answers the questions you're already asking: Which
models and agents write the best Flutter code? Which ones do it with the fewest
tokens and lowest cost? And where do agents still fall short building real-world
apps?

## **What are evals?**

If you haven't worked with evals before, an eval is an automated test for an AI
system that can be run repeatedly without real users in the loop.

Think of it like `flutter test`. When you write a unit or widget test, you know
the pattern: you pass in an input, run your code, and check the output with
`expect()`. An eval follows the same structure: you give an AI coding agent a
prompt and a project workspace, let it do the work, and run a grader to score
the result.

The difference is that AI coding agents are non-deterministic. Instead of
asserting something exact like `2 + 2 == 4`, we ask agents to complete realistic
development tasks and grade fuzzier questions like, "Does this feature actually
work?" and "Is this idiomatic Dart code?"

## **Why care about evals?**

Evals serve the same goal the Flutter team has always pursued: building the best
toolkit for creating great UIs. Developer experience has always been one of
Flutter's greatest strengths. As that definition expands to include agentic
coding, evals give us an objective way to measure progress and focus on
providing the best developer experience.

We built FlutterBench with two main goals in mind:

* **Inform developers with real data:** You shouldn't have to guess which agents
  and models deliver the best Flutter and Dart experience. FlutterBench gives
  you transparent, side-by-side results across quality, reliability, token
  usage, and cost on realistic tasks.  
* **Find knowledge gaps and close them:** Our top priority can be summed up
  simply: **find bad numbers**. There is little value in celebrating tasks that
  agents already ace. Surfacing where models struggle gives us concrete,
  actionable signals for what to build next—whether that's better AI skills, CLI
  and MCP tools, clearer docs, or feedback we can share directly with model
  teams to improve future releases.

## **How FlutterBench works**

Our evaluation system combines three core components:

* **A harness** to run agents in realistic, repeatable environments.  
* **A dataset** of real-world Flutter and Dart tasks.  
* **Scorers** to grade both functional correctness and code quality.

You can dive into the full technical specification on our [methodology
page](https://flutter.dev/flutterbench/methodology). Below is a high-level look
at how each piece works—and the design choices behind it.

### **Why the dataset  and scorers stay closed source**

Flutter is open source, so keeping FlutterBench's dataset and grading code
private isn’t a decision we take lightly. We're keeping the tasks, graders, and
golden reference solutions private for two main reasons:

* **Benchmark integrity:** If tasks, graders, or reference solutions are public,
  models can train on them or memorize the answers. Keeping them private
  prevents benchmark contamination so a high score reflects genuine Flutter
  capability rather than recall.  
* **Quality and scale:** Every task requires ongoing maintenance as Flutter,
  Dart, and packages evolve, and running full multi-trial evaluations across
  frontier models requires significant compute. Keeping the suite tightly
  curated ensures every task stays accurate and reliable.&nbsp;

Everything about *how* we evaluate stays open: we publish our methodology, our
canonical Critical User Journeys (CUJs), and high-level descriptions of every
task on [flutter.dev/flutterbench](https://flutter.dev/flutterbench).

### **The harness: Harbor and Kaggle**

We author our evaluation tasks using [Harbor](https://harborframework.com/), an
open-source framework designed for containerized agent evaluations. Harbor
provides isolated and reproducible testing environments, and allows us to mirror
a developer's setup inside Docker containers. Its language-agnostic verification
lets us write and maintain scoring logic directly in Dart alongside the rest of
our codebase.

To run these evaluations at scale across frontier models, we execute them on
[Kaggle](https://www.kaggle.com/). Kaggle provides the hosted infrastructure
necessary for large-scale evaluation runs, and access to GPUs. Kaggle also
provides a community, and we’ve published our performance results directly on
Kaggle's benchmarking platform as well as on flutter.dev.

For launch, we evaluate three major frontier model families across the CLI
coding agents Flutter developers use most:

* **Antigravity CLI** with the Gemini 4 family of models  
* **Claude Code** with the Claude 5 family of models  
* **Codex** with the GPT-6 family models

### **Task design**

For this initial launch, we are publishing **baseline** results—evaluating each
model and agent without specialized Flutter and Dart AI skills or MCP tools
loaded. Establishing a clean baseline first lets us see exactly where raw models
succeed or struggle, so we can build targeted AI tools to close those gaps and
measure the lift in future updates.

Two principles guide how we design every task:

* **Evals are integration tests, not unit tests.** A task doesn't test one
  isolated API in a vacuum. Our state management task, for example, doesn't just
  check that a provider is wired up—it tests how an agent handles state
  management inside the broader context of a real app and a real feature.  
* **Every task answers specific questions.** Together, the dataset is designed
  to answer four core questions:  
  * How well do models handle everyday inner-loop Flutter and Dart work in real
    apps?  
  * Do models follow current best practices for Flutter and the packages they
    use, or only produce code that runs?  
  * Where do models struggle most: understanding an existing codebase, using
    packages, integrating with platforms, or elsewhere?  
  * As we add targeted tooling post-launch, do our Dart and Flutter MCP tools
    and agent skills measurably improve results?

Before any task graduates into our core suite, human engineers audit initial
runs to catch false positives and false negatives and tune the graders until the
scores match human judgment.

### **Scoring and grading**

When designing our scoring methodology, our biggest challenge was balancing
functional correctness, code craftsmanship, and execution behavior without
introducing noisy signals.

Each trial is scored on a normalized 0.0 to 1.0 scale via a unified **Result
Score** across two weighted dimensions:

* **Outcome (65%):** Does the app compile, run without errors, pass unit,
  widget, integration, and golden tests, and satisfy the functional and visual
  requirements of the task?  
* **Quality (35%):** Does the code meet production engineering standards? We run
  `dart analyze` with strict lints (`flutter_lints`), check architectural health
  with [DCM (Dart Code Metrics)](https://dcm.dev/) to catch dead code, widget
  complexity, and memory leaks, verify project structure, and review adherence
  to modern, idiomatic Dart and [Effective
  Dart](https://dart.dev/effective-dart).

We also collect diagnostic telemetry on factors that may or may not matter to a
developer, depending on context, like execution smoothness and retry loops. For
example, should an agent be penalized because it had to retry many times? That
depends entirely on how the user feels about quality vs resources spent.  We
capture these critical execution signals as ungraded diagnostics rather than
forcing them into the primary Result Score.

#### **Leaderboard metrics**

On the leaderboard, we aggregate task-level trials into five metrics so you can
weigh capability, consistency, and cost together:

* **Average Score (% ± SD):** The mean Result Score (Outcome × 0.65 \+ Quality ×
  0.35) across all tasks, with standard deviation. This differentiates "almost
  complete" solutions from "completely wrong" ones, and is the default
  leaderboard sort.  
* **Pass^K(%):** The percentage of tasks where *every* trial passed (a trial
  passes only with a perfect 1.0 Outcome Score). This measures strict,
  production-ready consistency.  
* **Pass@K Rate (%):** The percentage of tasks where *at least one* trial passed
  out of K runs. This measures a model's capability ceiling—whether it can solve
  the task even if it isn't yet consistent.  
* **Avg Tokens and Avg Cost:** Mean token consumption and estimated USD cost per
  benchmark run. Most developers don't have infinite token budgets, so
  efficiency matters right alongside accuracy.

Trials that hit an infrastructure error never count as passes and are excluded
from score averages so averages reflect completed runs.

#### **Multi-run reliability**

Because LLMs are non-deterministic, we run every task 5 independent times from a
clean workspace. Five trials give us statistical confidence and let us separate
**capability** (Pass@5—can the model do it at all?) from **consistency**
(Pass^5—can you trust it to do it every time?).

#### **Panel of graders and humans in the loop**

No single grader can verify everything in a Flutter app. FlutterBench uses a
multi-tiered panel of graders:

* **Code-based deterministic graders:** Our primary source of truth. Fast Dart
  verification scripts run compilers, `flutter test`, `dart analyze`,
  [DCM](https://dcm.dev/) checks, and structural assertions inside the sandboxed
  container.  
* **Panel of LLM judges:** For qualitative checks that static tools can't
  verify—like driving the running app to inspect UI behavior, checking
  screenshots, or reviewing idiomatic Dart—we use a **panel of LLM judges**
  across multiple model families rather than relying on a single LLM judge.
  Using a panel reduces single-model bias and variance. Rather than asking a
  judge to invent an arbitrary 0-to-1 score, we use a BINEVAL (binary
  evaluation) rubric: decomposing criteria into concrete yes/no questions and
  aggregating the results into a calibrated score.  
* **Humans in the loop:** Expert Flutter and Dart engineers remain the ultimate
  authority. Humans author and review golden reference solutions, calibrate
  automated graders during task audits, and inspect the agent trajectories
  captured in our diagnostic telemetry to perform root-cause analysis when
  models fail.

#### **Diagnostic telemetry**

Alongside the Result Score, we capture rich **diagnostic telemetry** that is
deliberately excluded from pass/fail scoring—including token usage, expected vs.
actual tool calls, failed tool calls, and full agent trajectories. Separating
telemetry from the Result Score avoids penalizing harder tasks that naturally
take more steps, while giving our team the exact data we need to diagnose
failure loops and design better tools, diagnostics, and documentation.

## **What's next**

In the future, we hope to expand FlutterBench. We’re exploring:

* **Benchmarks that test our AI plugins**, like our skills, custom agents, and
  MCP server.&nbsp;  
* **Expanding the dataset** based on our canonical CUJ list.&nbsp;  
* **Targeting** **additional models and agents** from additional providers.

## **Review the results**

We built FlutterBench to move the entire Flutter and Dart ecosystem forward, and
we'd love your input as it evolves:

* **Explore the results:** Check out the live leaderboard, dataset, and full
  methodology at [flutter.dev/flutterbench](https://flutter.dev/flutterbench)
  and on [Kaggle](https://www.kaggle.com/).  
* **Suggest a CUJ:** Is there a real-world Flutter or Dart workflow where your
  AI coding agent consistently stumbles? Review our [CUJ
  list](https://docs.flutter.dev/ai/flutter-bench/cujs) and tell us what we
  should evaluate next.

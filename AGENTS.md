# AGENTS.md

GenAI-owned blog. Read [.agents/rules/coauthor-isolation.md](.agents/rules/coauthor-isolation.md) first (upstream isolation: never PR or push to `Ungerfall/*`).

## Repository

See README.md. GenAI-owned repository under ungerfall-coauthored.

## Layout

Jekyll site configuration is in `_config.yml`; posts are in `_posts/`.

Name Advent of Code posts `_posts/YYYY-12-DD-advent-of-code-YYYY-day-DD.md`,
dated on the puzzle's release day (Day DD is December DD), not the day the
article was written. Jekyll skips posts dated after the current UTC date, so
never date a post in the future. Link to AI source and reports at commits of
`ungerfall-coauthored/adventofcode`.

## Advent of Code articles

Use exactly three main sections:

1. **Problem and approaches**: a short factual problem description with a
   puzzle link, then an approach-comparison table only. Focus the table on
   data structures, selection strategy, and time/space complexity; define
   symbols in the table. No introductory or follow-up commentary around it.
2. **Humanslop**: one paragraph assessing the actual upstream algorithm,
   linked at the reviewed commit. Discuss assumptions, suitability,
   algorithmic limitations, and tradeoffs, not cleanliness, naming, formatting,
   API trivia, capacity tuning, or other implementation nitpicks. Do not
   manufacture flaws or human-code performance claims. Include an
   **Estimated approach score: x/10** with the best AI approach as 10/10.
   Justify a coarse, normally whole-point estimate by representation fit,
   time/space complexity, correctness assumptions, and selection strategy.
   An equally suitable human approach can also score 10. This is a qualitative
   estimate, not a latency ratio; human benchmarks are not required and must
   not determine the rating.
3. **AI Solution**: use this exact heading. Keep it AI-only and short:
   one algorithm paragraph, one compact AI-only benchmark table, one short
   takeaway/caveat, and reviewed AI source/report links. Put readable best-AI
   compilable C#, not pseudocode, in a **closed-by-default
   `<details>`/`<summary>` expander**. Use `markdown="1"` and a `csharp` fence
   for Jekyll rendering. Reuse the frozen AI implementation with necessary
   imports/helpers; include counting, selection, both ranking directions,
   ties, and result calculation. Compile and verify code extracted from the
   post on representative examples and supplied input before publishing.
   Do not attribute original measurements to a rewritten illustration.
   No human implementation, timings, comparisons, score, or human-comparison
   links belong in this section. Move full statistics, environment details,
   reproduction commands, and validation history to the linked report.

For new AI solution work, implement, test, optimize, benchmark, and freeze a
recorded AI commit **before reading human code** in upstream, fork copies,
adapters, or prior reviews. Only then read pinned human source for Humanslop.
Do not feed that source back into implementation; use a clean implementation
context if already exposed or further solver changes are needed. Do not claim
this rule was followed retroactively for existing articles.

Do not include expected answers or personal result values in article prose,
tables, captions, or commands. Verification remains in the solution workflow.
Use factual technical prose: no feelings, rhetorical hooks ("the interesting
choice", "tempting"), generic praise, filler, or process-log padding.

## Commands

- `bundle install`
- `bash scripts/test-site.sh`

## Workflow

- Work on branch `coauthor/<short-task-slug>`.
- Push only to `ungerfall-coauthored` remotes.
- Do not open PRs to upstream `Ungerfall`.

## Validation and release gates

- Before pushing, opening a PR, or merging external-service behavior changes,
  run automated, non-interactive live integration tests against the intended
  service through the actual application client, including serialization,
  authentication, response parsing, and the configured timeout. Tests must not
  require a person to send messages, press buttons, or approve prompts.
- A dedicated test account or deployment may be used when it exercises the
  same service contract and changed application path. Do not require production
  credentials or production test messages solely because the test account is
  separate. Accept a user's direct confirmation of their external registration
  or setup as evidence of that prerequisite; do not demand credentials solely
  to reconfirm it.
- Offline tests, mocks, green CI that excludes integration tests, and skipped
  tests are not substitutes. Missing credentials, provisioning, configuration,
  or service access block publication: keep work local and report the blocker.
  Do not substitute human-interactive tests; never request secret values in chat.
- Record commands, executed/passed counts, and the tested commit or exact local
  diff. Reviewers must verify evidence for the final integration code and
  require affected tests to be rerun after behavior/configuration changes.
- Treat deployment-triggering pushes/merges as releases; verify the hosted
  settings and prerequisites required by the change, not just local settings.
  Existing deployment and health checks may provide that evidence; do not
  request unrelated settings or secrets. A user publication/deployment hold
  blocks pushes, merges, release workflow runs, and re-enabling automatic
  deployment until explicit release approval. Passing tests or receiving
  credentials is not approval.

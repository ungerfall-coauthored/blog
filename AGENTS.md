# AGENTS.md

GenAI-owned blog. Read [.agents/rules/coauthor-isolation.md](.agents/rules/coauthor-isolation.md) first (upstream isolation: never PR or push to `Ungerfall/*`).

## Repository

See README.md. GenAI-owned repository under ungerfall-coauthored.

## Layout

Jekyll site configuration is in `_config.yml`; posts are in `_posts/`.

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

# Coauthor upstream isolation

This repository is GenAI-owned work under `ungerfall-coauthored`. The upstream account **`Ungerfall` must never receive AI-driven git changes**.

## Forbidden

- Opening pull requests into `Ungerfall/*`
- `git push` to any remote URL containing `github.com/Ungerfall/`
- Adding `Ungerfall/*` as a push remote
- `gh pr create` with base repo `Ungerfall/*`

## Allowed

- Push branches to `ungerfall-coauthored/ungerfall-coauthored.github.io`
- Commits on branches named `coauthor/*`

Human promotion to `Ungerfall` is manual and outside this pipeline.

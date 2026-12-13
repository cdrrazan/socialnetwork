# CLAUDE.md

Project instructions for Claude Code. This repo is kept to a production-grade standard. Follow everything here unless Rajan says otherwise in the session.

> Keep this file short and current. When a command or convention changes, update this file in the same commit. Personal, uncommitted overrides go in `CLAUDE.local.md` (gitignored).
>
> *Template source: `~/.claude/templates/CLAUDE.md`. Its rules mirror `~/.claude/rules/dev.md`; change both together.*

## Project

- **Name:** DevStory (originally *Coders Sanjal*)
- **What it is:** a social network for developers (blog, Q&A forum, follows, private messages, activity feed), built in 2017 as a final-year project and rebuilt in 2026
- **Repo:** `cdrrazan/socialnetwork` · **Visibility:** public
- **Stack:** Ruby 4.0 (3.3+ supported) · Rails 8.1 · MySQL 8.0.16+ / 8.4 · Hotwire (Turbo + Stimulus, import maps, no Node) · Bootstrap 5.3 via Sprockets/dartsass · Solid Queue/Cache/Cable · Devise · Pundit · ActiveAdmin · RSpec
- **Live / demo:** none
- **Author:** Rajan Bhattarai (@cdrrazan) · github@rajan.dev

## Where planning lives

- **Tickets:** GitHub issues

## Commands

All commands need a running MySQL with the `socialnetwork` user (see `docker/mysql/init.sql` and README → Getting started), and Chrome/Chromium for system specs.

```bash
bin/setup                       # install gems, prepare DB, start the server (--skip-server to skip)
bin/dev                         # run locally on :3000
bin/rspec                       # full suite; fails below 100% line/branch coverage
bin/rspec spec/models/post_spec.rb:42   # one file or line
bin/rubocop                     # lint (rubocop-rails-omakase)
bin/rubocop -a                  # safe autocorrect
bin/brakeman                    # security scan
bin/bundler-audit               # gem vulnerabilities
bin/importmap audit             # JS package vulnerabilities
bin/ci                          # everything CI runs (config/ci.rb)
bin/rails data:audit            # report rows that break data rules
bin/rails data:reset_counters   # rebuild counter caches
script/rehearse_upgrade         # upgrade a 2017-style DB and compare with db/schema.rb
bin/jobs                        # Solid Queue worker (production)
```

## Repo-specific notes

- **Coverage is enforced at 100%** (lines and branches, SimpleCov). Every new branch of logic needs a spec.
- **MySQL only.** Migrations must run from scratch and reproduce `db/schema.rb` exactly (CI checks with `git diff --exit-code db/schema.rb`). Schema rules (NOT NULL, foreign keys, CHECK constraints) are mirrored by model validations.
- **2017 installs upgrade in place.** Schema changes must keep `script/rehearse_upgrade` passing; read `doc/UPGRADING.md` first.
- Deep docs live in `doc/` (Rails convention), not `docs/`: `architecture.md`, `recommendations.md`, `UPGRADING.md`. Configuration and deployment are documented in the README.
- UI changes: regenerate the README screenshots with `node script/screenshots.js`.

## How to work in this repo

1. **TDD for all Ruby/Rails work, with RSpec.** Write the failing spec first, then the implementation, then refactor. No feature or bug fix lands without a spec.
2. **Before finishing any task:** tests pass, the linter is clean, and docs are updated (README, `doc/`, CHANGELOG `Unreleased`, `.env.example`) if behaviour, config or commands changed.
3. **Commit only when Rajan asks** ("commit", "commit this"; an approved `/rsynk-dev-ship` plan counts), then in small, atomic commits. If Rajan says "don't commit", "I'll commit" or "review only", leave changes unstaged and hand back suggested commit messages instead. One concern per commit, using Conventional Commits:
   `feat:` `fix:` `refactor:` `test:` `docs:` `style:` `chore:` `build:` `ci:` `perf:`
   Example: `feat(forum): add question search`
4. **Branches:**
   - **Base branch:** `develop` if it exists on origin, else `main`. Flow: feature → `develop` → `main`.
     `BASE=$(git ls-remote --exit-code --heads origin develop >/dev/null 2>&1 && echo develop || echo main)`
   - **Never commit directly to `develop` or `main`.** Always: create branch → commit → push → open a PR into `$BASE`. Only exception: Rajan explicitly says "commit to main" (or "straight to main"); then commit and push to `main` that one time.
   - **Branch name:** `type/TICKET-desc` (e.g. `fix/42-avatar-upload`), or `type/desc` when there's no ticket. `type` is the Conventional Commit type.
   - **Push and PRs need Rajan's OK.** Never force-push, never merge a PR.
5. **Ask before:** adding a dependency, changing the DB schema in a destructive way, changing public routes/env var names, or any architectural change.
6. **Lead with one recommendation** and its reason; Rajan confirms decisions that shape scope or structure.
7. **Don't guess.** If context is missing, ask. Never invent URLs, credentials, version history or features in docs.

## Code standards

### Naming

- **Ruby:** `snake_case` methods/variables/files · `CamelCase` classes/modules · `SCREAMING_SNAKE_CASE` constants · predicates end in `?` · dangerous methods end in `!` · file paths match constants (Zeitwerk).
- **Rails:** RESTful actions (add a new controller rather than a custom action) · plural controllers/tables, singular models · suffix `*Job`, `*Mailer`; plain service objects live in `app/services` (`PostRecommender`, `DataAudit`) · Stimulus controllers `snake_case_controller.js` → `data-controller="kebab-case"`.
- **JS:** `camelCase` functions/variables · `UPPER_SNAKE_CASE` constants.
- **Names should say what something is or does.** No abbreviations except well-known ones (`id`, `url`, `html`).

### Comments and docs in code

- **YARD** on every class, module and public method: a summary line, plus `@param`, `@return`, `@raise`, and `@example` for non-obvious public APIs. Controller actions name their verb and path.
- **Inline comments explain *why*, not *what*:** business rules, workarounds, edge cases, non-obvious decisions. No noise comments. No commented-out code; git history keeps it.
- When you change code, update its comments in the same commit.

### Rails conventions

- Follow Rails conventions unless there's a strong reason not to. Prefer explicit over clever.
- Fat models, skinny controllers. Business logic lives in models (split with concerns when a model grows); controllers only coordinate. Authorization goes through Pundit policies in `app/policies`.
- Use Hotwire/Turbo (Turbo Frames/Streams + Stimulus) for interactivity before reaching for React. JavaScript is pinned with import maps (`bin/importmap pin`), no Node build.
- Never raw SQL when ActiveRecord works.
- Queries that get reused go in scopes. Avoid N+1s: use `includes`/`preload` and counter caches; specs assert query counts where it matters.
- Background work goes in jobs that are idempotent and safe to retry.
- Migrations must be reversible. Don't edit a migration that has already been merged; write a new one.
- Secrets live in ENV (`SECRET_KEY_BASE`, `DB_PASSWORD`, reCAPTCHA keys). Never commit them. Every ENV key goes in `.env.example` and the README configuration table.

## Required repo files

Keep all of these present and accurate.

| File | Purpose |
|---|---|
| `README.md` | Badges (real ones only), overview, features, screenshots, tech stack, architecture (Mermaid), configuration, deployment, contributing, credits |
| `LICENSE` | Not chosen yet: pending Rajan's decision (2017 code has other authors) |
| `CONTRIBUTING.md` | Setup, branching, commit style, code style, tests |
| `CODE_OF_CONDUCT.md` | Contributor Covenant v2.1, contact github@rajan.dev |
| `SECURITY.md` | Supported versions, private reporting |
| `CHANGELOG.md` | Keep a Changelog. Add entries under `Unreleased` as you go. |
| `.github/PULL_REQUEST_TEMPLATE.md` | Summary, type, checklist |
| `.github/ISSUE_TEMPLATE/` | Bug/feature issue forms |
| `.github/CODEOWNERS` | `* @cdrrazan` |
| `.github/workflows/ci.yml` | Brakeman, bundler-audit, importmap audit, RuboCop, RSpec matrix, upgrade rehearsal |
| `.github/dependabot.yml` | Weekly, grouped minor/patch, open-PR limit 5, bundler + GitHub Actions |
| `.editorconfig`, `.gitignore`, `.gitattributes` | Consistent formatting and line endings |
| `.ruby-version` | Pinned runtime (4.0.6) |
| `.env.example` | Every ENV key with no values, each commented |
| `doc/` | `architecture.md`, `recommendations.md`, `UPGRADING.md` |

## Definition of done

- [ ] Specs written first (RSpec) and passing, coverage still 100%
- [ ] `bin/rubocop` clean
- [ ] Public methods/classes documented (YARD)
- [ ] README / `doc/` / `.env.example` updated if behaviour, config or commands changed
- [ ] `CHANGELOG.md` `Unreleased` entry added for user-facing changes
- [ ] Atomic Conventional Commits, no secrets committed
- [ ] CI green

## Never

- Commit secrets, `.env`, `config/master.key`, or credentials keys
- Force-push, or commit directly to `develop` / `main` (unless Rajan explicitly says "commit to main")
- Mix unrelated changes in one commit
- Add dependencies without asking
- Write placeholder images, fake badges, or invented docs content
- Rename routes, DB columns or env vars without explicit approval
- Start, stop or restart the app, servers, Docker or background processes unless asked

# Contributing to DevStory

Thanks for wanting to improve DevStory. This guide covers everything you need
to get a change from your machine into a merged pull request.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
Found a security problem? Please don't open an issue: see
[SECURITY.md](SECURITY.md).

## Setting up

You need Ruby 3.3 or newer (4.0 is the default, see `.ruby-version`),
MySQL 8.0.16+ and Chrome or Chromium for the system specs. The
[Getting started](README.md#getting-started) section of the README has the
full walkthrough, including the MySQL user the app expects.

```bash
git clone https://github.com/cdrrazan/socialnetwork.git
cd socialnetwork
cp .env.example .env      # adjust the DB_* values if needed
bin/setup                 # installs gems, prepares the database, starts the server
```

`bin/setup --skip-server` does the same without starting the server; `bin/dev`
starts it later.

## Branches

- Branch from `main` (or `develop`, if it exists) and open your pull request
  back into it.
- Name branches `type/short-description`, or `type/TICKET-short-description`
  when there is an issue for it. `type` is one of the commit types below.
  Examples: `feat/forum-search`, `fix/42-avatar-upload-crash`.

## Commits

Use [Conventional Commits](https://www.conventionalcommits.org/), one concern
per commit:

| Type | For |
|---|---|
| `feat` | A new feature |
| `fix` | A bug fix |
| `refactor` | Code changes that neither fix a bug nor add a feature |
| `test` | Adding or fixing specs |
| `docs` | README, `doc/`, code comments |
| `style` | Formatting only (RuboCop autocorrect) |
| `perf` | Performance improvements |
| `build` | Gems, tool versions, Dependabot |
| `ci` | GitHub Actions |
| `chore` | Everything else (config, templates) |

Example: `fix(posts): keep the tag list when a post fails validation`.

## Code style

The project uses [`rubocop-rails-omakase`](https://github.com/rails/rubocop-rails-omakase)
(configured in `.rubocop.yml`):

```bash
bin/rubocop        # check
bin/rubocop -a     # safe autocorrect
```

Naming follows standard Ruby and Rails conventions:

- `snake_case` methods, variables and files; `CamelCase` classes and modules;
  `SCREAMING_SNAKE_CASE` constants.
- Predicate methods end in `?`, methods that raise or mutate in place end in `!`.
- File paths match constant names (Zeitwerk).
- RESTful controller actions, plural controllers and tables, singular models.
- Stimulus controllers are `snake_case_controller.js` and used as
  `data-controller="kebab-case"`.

Document classes and public methods with [YARD](https://yardoc.org/) comments.
Inline comments explain *why*, not *what*.

## Tests

Every change comes with specs (RSpec). Write the failing spec first where you
can.

```bash
bin/rspec                                   # whole suite, with coverage
bin/rspec spec/models/post_spec.rb:42       # one file or line
HEADLESS=false bin/rspec spec/system        # watch system specs in Chrome
```

The suite enforces **100% line and branch coverage** on every full run, so a
change without specs will fail.

`bin/ci` runs everything CI runs: setup, RuboCop, bundler-audit, importmap
audit, Brakeman, RSpec, the seed check, the data audit and the 2017 upgrade
rehearsal.

## Pull requests

1. Keep the pull request focused on one change.
2. Run `bin/ci` (or at least `bin/rspec` and `bin/rubocop`) before pushing.
3. Update the docs when behaviour, configuration or commands change: the
   README, `doc/`, `.env.example` and the `Unreleased` section of
   [CHANGELOG.md](CHANGELOG.md).
4. If you change the UI, regenerate the screenshots with
   `node script/screenshots.js`.
5. Fill in the pull request template. CI must be green before review.

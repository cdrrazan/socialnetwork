# Security Policy

## Supported versions

DevStory has no numbered releases. Security fixes land on the default branch
(`main`) only.

| Version | Supported |
|---|---|
| `main` (Rails 8.1, Ruby 3.3+) | ✅ |
| 2017 Rails 5 code (git history) | ❌ |

## Reporting a vulnerability

Please **don't open a public issue** for a security problem. Report it
privately instead, either:

- through GitHub's
  [private vulnerability reporting](https://github.com/cdrrazan/socialnetwork/security/advisories/new), or
- by email to **github@rajan.dev**.

Include what you found, the steps to reproduce it, and the impact you expect.
You'll get a reply within a few days. Once a fix is ready it is released on
`main` and you'll be credited in the advisory unless you'd rather not be.

## What's already checked

Every push and pull request runs Brakeman (static analysis),
bundler-audit (known gem vulnerabilities) and `bin/importmap audit`
(JavaScript packages). Dependabot opens weekly updates for gems and GitHub
Actions.

---
name: github-pr-flow
description: "End-to-end pull request creation and management using GitHub CLI (gh pr). Enforces clean topic branching, diff validation, Sentry/Google-grade PR descriptions, and auto-linking issues."
risk: safe
category: developer-tools
tags: [github, pull-request, pr, gh, code-review]
---

# GitHub Pull Request Flow (`gh pr`)

Operational standards and automated workflows for preparing, drafting, opening, and managing Pull Requests using the GitHub CLI (`gh`).

## When to Use This Skill
- Preparing to open a new Pull Request for a feature, bug fix, refactor, or documentation change.
- Crafting clear, structured PR descriptions that explain the *why*, *what*, and reviewer context.
- Linking issues to PRs for automatic closure upon merging.
- Managing draft PR status, requesting reviews, and updating PR metadata.

---

## 1. Pre-PR Checklist & Branch Verification

Never open a PR blindly. Always verify local git state and diff:

### Step 1: Check Working Tree & Branch
```bash
# Verify no uncommitted changes remain
git status --short

# Detect default branch of the remote repository
BASE_BRANCH=$(gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name')
echo "Base branch is: $BASE_BRANCH"

# Ensure your topic branch is rebased on latest upstream base
git fetch origin "$BASE_BRANCH"
git rebase "origin/$BASE_BRANCH"
```

### Step 2: Inspect the Exact Diff
```bash
# Verify commit list
git log "origin/$BASE_BRANCH"..HEAD --oneline

# Verify complete net diff
git diff "origin/$BASE_BRANCH"...HEAD --stat
```

---

## 2. PR Title & Conventional Format

Follow Conventional Commits for PR titles. This standardizes automated changelog generation and squash merges:

| Type | Format Example | Purpose |
| :--- | :--- | :--- |
| `feat` | `feat(auth): add OAuth2 refresh token rotation` | New feature or capability |
| `fix` | `fix(database): resolve deadlock in connection pool` | Bug fix |
| `refactor` | `refactor(parser): extract AST visitor to separate module` | Code restructuring without behavior change |
| `perf` | `perf(query): add index on tenant_id column` | Performance improvement |
| `docs` | `docs(readme): add installation guide for Windows` | Documentation updates |
| `test` | `test(api): add integration tests for user registration` | Adding or updating tests |
| `chore` | `chore(deps): bump vite from 5.1 to 5.4` | Build tools, dependencies, CI |

---

## 3. PR Description Template (Sentry & Google Style)

Every PR should answer:
1. **What** changed?
2. **Why** is it being changed?
3. **How** was it tested?
4. **Which issue** does it close?

```markdown
## Summary
A concise 1-2 sentence overview of the change and its primary objective.

## Motivation & Context
Why is this change necessary? What problem does it solve? If applicable, describe alternative approaches considered and why this design was chosen.

## Key Changes
- **Module A**: Added support for token rotation.
- **Module B**: Updated error handling to retry on 429 status codes.
- **Tests**: Added unit tests covering expiration edge cases.

## Issue Linking
Fixes #123
(Use `Fixes #...` or `Closes #...` to auto-close upon merge, or `Refs #...` to link without closing).

## Testing & Verification
- [x] Unit tests pass locally (`pytest` or `npm test`)
- [x] Lint & type check pass (`ruff check`, `mypy`, or `eslint`)
- [x] Manual verification: Tested with invalid credentials and confirmed 401 response.
```

---

## 4. Creating the Pull Request

### Step 1: Push Branch to Remote
```bash
git push -u origin HEAD
```

### Step 2: Open PR via `gh pr create`

#### Opening as Draft (Recommended for WIP or Early Feedback):
```bash
gh pr create \
  --draft \
  --title "feat(cache): implement Redis key invalidation" \
  --body-file pr_body.md \
  --base "$BASE_BRANCH"
```

#### Opening Ready for Review:
```bash
gh pr create \
  --title "fix(cli): resolve path separator bug on Windows" \
  --body-file pr_body.md \
  --base "$BASE_BRANCH" \
  --reviewer "reviewer-username" \
  --label "bug,ready-for-review"
```

---

## 5. Post-Creation Operations

### Mark Draft PR as Ready for Review
```bash
gh pr ready <pr-number>
```

### Update Existing PR Title or Description
```bash
# Update title
gh pr edit <pr-number> --title "feat(cache): updated title"

# Update body from a file
gh pr edit <pr-number> --body-file updated_pr_body.md

# Add reviewers or assignees
gh pr edit <pr-number> --add-reviewer "colleague" --add-assignee "@me"
```

### View CI / Checks Status
```bash
gh pr checks <pr-number>
```

---

## Golden Rules
1. **Keep PRs focused**: One logical change per PR. Avoid bundling unrelated refactors into a feature PR.
2. **Never push secret keys or environment tokens** in PRs or test mocks.
3. **Verify CI**: Ensure GitHub Actions checks pass before requesting final review.

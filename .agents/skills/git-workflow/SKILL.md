---
name: git-workflow
description: "Standard Git branching, rebasing, and commit workflow for open-source and team projects. Enforces Conventional Commits, clean history, GitHub Flow, and conflict resolution."
risk: safe
category: developer-tools
tags: [git, github, git-flow, conventional-commits, rebase]
---

# Git Workflow & Standards

Engineering standards for branching, commit hygiene, rebasing, and version control collaboration in modern open-source repositories.

## When to Use This Skill
- Starting new feature or bugfix branches in a repository.
- Structuring conventional commit messages (`feat:`, `fix:`, `refactor:`, etc.).
- Synchronizing local branches with upstream remote changes via rebase.
- Resolving merge conflicts cleanly without cluttering commit history.
- Using Git worktrees for parallel branch development.

---

## 1. Branching Strategy: GitHub Flow

For most open-source and continuous delivery projects, **GitHub Flow** is standard:
- `main` (or `master`) is always stable, passing CI, and deployable.
- All development happens in descriptive, short-lived topic branches branched from `main`.
- Merge into `main` strictly through reviewed and tested Pull Requests.

### Branch Naming Conventions
Use clear prefix categories:
- `feat/<short-description>`: New features (e.g., `feat/jwt-auth`, `feat/export-csv`)
- `fix/<short-description>`: Bug fixes (e.g., `fix/null-pointer-parser`, `fix/windows-path`)
- `refactor/<short-description>`: Code restructuring (e.g., `refactor/api-handlers`)
- `docs/<short-description>`: Documentation changes (e.g., `docs/getting-started`)
- `chore/<short-description>`: Tooling, dependencies, CI (e.g., `chore/bump-deps`)

### Creating a Fresh Topic Branch
```bash
# Ensure main is up to date
git checkout main
git pull origin main

# Create and switch to new branch
git checkout -b feat/add-metrics-endpoint
```

---

## 2. Conventional Commits Standard

Every commit message must communicate **what** changed and **why** without requiring a full diff inspection.

### Format
```
<type>(<optional scope>): <imperative subject in present tense>

[optional body explaining motivation and technical decisions]

[optional footer(s), e.g. Fixes #123, BREAKING CHANGE: ...]
```

### Commit Types
- `feat`: A new user-facing feature or API capability
- `fix`: A bug fix
- `refactor`: Code change that neither fixes a bug nor adds a feature
- `perf`: A code change that improves performance
- `docs`: Documentation changes only
- `test`: Adding missing tests or correcting existing tests
- `chore`: Changes to build process, dependency updates, or auxiliary tools

### Rules for Commit Messages
1. **Imperative Mood**: Use "Add..." not "Added..." or "Adds...". Use "Fix..." not "Fixed...".
2. **50-character Subject**: Keep the first line concise (≤ 50-72 chars). Do not end with a period.
3. **Why-Focused Body**: If a body is included, explain *why* the change was made, not line-by-line mechanics.

### Example Commits
```bash
# Good feature commit
git commit -m "feat(storage): support S3 compatible storage backend" \
  -m "Allows users to configure MinIO or Cloudflare R2 alongside AWS S3."

# Good bugfix commit
git commit -m "fix(parser): handle trailing commas in JSON config" \
  -m "Prevents syntax error crashes when users include trailing commas in configuration files."
```

---

## 3. Keeping Branches Updated via Rebase

Avoid dirty merge commits (`Merge branch 'main' into feat/...`) in your topic history. Instead, use rebase:

```bash
# Fetch latest changes from remote
git fetch origin main

# Rebase your current topic branch onto latest origin/main
git rebase origin/main

# If conflicts occur:
# 1. Edit conflicted files to resolve marks (<<<<<<, ======, >>>>>>)
# 2. Stage resolved files: git add <resolved-file>
# 3. Continue rebase: git rebase --continue
# (Or abort safely if needed: git rebase --abort)

# Push updated branch safely
git push --force-with-lease origin HEAD
```

> **Warning**: NEVER force push to shared branches like `main` or `develop`. Use `--force-with-lease` exclusively on your personal topic branches.

---

## 4. Interactive Rebase (History Cleanup)

Before opening a PR, clean up noisy "wip", "fix typo", or "oops" commits:

```bash
# Rebase the last N commits
git rebase -i HEAD~3
```

In the interactive editor:
- `pick`: Keep commit as-is
- `squash` (or `s`): Meld commit into previous commit
- `reword` (or `r`): Edit commit message
- `drop` (or `d`): Remove commit

---

## 5. Working with Git Worktrees (Zero Context-Switching)

When you need to work on a hotfix without switching branches and resetting your current workspace:

```bash
# Create a new working directory for another branch
git worktree add ../hotfix-folder main -b fix/urgent-patch

# Switch to the folder, work and commit
cd ../hotfix-folder
# ... make changes ...

# Once merged and done, remove the worktree
cd ../original-folder
git worktree remove ../hotfix-folder
```

---
name: github-actions-cicd
description: "Design, author, and troubleshoot GitHub Actions CI/CD workflows. Covers automated testing, matrix builds, release automation, security hardening, and debugging failed runs."
risk: safe
category: devops
tags: [github-actions, cicd, devops, testing, workflows]
---

# GitHub Actions CI/CD Framework

Best practices, templates, and troubleshooting runbooks for building continuous integration and continuous delivery (CI/CD) pipelines on GitHub.

## When to Use This Skill
- Creating new automated test, lint, and build workflows for open-source repositories.
- Setting up test matrices across operating systems (Ubuntu, Windows, macOS) and runtime versions.
- Hardening workflow security (minimal permissions, immutable action pinning, secrets management).
- Diagnosing and debugging failed workflow runs using GitHub CLI (`gh run`).

---

## 1. Production CI Template

Create `.github/workflows/ci.yml`:

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
  workflow_dispatch:

# Enforce least-privilege token permissions by default
permissions:
  contents: read

jobs:
  lint-and-typecheck:
    name: Lint & Type Check
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: "pip"

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install ruff mypy -r requirements.txt

      - name: Run Ruff Linter
        run: ruff check .

      - name: Run Mypy Type Checker
        run: mypy src/

  test-matrix:
    name: Test (${{ matrix.os }} - Python ${{ matrix.python-version }})
    needs: lint-and-typecheck
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-latest, windows-latest]
        python-version: ["3.11", "3.12"]

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Python ${{ matrix.python-version }}
        uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python-version }}
          cache: "pip"

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install pytest pytest-cov -r requirements.txt

      - name: Run Test Suite
        run: pytest --cov=src --cov-report=xml tests/

      - name: Upload Test Coverage
        if: matrix.os == 'ubuntu-latest' && matrix.python-version == '3.12'
        uses: actions/upload-artifact@v4
        with:
          name: coverage-report
          path: coverage.xml
          retention-days: 7
```

---

## 2. Security Hardening Checklist

When authoring GitHub Actions workflows, adhere strictly to security best practices:

1. **Least-Privilege Permissions**:
   Always declare explicit top-level `permissions:` block. Avoid using default write access.
   ```yaml
   permissions:
     contents: read
   ```
2. **Never Pass Untrusted Input to `run:` Scripts**:
   Avoid injecting `${{ github.event.issue.title }}` directly into bash commands. Pass inputs via environment variables instead:
   ```yaml
   # INSECURE (Subject to Script Injection):
   # run: echo "${{ github.event.issue.title }}"

   # SECURE:
   env:
     ISSUE_TITLE: ${{ github.event.issue.title }}
   run: echo "$ISSUE_TITLE"
   ```
3. **Pin Third-Party Actions**:
   In production environments, pin actions by commit SHA rather than floating tags:
   ```yaml
   uses: actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11 # v4.1.1
   ```
4. **Environment Secrets Protection**:
   Use GitHub Environments with required reviewers for production deployments.

---

## 3. Debugging Failed Workflows via `gh run`

When a workflow fails, diagnose it systematically from the terminal:

```bash
# 1. List recent runs
gh run list --limit 5

# 2. View failed run overview
gh run view <run-id>

# 3. View failure logs directly in terminal
gh run view <run-id> --log-failed

# 4. Rerun failed jobs after fixing configuration or code
gh run rerun <run-id> --failed
```

---

## 4. Manual Workflow Dispatch (`workflow_dispatch`)

Trigger workflows manually with parameters:
```bash
gh workflow run ci.yml --ref main
# Or with inputs:
gh workflow run deploy.yml -f environment=staging -f dry_run=true
```

---
name: github-cli
description: "Master GitHub CLI (gh) workflows for repository management, inspecting issues/PRs, monitoring GitHub Actions runs, querying GitHub GraphQL/REST APIs, and executing CLI automation."
risk: safe
category: developer-tools
tags: [github, gh, git, cli, devops]
---

# GitHub CLI (`gh`) Automation & Workflows

A comprehensive guide and reference skill for orchestrating GitHub operations using the official GitHub CLI (`gh`).

## When to Use This Skill
- Working with GitHub repositories, issues, pull requests, releases, and workflow runs via command line.
- Debugging failed CI/CD GitHub Actions pipelines directly from the terminal.
- Querying GitHub REST or GraphQL APIs using `gh api` with JSON/jq filtering.
- Managing repository secrets, variables, or environment configurations.

---

## 1. Authentication & Status Verification

Always verify current authentication status before performing operations:

```bash
gh auth status
```

To switch or inspect active account token scopes:
```bash
gh auth status -t
```

---

## 2. Repository Operations

### Create a New Repository
```bash
# Create a public repository from scratch
gh repo create <repo-name> --public --description "Project description" --clone

# Create a private repository
gh repo create <repo-name> --private --description "Project description"

# Push existing local folder as a new remote repository
gh repo create <repo-name> --public --source=. --remote=origin --push
```

### Clone and Fork
```bash
# Clone a repository
gh repo clone owner/repo

# Fork and clone locally
gh repo fork owner/repo --clone
```

### View Repository Details
```bash
# View summary in terminal
gh repo view owner/repo

# View default branch name
gh repo view --json defaultBranchRef --jq '.defaultBranchRef.name'
```

---

## 3. Pull Request Management

### List & View PRs
```bash
# List open PRs
gh pr list --state open --limit 10

# View PR details
gh pr view <pr-number>

# View PR diff
gh pr diff <pr-number>

# Checkout PR locally to test
gh pr checkout <pr-number>
```

### Check CI Status on a PR
```bash
# View status checks for a PR
gh pr checks <pr-number>

# Watch checks until complete
gh pr checks <pr-number> --watch
```

---

## 4. GitHub Actions & CI Debugging

When a PR or commit triggers a failed workflow, use this sequential triage workflow:

### Step 1: List Recent Runs
```bash
gh run list --limit 10
# Filter by workflow name
gh run list --workflow=ci.yml --limit 5
```

### Step 2: Inspect the Run Summary
```bash
gh run view <run-id>
```

### Step 3: Fetch Failure Logs Only (CRITICAL)
Avoid dumping gigabytes of logs; extract only the failed step output:
```bash
gh run view <run-id> --log-failed
```

### Step 4: Rerun Failed Jobs
```bash
gh run rerun <run-id> --failed
```

---

## 5. GitHub API & GraphQL Queries (`gh api`)

The `gh api` command provides full programmatic access to GitHub endpoints without needing external curl tokens.

### REST API Examples
```bash
# Get PR title, author, and state
gh api repos/{owner}/{repo}/pulls/<number> --jq '{title: .title, state: .state, author: .user.login}'

# List repository collaborators
gh api repos/{owner}/{repo}/collaborators --jq '.[].login'

# Fetch latest release info
gh api repos/{owner}/{repo}/releases/latest --jq '{tag: .tag_name, name: .name, published: .published_at}'
```

### GraphQL API Example
```bash
# Query PR review threads and comments
gh api graphql -f query='
  query($owner: String!, $repo: String!, $pr: Int!) {
    repository(owner: $owner, name: $repo) {
      pullRequest(number: $pr) {
        reviewThreads(first: 20) {
          nodes {
            isResolved
            comments(first: 10) {
              nodes {
                author { login }
                body
                path
                line
              }
            }
          }
        }
      }
    }
  }' -F owner="{owner}" -F repo="{repo}" -F pr=<number>
```

---

## 6. Repository Secrets & Variables

```bash
# Set repository secret
gh secret set SECRET_NAME --body "secret_value"

# Set organization / environment secret
gh secret set SECRET_NAME --env production --body "secret_value"

# Set repository variable (non-sensitive configuration)
gh variable set API_URL --body "https://api.example.com"
```

---

## Best Practices
1. **Always use `--repo owner/repo`** if running commands outside the root Git working tree.
2. **Use structured JSON output**: Always pass `--json <fields>` and `--jq` to avoid fragile string parsing.
3. **Never hardcode secrets** in commit messages, bash history, or PR bodies.

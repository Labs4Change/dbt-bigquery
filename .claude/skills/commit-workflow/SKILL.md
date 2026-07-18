---
name: commit-workflow
description: This skill should be used when the user asks to "commit these changes", "write commit message", "stage and commit", "create a commit", or "commit staged files".
---

# Commit Workflow

Workflow for creating commits in this repo.

## Process

1. **Analyze staged files only**
   - Check staged files: `git diff --cached --name-only`
   - Read diffs: `git diff --cached`
   - Completely ignore unstaged changes

2. **Validate before committing**
   - `dbt parse` must pass
   - If models changed: `dbt build --select state:modified+` against dev

3. **Write the commit message**
   - Describe the business change, not the mechanics
     ("Add payment method to fct_orders", not "update sql")
   - One logical change per commit — split unrelated staged work

4. **Commit**
   - No co-author trailers, no generated-by footers

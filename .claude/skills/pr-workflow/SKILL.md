---
name: pr-workflow
description: This skill should be used when the user asks to "create a PR", "make a pull request", "open PR for this branch", "submit changes as PR", or "push and create PR".
---

# Pull Request Workflow

Workflow for creating pull requests in this repo.

## Process

1. **Verify staged changes** exist: `git diff --cached --name-only`

2. **Branch setup**
   - If on main, create a feature branch first: `feature/brief-description` or `fix/brief-description`

3. **Documentation check**
   - Model changed → its `_*__models.yml` entry updated (grain + columns)
   - Conventions changed → README / AGENTS.md updated

4. **Analyze the full changeset**: `git diff main...HEAD`

5. **Create the PR**
   - Use the template in `.github/PULL_REQUEST_TEMPLATE.md`
   - Include: what changed, why, and the `dbt build` output proving tests pass

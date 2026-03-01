# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repository Is

A toolkit for standardizing TechDocs documentation across F-Secure Backstage services. It contains:
- **3 Claude Code skills** for automated doc generation and compliance checking
- **A GitHub Actions workflow template** for organization-wide compliance automation
- **Deployment scripts** for rolling out the action to all repos

## Installing Skills

```bash
chmod +x install-skills.sh
./install-skills.sh
```

Skills are copied to `~/.claude/skills/`. Each skill is a directory containing a `SKILL.md` with YAML frontmatter. To verify installation:

```bash
ls ~/.claude/skills/
# Expected: techdocs-auditor  techdocs-migrator  techdocs-scaffolder
```

## Using the Skills

After installation, invoke from any service directory in Claude Code:

| Skill | Command | Purpose |
|-------|---------|---------|
| Scaffolder | `/techdocs-scaffolder` | Generate docs from scratch for a service without TechDocs |
| Auditor | `/techdocs-auditor` | Check TechDocs compliance, generate report |
| Migrator | `/techdocs-migrator` | Migrate existing README-heavy or non-standard docs |

## Deploying GitHub Action to All Repos

The GitHub Action template lives at `.github/workflows/techdocs-compliance.yml`. To deploy it org-wide:

```bash
# Edit ORG and TOPIC variables first
vim scripts/deploy-action-to-all-repos.sh

chmod +x scripts/deploy-action-to-all-repos.sh
./scripts/deploy-action-to-all-repos.sh
```

This script uses `gh` CLI to find repos by topic tag, clones each to a temp dir, adds the workflow file, and creates a PR. Requires `gh auth login` and org-level access.

For org-wide secrets (Slack webhook, platform API token):
```bash
gh secret set SLACK_WEBHOOK_PLATFORM --org f-secure
gh secret set PLATFORM_API_TOKEN --org f-secure
```

## Architecture

```
techdoc/
├── claude-skills/           # Skill definitions (source, not installed location)
│   ├── techdocs-scaffolder/ # Generates standard docs/ structure + mkdocs.yml
│   ├── techdocs-auditor/    # Checks 3 compliance levels (basic/structure/quality)
│   └── techdocs-migrator/   # Converts README-heavy repos to TechDocs format
├── .github/workflows/
│   └── techdocs-compliance.yml  # Self-auditing action; deployed to service repos
├── scripts/
│   └── deploy-action-to-all-repos.sh  # Mass-deploys action via gh CLI
├── docs/                    # Project documentation (guides, roadmap)
└── install-skills.sh        # Copies claude-skills/ → ~/.claude/skills/
```

### Key Design: No Cross-Repo Access Required

The GitHub Action runs inside each target repo's own CI context — it audits itself. The platform team only needs to push the workflow file once per repo (via the deploy script), and thereafter the action runs automatically on schedule (Mondays at 9 AM UTC).

### TechDocs Compliance Levels

The auditor and GitHub Action check three levels:
1. **Level 1 (Required)**: `docs/` folder, `mkdocs.yml`, `catalog-info.yaml` with `backstage.io/techdocs-ref: dir:.` annotation, `docs/index.md`
2. **Level 2 (Recommended)**: Standard subdirectories (`api/`, `operations/`, `development/`), `getting-started.md`, `architecture.md`
3. **Level 3 (Aspirational)**: No TODO placeholders, no `{SERVICE_NAME}` tokens, complete API docs

### Standard mkdocs.yml Structure

All generated documentation uses the `material` theme with `techdocs-core` plugin. The nav structure is: Home → Getting Started → Architecture → API Reference → Operations (Deployment/Monitoring/Troubleshooting) → Development (Setup/Contributing).

## Skill File Format

Each skill requires a `SKILL.md` with valid YAML frontmatter:
```yaml
---
name: skill-name
description: One-line description for auto-invocation matching
---
```

The file must have `---` as the exact first and third lines. Skills are stored in `~/.claude/skills/<skill-name>/SKILL.md`.

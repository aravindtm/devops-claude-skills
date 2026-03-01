# platform-claude-skills

Claude Code skills for TechDocs documentation standardization — scaffolding, auditing, and migrating service documentation.

## Install

```bash
npx platform-claude-skills
```

Skills are installed to `~/.claude/skills/` and immediately available in Claude Code.

## Install Individual Skills

```bash
# List available skills
npx platform-claude-skills --list

# Install a specific skill
npx platform-claude-skills --skill techdocs-auditor

# Install multiple specific skills
npx platform-claude-skills --skill techdocs-scaffolder --skill techdocs-migrator
```

## Skills

| Skill | Command | Purpose |
|-------|---------|---------|
| `techdocs-scaffolder` | `/techdocs-scaffolder` | Generate a complete TechDocs structure for a new or undocumented service |
| `techdocs-auditor` | `/techdocs-auditor` | Check documentation compliance and generate a detailed report |
| `techdocs-migrator` | `/techdocs-migrator` | Migrate existing docs (README-heavy, wiki, scattered files) to TechDocs format |

## Usage

Open Claude Code in any service repository:

```bash
claude

# Generate docs from scratch
> /techdocs-scaffolder

# Check compliance
> /techdocs-auditor

# Migrate existing docs
> /techdocs-migrator
```

Claude will guide you through each workflow interactively.

## What Gets Installed

Each skill is a single file placed at `~/.claude/skills/<skill-name>/SKILL.md`:

```
~/.claude/skills/
├── techdocs-scaffolder/SKILL.md
├── techdocs-auditor/SKILL.md
└── techdocs-migrator/SKILL.md
```

## Update

Re-run the install command to get the latest skills:

```bash
npx platform-claude-skills@latest
```

## Requirements

- Node.js 16+
- [Claude Code](https://claude.ai/code)

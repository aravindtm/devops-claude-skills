# Internal Tooling

This directory contains internal scripts and is **not published to npm**.

## Contents

- `deploy-action-to-all-repos.sh` — Deploys the TechDocs compliance GitHub Action
  to all repos tagged with `backstage-component` in your GitHub org via `gh` CLI.
- `docs/` — Operational guides for platform engineers.

## Usage

```bash
# Edit ORG and TOPIC variables first
vim internal/deploy-action-to-all-repos.sh

chmod +x internal/deploy-action-to-all-repos.sh
./internal/deploy-action-to-all-repos.sh
```

Requires `gh` CLI authenticated to your org.

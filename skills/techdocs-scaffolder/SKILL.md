---
name: techdocs-scaffolder
description: Generate standardized TechDocs documentation structure for your services. Creates docs folder, mkdocs.yml, starter documentation with standard branding. Use when setting up documentation for a new service.
---

# TechDocs Scaffolder

Generate complete TechDocs structure for Backstage services.

## When to Use

- Setting up documentation for a new service
- Adding TechDocs to existing service without documentation
- Ensuring documentation follows standard TechDocs structure

## What I'll Create

- Standard docs/ folder with all required pages
- standard mkdocs.yml configuration
- Template documentation with placeholders
- Updated catalog-info.yaml with TechDocs annotation

## Information I Need

Please provide:
1. **Service name**: What is the service called?
2. **Service description**: One-line description
3. **Service type**: (API, Worker, Library, Frontend, CLI, etc.)
4. **Technology stack**: Primary languages and frameworks (e.g., "Python 3.11, FastAPI")
5. **Team owner**: Which team owns this service? (e.g., "Platform Engineering")
6. **Repository URL**: GitHub repository URL
7. **Slack channel**: Support channel (e.g., "#platform-engineering")

## Standard Structure I'll Generate

```
your-service/
├── docs/
│   ├── index.md                    # Service overview
│   ├── getting-started.md          # Setup instructions
│   ├── architecture.md             # System design
│   ├── api/
│   │   └── README.md              # API documentation
│   ├── operations/
│   │   ├── deployment.md          # Deployment guide
│   │   ├── monitoring.md          # Monitoring setup
│   │   └── troubleshooting.md     # Common issues
│   ├── development/
│   │   ├── setup.md               # Dev environment
│   │   └── contributing.md        # How to contribute
│   └── images/
│       └── .gitkeep
├── mkdocs.yml                      # MkDocs configuration
└── catalog-info.yaml               # Updated with TechDocs annotation
```

## Standard mkdocs.yml

```yaml
site_name: '{SERVICE_NAME} Documentation'
site_description: 'Documentation for {SERVICE_NAME}'

theme:
  name: material
  palette:
    primary: indigo
    accent: blue
  features:
    - navigation.tabs
    - navigation.sections
    - navigation.expand
    - toc.integrate

nav:
  - Home: index.md
  - Getting Started: getting-started.md
  - Architecture: architecture.md
  - API Reference: api/README.md
  - Operations:
      - Deployment: operations/deployment.md
      - Monitoring: operations/monitoring.md
      - Troubleshooting: operations/troubleshooting.md
  - Development:
      - Setup: development/setup.md
      - Contributing: development/contributing.md

plugins:
  - techdocs-core
  - search

markdown_extensions:
  - admonition
  - codehilite:
      guess_lang: false
  - toc:
      permalink: true
  - pymdownx.superfences
  - pymdownx.tabbed
  - pymdownx.details
```

## Workflow

### Step 1: Create Folder Structure

```bash
mkdir -p docs/{api,operations,development,images}
touch docs/images/.gitkeep
```

### Step 2: Generate Template Files

Create each documentation file with appropriate template content, replacing:
- `{SERVICE_NAME}` with actual service name
- `{SERVICE_DESCRIPTION}` with actual description
- `{TEAM_NAME}` with actual team
- `{REPO_URL}` with actual repository URL
- `{SLACK_CHANNEL}` with actual Slack channel

Mark sections needing completion with:
```markdown
<!-- TODO: Complete this section with actual service information -->
```

### Step 3: Create mkdocs.yml

Generate mkdocs.yml with standard branding and service-specific information.

### Step 4: Update catalog-info.yaml

Add or update the TechDocs annotation:

```yaml
metadata:
  annotations:
    backstage.io/techdocs-ref: dir:.
```

If catalog-info.yaml doesn't exist, create it with standard template.

### Step 5: Provide Next Steps

After generation, tell the user:

```
✅ Generated standardized TechDocs structure for {SERVICE_NAME}

## What was created:
- 📁 docs/ folder with 8 documentation pages
- 📄 mkdocs.yml with standard branding
- 🏷️  Updated catalog-info.yaml with TechDocs annotation

## Next steps:
1. Review generated files and complete TODO sections
2. Add actual service information where placeholders exist
3. Test locally: npx @techdocs/cli serve
4. Commit: git add docs/ mkdocs.yml catalog-info.yaml
5. Push: git push origin main

## Files to complete:
- docs/index.md - Add actual features and tech stack
- docs/getting-started.md - Add real installation steps
- docs/architecture.md - Document actual architecture
- docs/api/README.md - Document API endpoints
- docs/operations/* - Add deployment and monitoring info
```

## Templates to Use

### docs/index.md Template

```markdown
# {SERVICE_NAME}

> {SERVICE_DESCRIPTION}

## Overview

{SERVICE_NAME} is a {SERVICE_TYPE} that provides {main functionality}.

<!-- TODO: Expand overview with actual service description -->

## Quick Links

- [Getting Started](getting-started.md)
- [Architecture](architecture.md)
- [API Reference](api/README.md)
- [Operations](operations/deployment.md)

## Key Features

- **Feature 1**: <!-- TODO: Describe feature -->
- **Feature 2**: <!-- TODO: Describe feature -->
- **Feature 3**: <!-- TODO: Describe feature -->

## Technology Stack

- **Language**: {LANGUAGE}
- **Framework**: {FRAMEWORK}
- **Database**: <!-- TODO: Add database info -->
- **Infrastructure**: <!-- TODO: Add infrastructure info -->

## Quick Start

```bash
# Clone repository
git clone {REPO_URL}

# Install dependencies
<!-- TODO: Add installation command -->

# Run locally
<!-- TODO: Add run command -->
```

## Team & Support

- **Owner**: {TEAM_NAME}
- **Slack Channel**: {SLACK_CHANNEL}
- **Repository**: {REPO_URL}
```

### docs/getting-started.md Template

```markdown
# Getting Started with {SERVICE_NAME}

This guide helps you set up and run {SERVICE_NAME} locally.

## Prerequisites

<!-- TODO: List prerequisites -->
- Prerequisite 1
- Prerequisite 2

## Installation

### 1. Clone Repository

```bash
git clone {REPO_URL}
cd {service-directory}
```

### 2. Install Dependencies

```bash
<!-- TODO: Add installation command -->
```

### 3. Configure Environment

```bash
cp .env.example .env
# Edit .env with your configuration
```

<!-- TODO: Document required environment variables -->

### 4. Run Service

```bash
<!-- TODO: Add run command -->
```

## Verification

<!-- TODO: Add verification steps -->

```bash
# Test service is running
curl http://localhost:8000/health
```

## Next Steps

- [Architecture](architecture.md)
- [API Reference](api/README.md)
- [Development Setup](development/setup.md)
```

### docs/architecture.md Template

```markdown
# {SERVICE_NAME} Architecture

## System Overview

<!-- TODO: Add high-level description of system architecture -->

## Components

### Component 1: {Name}

**Purpose**: <!-- TODO: What it does -->

**Technology**: <!-- TODO: Tech stack -->

**Interactions**: 
- Receives data from <!-- TODO -->
- Sends data to <!-- TODO -->

## Data Flow

<!-- TODO: Add data flow diagram or description -->

## Dependencies

### Internal Services
- **Service 1**: <!-- TODO: Purpose of dependency -->

### External Services
- **AWS S3**: <!-- TODO: Purpose -->
- **DataDog**: <!-- TODO: Purpose -->

## Design Decisions

### Decision 1: {Topic}

**Choice**: <!-- TODO: What was chosen -->

**Rationale**: <!-- TODO: Why -->
```

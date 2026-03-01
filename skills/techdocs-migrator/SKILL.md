---
name: techdocs-migrator
description: Migrate existing documentation to standard TechDocs structure. Converts README-based docs, wiki pages, or non-standard docs to TechDocs format. Use when service has documentation that needs restructuring.
---

# TechDocs Migrator

Migrate existing documentation to standard TechDocs structure while preserving content.

## When to Use

- Service has README-only documentation (1000+ lines)
- Documentation exists but doesn't follow TechDocs structure
- Old documentation lacks mkdocs.yml
- Multiple scattered doc files need consolidation
- Wiki or Confluence content needs migration to git

## What I'll Migrate

### Scenario 1: README-Heavy Service

**Before:**
```
service/
├── README.md (3000 lines - everything in one file)
└── src/
```

**After:**
```
service/
├── README.md (brief overview, links to docs/)
├── docs/
│   ├── index.md (from README overview)
│   ├── getting-started.md (from README installation)
│   ├── architecture.md (from README architecture)
│   └── api/README.md (from README API section)
├── mkdocs.yml
└── src/
```

### Scenario 2: Non-Standard docs/ Structure

**Before:**
```
service/
├── documentation/
│   ├── how-to-use.md
│   ├── setup-guide.md
│   └── technical-details.md
```

**After:**
```
service/
├── docs/
│   ├── index.md (from how-to-use.md)
│   ├── getting-started.md (from setup-guide.md)
│   └── architecture.md (from technical-details.md)
├── mkdocs.yml
```

### Scenario 3: Scattered Documentation

**Before:**
```
service/
├── README.md
├── ARCHITECTURE.md
├── DEPLOYMENT.md
└── API_GUIDE.md
```

**After:**
```
service/
├── README.md (brief overview)
├── docs/
│   ├── index.md (from README)
│   ├── architecture.md (from ARCHITECTURE.md)
│   ├── operations/deployment.md (from DEPLOYMENT.md)
│   └── api/README.md (from API_GUIDE.md)
├── mkdocs.yml
```

## Migration Workflow

### Step 1: Analyze Existing Documentation

Identify what documentation exists:

```bash
# Check for various documentation locations
[ -f "README.md" ] && wc -l README.md
[ -d "docs/" ] && ls -la docs/
[ -d "documentation/" ] && ls -la documentation/
[ -f "ARCHITECTURE.md" ] && echo "Found ARCHITECTURE.md"
[ -f "API.md" ] && echo "Found API.md"
```

Ask user:
```
I found documentation in the following locations:
- README.md (3000 lines)
- ARCHITECTURE.md (500 lines)
- docs/ folder (non-standard structure)

I'll migrate all content to TechDocs standard structure.
```

### Step 2: Extract Content Sections

Parse existing documentation and identify sections:
- Overview/Introduction → docs/index.md
- Installation/Setup → docs/getting-started.md
- Architecture/Design → docs/architecture.md
- API documentation → docs/api/README.md
- Deployment guide → docs/operations/deployment.md
- Troubleshooting → docs/operations/troubleshooting.md

### Step 3: Create Standard Structure

```bash
mkdir -p docs/{api,operations,development,images}
```

### Step 4: Migrate Content

For each identified section:
1. Extract content from source file
2. Create target file with standard template
3. Migrate content (preserve formatting)
4. Update internal links
5. Move images to docs/images/
6. Update image references

### Step 5: Update README.md

Convert mega-README to brief overview:

```markdown
# {Service Name}

> {One-line description}

{Brief 2-3 paragraph overview}

## Documentation

📚 **Full documentation available in TechDocs**

Quick links:
- [Getting Started](docs/getting-started.md)
- [Architecture](docs/architecture.md)
- [API Reference](docs/api/README.md)

## Quick Start

```bash
{Essential commands only}
```

For detailed documentation, see [TechDocs](docs/index.md).
```

### Step 6: Backup Original Files

```bash
# Backup original documentation
cp README.md README.md.backup
[ -f ARCHITECTURE.md ] && cp ARCHITECTURE.md ARCHITECTURE.md.backup
[ -d docs/ ] && cp -r docs/ docs.backup/
```

### Step 7: Create mkdocs.yml

Generate standard mkdocs.yml configuration.

### Step 8: Update catalog-info.yaml

Add TechDocs annotation if missing.

### Step 9: Provide Migration Summary

```
## Migration Complete!

### What was migrated:
✅ README.md (3000 lines) → Structured into 6 documentation pages
✅ ARCHITECTURE.md → docs/architecture.md
✅ 15 images → docs/images/
✅ Links updated to relative paths

### Files created:
- docs/index.md
- docs/getting-started.md
- docs/architecture.md
- docs/api/README.md
- docs/operations/deployment.md
- mkdocs.yml
- Updated catalog-info.yaml

### Original files backed up:
- README.md.backup
- ARCHITECTURE.md.backup
- docs.backup/

### TODOs remaining:
- [ ] Review migrated content for accuracy
- [ ] Complete development/setup.md (no source found)
- [ ] Add monitoring documentation
- [ ] Enhance API examples

### Next steps:
1. Review migrated content
2. Test: npx @techdocs/cli serve
3. Complete TODO sections
4. Commit changes
```

## Content Migration Rules

### Links
- Convert absolute links to relative: `/docs/page.md` → `./page.md`
- Update cross-references to new locations
- Preserve external links

### Images
- Move to docs/images/
- Update references: `![](./image.png)` → `![](./images/image.png)`

### Code Blocks
- Preserve syntax highlighting
- Add language identifiers if missing
- Ensure proper formatting

### Headers
- Maintain hierarchy
- Update navigation in mkdocs.yml to match

## Quality Checks

After migration, verify:
- All links work (no 404s)
- Images display correctly
- Code examples are properly formatted
- No broken cross-references
- mkdocs.yml builds successfully

---
name: techdocs-auditor
description: Audit Backstage components for TechDocs compliance. Checks services against standard TechDocs requirements. Use when checking documentation compliance across one or multiple services.
---

# TechDocs Auditor

Audit your services for TechDocs compliance and generate reports.

## When to Use

- Checking documentation compliance for a service
- Auditing multiple services at once
- Generating compliance reports
- Identifying services needing documentation
- Before platform review meetings

## What I'll Check

### Level 1: Basic Compliance (Required)
- ✅ docs/ folder exists
- ✅ mkdocs.yml exists at root
- ✅ catalog-info.yaml has `backstage.io/techdocs-ref` annotation
- ✅ docs/index.md exists

### Level 2: Structure Compliance (Recommended)
- ✅ Standard folder structure (api/, operations/, development/)
- ✅ docs/getting-started.md exists
- ✅ docs/architecture.md exists
- ✅ operations/deployment.md exists
- ✅ operations/monitoring.md exists

### Level 3: Content Quality (Aspirational)
- ✅ No TODO placeholders remaining
- ✅ No {SERVICE_NAME} placeholders
- ✅ API documentation complete
- ✅ Architecture diagrams present
- ✅ Troubleshooting guide exists

## Audit Workflow

### For Single Service

1. Check current directory structure
2. Run compliance checks
3. Generate detailed report
4. Provide specific recommendations

### For Multiple Services

1. Scan all subdirectories
2. Check each service against criteria
3. Generate summary report with breakdown
4. List action items per service
5. Calculate compliance percentage

## Checks to Perform

```bash
# Basic structure checks
[ -d "docs/" ] && echo "✅ docs/" || echo "❌ Missing docs/"
[ -f "mkdocs.yml" ] && echo "✅ mkdocs.yml" || echo "❌ Missing mkdocs.yml"
[ -f "docs/index.md" ] && echo "✅ index.md" || echo "❌ Missing index.md"

# Annotation check
grep -q "backstage.io/techdocs-ref" catalog-info.yaml && \
  echo "✅ TechDocs annotation" || \
  echo "❌ Missing TechDocs annotation"

# Standard files check
[ -f "docs/getting-started.md" ] && echo "✅" || echo "❌ Missing getting-started.md"
[ -f "docs/architecture.md" ] && echo "✅" || echo "❌ Missing architecture.md"
[ -d "docs/operations" ] && echo "✅" || echo "❌ Missing operations/"

# Content quality check
grep -r "TODO" docs/ && echo "⚠️  Has TODOs" || echo "✅ No TODOs"
grep -r "{SERVICE_NAME}" docs/ && echo "⚠️  Has placeholders" || echo "✅ No placeholders"
```

## Report Format

### Single Service Report

```markdown
# TechDocs Compliance Report

**Service**: {service-name}
**Date**: {date}
**Status**: {Compliant/Partial/Non-Compliant}

## Compliance Checks

### Level 1: Basic (Required)
- [✅/❌] docs/ folder exists
- [✅/❌] mkdocs.yml exists
- [✅/❌] TechDocs annotation in catalog-info.yaml
- [✅/❌] docs/index.md exists

### Level 2: Structure (Recommended)
- [✅/❌] Standard folder structure
- [✅/❌] getting-started.md
- [✅/❌] architecture.md
- [✅/❌] operations/ folder

### Level 3: Quality (Aspirational)
- [✅/❌] No TODOs remaining
- [✅/❌] No placeholders
- [✅/❌] Complete content

## Issues Found

1. {Issue description}
2. {Issue description}

## Recommendations

- Use /techdocs-scaffolder to generate missing structure
- Complete TODO sections
- Add missing documentation pages

## Score: {X}/10
```

### Multiple Services Report

```markdown
# TechDocs Compliance Report

**Date**: {date}
**Services Audited**: {count}

## Summary

- ✅ **Fully Compliant**: {count} services ({percentage}%)
- ⚠️  **Partially Compliant**: {count} services ({percentage}%)
- ❌ **Non-Compliant**: {count} services ({percentage}%)

## Compliance by Level

| Level | Criteria | Services Meeting | Percentage |
|-------|----------|------------------|------------|
| Level 1: Basic | docs/ + mkdocs.yml | {count} | {percent}% |
| Level 2: Structure | Standard folders | {count} | {percent}% |
| Level 3: Quality | Complete content | {count} | {percent}% |

## Services by Status

### ✅ Fully Compliant ({count})

| Service | Team | Last Updated |
|---------|------|--------------|
| service-1 | Team A | 2026-02-20 |

### ⚠️  Partially Compliant ({count})

| Service | Missing | Action |
|---------|---------|--------|
| service-2 | architecture.md | Add architecture documentation |

### ❌ Non-Compliant ({count})

| Service | Status | Action |
|---------|--------|--------|
| service-3 | No docs/ | Run /techdocs-scaffolder |

## Action Plan

### Immediate
- Run /techdocs-scaffolder for {count} non-compliant services
- Estimated time: {X} hours

### Short-term
- Complete missing sections for {count} partial services
- Estimated time: {X} hours
```

## Usage Examples

### Check Single Service

```
Check TechDocs compliance for this service
```

### Check Multiple Services

```
Use /techdocs-auditor to check all services in the current directory
```

```
Use /techdocs-auditor to audit these services:
- security-hub-api
- findings-aggregator
- backstage-plugin-security
```

## After Audit

Based on the audit result, recommend:
- **Non-compliant** → Use /techdocs-scaffolder
- **Partially compliant** → Complete missing sections
- **Compliant** → Maintain and improve

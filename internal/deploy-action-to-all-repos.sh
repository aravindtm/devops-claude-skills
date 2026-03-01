#!/bin/bash

# Deploy TechDocs Compliance GitHub Action to All Repos
# This script adds the compliance checker to all Backstage component repositories

set -e

echo "🚀 Deploying TechDocs Compliance Checker"
echo "========================================="
echo ""

# Configuration
ORG="YOUR_ORG"  # Replace with your GitHub organization name
TOPIC="backstage-component"  # Change this to your topic tag
WORKFLOW_FILE=".github/workflows/techdocs-compliance.yml"
BRANCH_NAME="ci/add-techdocs-compliance"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "📋 Configuration:"
echo "   Organization: $ORG"
echo "   Topic filter: $TOPIC"
echo "   Workflow: $WORKFLOW_FILE"
echo ""

# Check GitHub CLI is authenticated
if ! gh auth status &>/dev/null; then
    echo -e "${RED}❌ GitHub CLI not authenticated${NC}"
    echo "   Run: gh auth login"
    exit 1
fi

echo -e "${GREEN}✓${NC} GitHub CLI authenticated"
echo ""

# Get list of repositories
echo "🔍 Finding repositories with topic '$TOPIC'..."

if [ -n "$TOPIC" ]; then
    REPOS=$(gh repo list "$ORG" \
        --topic "$TOPIC" \
        --json name \
        --jq '.[].name' \
        --limit 1000)
else
    # Get all repos if no topic specified
    REPOS=$(gh repo list "$ORG" \
        --json name \
        --jq '.[].name' \
        --limit 1000)
fi

if [ -z "$REPOS" ]; then
    echo -e "${RED}❌ No repositories found${NC}"
    exit 1
fi

REPO_COUNT=$(echo "$REPOS" | wc -l | tr -d ' ')
echo -e "${GREEN}✓${NC} Found $REPO_COUNT repositories"
echo ""

# Confirm before proceeding
echo "Repositories to process:"
echo "$REPOS" | sed 's/^/   - /'
echo ""
echo -e "${YELLOW}⚠️  This will create PRs in $REPO_COUNT repositories${NC}"
read -p "Continue? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo "🚀 Starting deployment..."
echo ""

DEPLOYED=0
SKIPPED=0
FAILED=0

for repo in $REPOS; do
    echo "📦 Processing: $repo"
    
    # Create temp directory
    TEMP_DIR=$(mktemp -d)
    cd "$TEMP_DIR"
    
    # Clone repo
    echo "   📥 Cloning..."
    if ! gh repo clone "$ORG/$repo" . 2>/dev/null; then
        echo -e "   ${RED}✗${NC} Failed to clone"
        ((FAILED++))
        cd /
        rm -rf "$TEMP_DIR"
        continue
    fi
    
    # Check if workflow already exists
    if [ -f "$WORKFLOW_FILE" ]; then
        echo -e "   ${YELLOW}⊘${NC} Workflow already exists, skipping"
        ((SKIPPED++))
        cd /
        rm -rf "$TEMP_DIR"
        continue
    fi
    
    # Create branch
    git checkout -b "$BRANCH_NAME" 2>/dev/null || {
        echo -e "   ${YELLOW}⊘${NC} Branch already exists, skipping"
        ((SKIPPED++))
        cd /
        rm -rf "$TEMP_DIR"
        continue
    }
    
    # Add workflow file
    echo "   📄 Adding workflow..."
    mkdir -p .github/workflows
    cp "$PROJECT_ROOT/.github/workflows/techdocs-compliance.yml" .github/workflows/
    
    # Commit
    git add .github/workflows/techdocs-compliance.yml
    git commit -m "ci: Add TechDocs compliance checker" >/dev/null
    
    # Push
    echo "   ⬆️  Pushing branch..."
    if ! git push origin "$BRANCH_NAME" 2>/dev/null; then
        echo -e "   ${RED}✗${NC} Failed to push"
        ((FAILED++))
        cd /
        rm -rf "$TEMP_DIR"
        continue
    fi
    
    # Create PR
    echo "   📬 Creating PR..."
    if gh pr create \
        --title "ci: Add TechDocs compliance checker" \
        --body "This PR adds automated TechDocs compliance checking to ensure documentation standards are maintained.

## What This Does

- **Runs weekly** (every Monday at 9 AM) to check documentation compliance
- **Creates issues** if documentation is missing or non-compliant
- **Reports to platform dashboard** for central tracking
- **Posts to Slack** when action is needed
- **Runs on PRs** touching docs to prevent regressions

## What Gets Checked

✅ docs/ folder exists
✅ mkdocs.yml is properly configured
✅ catalog-info.yaml has TechDocs annotation
✅ Standard file structure is followed
✅ Documentation builds successfully

## Impact

✅ **Automatic compliance tracking** - no manual audits needed
✅ **Consistent documentation** - enforces your organization's standards
✅ **Prevents regressions** - catches issues in PRs
✅ **Zero maintenance** - runs automatically

## Action Required

Just approve this PR to enable automatic monitoring. No configuration needed.

After approval, the first check runs next Monday at 9 AM.

---

**Questions?** Ask in #platform-engineering" \
        --label "infrastructure,documentation,automation" \
        >/dev/null 2>&1; then
        
        echo -e "   ${GREEN}✓${NC} PR created for $repo"
        ((DEPLOYED++))
    else
        echo -e "   ${RED}✗${NC} Failed to create PR"
        ((FAILED++))
    fi
    
    # Cleanup
    cd /
    rm -rf "$TEMP_DIR"
    
    # Small delay to avoid rate limiting
    sleep 2
done

echo ""
echo "========================================="
echo "📊 Deployment Summary"
echo "   Deployed: $DEPLOYED PRs created"
echo "   Skipped: $SKIPPED (already exists)"
echo "   Failed: $FAILED"
echo "========================================="
echo ""

if [ $DEPLOYED -gt 0 ]; then
    echo -e "${GREEN}✅ Successfully deployed to $DEPLOYED repositories!${NC}"
    echo ""
    echo "📋 Next steps:"
    echo "   1. Teams review and approve PRs"
    echo "   2. First audit runs next Monday"
    echo "   3. Monitor issues created for non-compliant services"
    echo "   4. Use skills to help teams generate documentation"
    echo ""
fi

if [ $FAILED -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Some deployments failed${NC}"
    echo "   Check errors above and retry for failed repos"
    echo ""
fi

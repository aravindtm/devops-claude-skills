# GitHub Action Deployment Guide

## Overview

This guide shows you how to deploy the TechDocs compliance checker to ALL your Backstage component repositories **without needing access to clone them**.

## 🔑 Key Insight

**You don't need to clone all repos!**

The GitHub Action runs **in each repo's own context**, so it can check itself. You just need to add the workflow file to each repo.

## 📋 Prerequisites

- GitHub CLI installed (`gh`)
- Organization admin access (to create PRs in repos)
- Slack webhook URL (for notifications)
- Optional: Platform dashboard API endpoint

## 🚀 Deployment Methods

### Method 1: Automated Deployment Script (Recommended)

This script creates PRs in all Backstage component repos with the GitHub Action.

#### Step 1: Configure the Script

```bash
cd ~/github/techdoc_poc
vim scripts/deploy-action-to-all-repos.sh
```

Update these variables:
```bash
ORG="YOUR_ORG"  # Replace with your GitHub organization name
TOPIC="backstage-component"  # Or your topic tag
WORKFLOW_FILE=".github/workflows/techdocs-compliance.yml"
```

#### Step 2: Run Deployment

```bash
chmod +x scripts/deploy-action-to-all-repos.sh
./scripts/deploy-action-to-all-repos.sh
```

What it does:
1. Lists all repos with topic `backstage-component`
2. For each repo:
   - Clones to temp directory
   - Adds the workflow file
   - Creates branch `ci/add-techdocs-compliance`
   - Commits and pushes
   - Creates PR
   - Cleans up temp directory

#### Step 3: Teams Approve PRs

Teams receive PRs with message:
```
Title: ci: Add TechDocs compliance checker

This adds automated weekly TechDocs compliance checking.

What it does:
- Runs every Monday at 9 AM
- Checks documentation standards
- Creates issue if non-compliant
- Reports to platform dashboard
- Posts to Slack if needed

No action required after approval - monitoring is automatic.

Please approve to enable.
```

Teams just click "Approve" and merge. **Low effort for them!**

#### Step 4: Configure Secrets

For each repo (or organization-wide):

```bash
# Set secrets
gh secret set PLATFORM_API_TOKEN --repo YOUR_ORG/your-repo
gh secret set SLACK_WEBHOOK_PLATFORM --repo YOUR_ORG/your-repo

# Or set organization-wide
gh secret set PLATFORM_API_TOKEN --org YOUR_ORG
gh secret set SLACK_WEBHOOK_PLATFORM --org YOUR_ORG
```

---

### Method 2: Organization Default Workflow

Use GitHub's `.github` repository for organization defaults:

#### Step 1: Create .github Repository

```bash
# Create special .github repo in your org
gh repo create YOUR_ORG/.github --public

# Clone it
gh repo clone YOUR_ORG/.github
cd .github
```

#### Step 2: Add Workflow Template

```bash
mkdir -p workflow-templates

# Copy the workflow
cp ~/github/techdoc_poc/.github/workflows/techdocs-compliance.yml \
   workflow-templates/

# Create properties file
cat > workflow-templates/techdocs-compliance.properties.json << 'JSON'
{
  "name": "TechDocs Compliance Checker",
  "description": "Automated TechDocs compliance checking for Backstage components",
  "iconName": "file-text",
  "categories": ["Automation", "Documentation"]
}
JSON

# Commit and push
git add workflow-templates/
git commit -m "Add TechDocs compliance workflow template"
git push origin main
```

#### Step 3: Teams Add Via UI

Now teams can:
1. Go to their repo → Actions tab
2. Click "New workflow"
3. See "TechDocs Compliance Checker" in templates
4. Click "Set up this workflow"
5. Commit

**Benefit:** Teams add it themselves via UI, no scripting needed!

---

### Method 3: Manual Addition (Small Scale)

For just a few repos:

```bash
# For each repo
cd ~/github/security-hub-api

# Add workflow file
mkdir -p .github/workflows
cp ~/github/techdoc_poc/.github/workflows/techdocs-compliance.yml \
   .github/workflows/

# Commit
git add .github/workflows/techdocs-compliance.yml
git commit -m "ci: Add TechDocs compliance checker"
git push origin main
```

Repeat for each repo.

---

## 🔍 What the GitHub Action Does

### Runs Automatically

- **Schedule**: Every Monday at 9 AM UTC
- **On PR**: When docs/, mkdocs.yml, or catalog-info.yaml changes
- **Manual**: Can trigger anytime via workflow_dispatch

### Checks Compliance

```bash
# In each repo, the action checks:
✓ Does docs/ folder exist?
✓ Does mkdocs.yml exist?
✓ Does catalog-info.yaml have TechDocs annotation?
✓ Does docs/index.md exist?
✓ Does docs/getting-started.md exist?
✓ Does docs/architecture.md exist?
✓ Does it build successfully?
```

### Takes Action

Based on result:
- **Compliant** → Posts success to dashboard, done
- **Partial** → Creates issue with specific fixes needed
- **Non-compliant** → Creates issue + Slack notification

### Reports Centrally

If you set up platform dashboard API:
```bash
# Posts to your dashboard
POST https://platform-dashboard.your-org.com/api/techdocs-compliance
{
  "repo": "YOUR_ORG/security-hub-api",
  "status": "compliant",
  "score": 10,
  "timestamp": "2026-02-23T09:00:00Z"
}
```

You can then build a dashboard showing compliance across all services!

---

## 📊 Dashboard (Optional)

### Simple Version: GitHub Project Board

Create a GitHub Project:
1. Issues with label `techdocs-compliance` auto-add
2. View by status/team
3. Track progress

### Advanced Version: Custom Dashboard

Build simple dashboard:

```python
# dashboard.py - Simple Flask app

from flask import Flask, jsonify
import json

app = Flask(__name__)

@app.route('/api/techdocs-compliance', methods=['POST'])
def receive_report():
    # Receive report from GitHub Action
    data = request.json
    
    # Store in file (or database)
    with open('compliance-data.json', 'a') as f:
        f.write(json.dumps(data) + '\n')
    
    return {'status': 'received'}

@app.route('/dashboard')
def dashboard():
    # Show compliance summary
    # Read compliance-data.json
    # Generate HTML dashboard
    return render_template('dashboard.html')
```

Deploy on internal server, GitHub Action posts to it.

---

## 🎯 Recommended Deployment Timeline

### Day 1 (Today)
- [ ] Install skills on your machine
- [ ] Test on 1-2 services
- [ ] Verify everything works

### Day 2 (Tomorrow)
- [ ] Configure deployment script
- [ ] Test deploy to 2-3 repos manually
- [ ] Verify GitHub Action works

### Day 3-4 (This Week)
- [ ] Deploy to all Backstage component repos
- [ ] Monitor PR approvals
- [ ] Help teams with questions

### Week 2 (Next Monday)
- [ ] First automatic audit runs across all repos!
- [ ] Issues created for non-compliant services
- [ ] Review compliance reports

### Week 2-4
- [ ] Teams fix issues or use skills to generate docs
- [ ] Monitor compliance improvement
- [ ] Achieve 80%+ compliance

---

## 🔧 Customization

### Modify Check Criteria

Edit `.github/workflows/techdocs-compliance.yml`:

```yaml
# Add custom checks
- name: Check Custom Standards
  run: |
    # Check for organization-specific requirements
    if grep -q "YOUR_ORG" docs/index.md; then
      echo "✅ Mentions organization name"
    else
      echo "⚠️  Should mention organization name in overview"
    fi
```

### Change Schedule

```yaml
on:
  schedule:
    - cron: '0 9 * * 1'  # Every Monday at 9 AM
    # Change to: '0 9 * * 5' for Friday
    # Or: '0 9 1 * *' for 1st of month
```

### Custom Slack Notifications

```yaml
- name: Custom Slack Message
  run: |
    curl -X POST ${{ secrets.SLACK_WEBHOOK }} \
      -d "{\"text\": \"Custom message for your team\"}"
```

---

## 📞 Support

**If deployment fails:**
1. Check GitHub CLI is authenticated: `gh auth status`
2. Check you have org access: `gh repo list YOUR_ORG`
3. Check secrets are set: `gh secret list`

**If action doesn't run:**
1. Check workflow file is in `.github/workflows/`
2. Check cron schedule (may need to wait until next Monday)
3. Trigger manually: Actions tab → TechDocs Compliance Check → Run workflow

---

## 🎉 Success Criteria

Deployment successful when:
- [ ] GitHub Action added to all Backstage component repos
- [ ] First audit runs on Monday
- [ ] Issues created for non-compliant services
- [ ] Slack notifications working
- [ ] Teams know how to use shared skills

**You'll have automatic compliance tracking with zero ongoing effort!**

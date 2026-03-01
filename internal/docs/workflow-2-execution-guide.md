# Workflow 2: Platform-Wide Standardization

## Overview

This guide shows you how to standardize TechDocs across **ALL** your Backstage components using the recommended hybrid approach.

## 🎯 The Hybrid Approach (Recommended)

```
GitHub Action (Automatic)     +     Shared Skills (Self-Service)
─────────────────────────           ───────────────────────────
• Runs in each repo                 • Teams install locally
• No repo access needed by you      • Generate docs for NEW services
• Automatic weekly audits           • Check compliance before PR
• Creates issues if non-compliant   • Platform team uses for bulk ops
• Scales infinitely                 • Low effort distribution
```

**Why this works:**
- ✅ You don't need access to all repos
- ✅ Automatic compliance tracking
- ✅ Teams can self-service
- ✅ Platform team controls standards
- ✅ Scales to hundreds of services

## 📋 Execution Steps

### Phase 1: Deploy GitHub Action (Day 1-2)

**This deploys automatic compliance checking to all repos**

#### Step 1: Configure Deployment

```bash
cd ~/github/techdoc_poc

# Edit deployment script if needed
vim scripts/deploy-action-to-all-repos.sh

# Check configuration:
# ORG="f-secure"
# TOPIC="backstage-component"  # Your topic tag
```

#### Step 2: Deploy to All Repos

```bash
# Run deployment script
chmod +x scripts/deploy-action-to-all-repos.sh
./scripts/deploy-action-to-all-repos.sh
```

What happens:
1. Script finds all repos with topic `backstage-component`
2. For each repo:
   - Clones to temp directory
   - Adds GitHub Action workflow
   - Creates branch `ci/add-techdocs-compliance`
   - Pushes and creates PR
   - Cleans up

**Time:** ~2 minutes per repo (automated)
**For 50 repos:** ~2 hours total (runs automatically)

#### Step 3: Teams Approve PRs

Teams receive PRs like:
```
Title: ci: Add TechDocs compliance checker

This adds weekly TechDocs compliance checking.

What it does:
- Runs every Monday
- Checks documentation standards  
- Creates issue if non-compliant
- Zero ongoing maintenance

Just approve to enable automatic monitoring!
```

**Team effort:** Click approve, merge. **30 seconds per repo.**

#### Step 4: Configure Secrets (Optional)

For Slack notifications and dashboard:

```bash
# Organization-wide (recommended)
gh secret set PLATFORM_API_TOKEN --org f-secure
gh secret set SLACK_WEBHOOK_PLATFORM --org f-secure

# Or per-repo
gh secret set PLATFORM_API_TOKEN --repo f-secure/security-hub-api
```

#### Step 5: First Audit Runs

**Next Monday at 9 AM:**
- GitHub Actions run in all repos
- Each repo checks itself
- Issues created for non-compliant services
- You get notifications

**You'll see:**
```
Issues created:
- security-hub-api: #123 "TechDocs Required"
- legacy-api: #124 "TechDocs Required"
- old-worker: #125 "TechDocs Required"
```

### Phase 2: Distribute Skills to Teams (Week 1)

**Enable teams to self-service documentation**

#### Step 1: Package Skills

```bash
cd ~/github/techdoc_poc

# Create distributable package
tar -czf techdocs-skills.tar.gz claude-skills/

# Or create zip
zip -r techdocs-skills.zip claude-skills/
```

#### Step 2: Share with Teams

**Via Slack:**

```
📚 TechDocs Skills Available!

Platform Engineering has created Claude Code skills to help you 
generate standardized documentation.

**To install:**
1. Download: [techdocs-skills.tar.gz]
2. Extract: tar -xzf techdocs-skills.tar.gz
3. Install: cp -r claude-skills/* ~/.claude/skills/
4. Test: claude → /techdocs-scaffolder

**Use when:**
- Creating documentation for new services
- Checking your docs meet standards
- Migrating old documentation

**Help:** #platform-engineering

Full guide: [link to repo]
```

**Via Internal npm (Better):**

```bash
# Create package.json
cd claude-skills
cat > package.json << 'JSON'
{
  "name": "@f-secure-internal/techdocs-skills",
  "version": "1.0.0",
  "description": "Claude Code skills for F-Secure TechDocs",
  "scripts": {
    "postinstall": "mkdir -p ~/.claude/skills && cp -r techdocs-* ~/.claude/skills/"
  }
}
JSON

# Publish to internal registry
npm publish --registry https://npm.internal.f-secure.com

# Teams install:
npm install -g @f-secure-internal/techdocs-skills
# Auto-installs to ~/.claude/skills/
```

### Phase 3: Process Non-Compliant Services (Week 2-4)

**Help teams fix issues created by GitHub Action**

#### Option A: Platform Team Generates Docs

For services where teams need help:

```bash
# 1. Clone the repo
git clone git@github.com:f-secure/legacy-api.git
cd legacy-api

# 2. Generate docs
claude
> Use /techdocs-scaffolder to generate TechDocs for this service.
> [Provide service details]

# 3. Create PR
git checkout -b docs/add-techdocs-structure
git add docs/ mkdocs.yml catalog-info.yaml
git commit -m "docs: Add standardized TechDocs structure"
git push origin docs/add-techdocs-structure

gh pr create --title "docs: Add standardized TechDocs structure" \
  --body "Platform team generated standardized documentation.

Please review and complete TODO sections with service details.

Estimated time: 30 minutes"

# 4. Team just completes TODOs and approves
```

#### Option B: Teams Self-Service

Teams with skills installed:

```bash
# Team member
cd ~/my-service

# Check issue created by GitHub Action
gh issue view 123

# Use skill to generate docs
claude
> /techdocs-scaffolder
> [Provide details]

# Complete TODOs, test, commit
npx @techdocs/cli serve  # Test
git add docs/ mkdocs.yml catalog-info.yaml
git commit -m "docs: Add TechDocs structure"
git push

# Issue auto-closes on next Monday's audit!
```

### Phase 4: Monitor Compliance (Ongoing)

**Track progress automatically**

#### Weekly Audit Results

Every Monday:
- All repos auto-audit
- Issues created/updated
- You receive summary

#### View Compliance

**Option 1: GitHub Project Board**

Create project tracking issues with label `techdocs-compliance`:
- Shows all non-compliant services
- Track which teams are completing
- See trends over time

**Option 2: Simple Dashboard**

Query GitHub API:

```bash
# Get all TechDocs compliance issues
gh issue list --label techdocs-compliance --state open --json repository,title

# Count by status
gh issue list --label techdocs-compliance --state open | wc -l
# Non-compliant count

# Closed issues = fixed services
gh issue list --label techdocs-compliance --state closed | wc -l
```

**Option 3: Custom Dashboard (Advanced)**

Build simple dashboard that collects compliance data from GitHub Actions.

---

## ⏱️ Timeline

### Week 1: Setup & Deploy

**Monday:**
- Install skills on your machine (5 min)
- Test on 1-2 services (30 min)

**Tuesday-Wednesday:**
- Deploy GitHub Action to all repos (2 hours automated)
- Wait for team PR approvals

**Thursday-Friday:**
- Package and share skills with teams (1 hour)
- First automated audit runs Friday or Monday

### Week 2-3: Processing

**Automatic:**
- GitHub Actions run weekly
- Issues created for non-compliant services
- Teams work on their issues

**Your role:**
- Monitor progress
- Help teams with questions
- Generate docs for teams that request help

### Week 4+: Maintenance

**Automatic:**
- Weekly audits continue
- New services get checked automatically
- Compliance tracked over time

**Your role:**
- Review monthly compliance reports
- Help with edge cases
- Improve skills based on feedback

---

## 📊 Example: Your Services

Let's say you have these services:

```
F-Secure Backstage Components:
1. security-hub-api (your team)
2. findings-aggregator (your team)
3. backstage-plugin-security (your team)
4. ami-builder-service (your team)
5. backend-api-1 (backend team)
6. backend-api-2 (backend team)
... 
50. monitoring-service (devops team)
```

### Execution:

**Day 1: Deploy GitHub Action**

```bash
./scripts/deploy-action-to-all-repos.sh
# Creates 50 PRs automatically
```

**Day 2-3: Teams Approve**
- 50 teams review and approve their PRs (30 sec each)
- GitHub Actions now in all repos

**Monday Week 1: First Audit**
- Actions run in all 50 repos
- Each repo checks itself
- Let's say 15 repos are non-compliant
- 15 issues automatically created

**Week 2: Help Teams**

Non-compliant services need docs. Two approaches:

**Approach A: You generate for your team's services (4 services)**
```bash
cd security-hub-api && claude
> /techdocs-scaffolder [details]
# Create PR, team completes TODOs

# Repeat for your other 3 services
```

**Approach B: Other teams self-service (11 services)**
- Teams install skills (shared via Slack)
- Teams generate docs themselves
- Teams complete and commit

**Monday Week 3: Re-Audit**
- Actions run again
- Now only 5 services non-compliant (10 fixed!)
- 5 new issues created

**Repeat until all compliant!**

---

## 🎁 Benefits

### For You (Platform Team)

- ✅ **No repo access needed** - Actions run in each repo
- ✅ **No manual auditing** - Runs automatically weekly
- ✅ **Visibility** - See exactly which services need attention
- ✅ **Scalable** - Works for 10 or 1000 services
- ✅ **Low maintenance** - Set and forget

### For Service Teams

- ✅ **Automatic reminders** - Issues created when non-compliant
- ✅ **Self-service option** - Can generate docs themselves
- ✅ **Low effort** - Just complete TODOs if platform team generates
- ✅ **Clear standards** - Know exactly what's expected

### For Organization

- ✅ **Consistent documentation** - All services follow same structure
- ✅ **Better onboarding** - New developers find info easily
- ✅ **Knowledge preservation** - Documentation as code
- ✅ **Measurable progress** - Compliance metrics over time

---

## 📈 Metrics You'll Track

### Compliance Over Time

```
Week 0:  ? compliant / 50 total (baseline unknown)
Week 1:  5 compliant / 50 total (10% - after first audit)
Week 3: 15 compliant / 50 total (30% - teams working on it)
Week 6: 40 compliant / 50 total (80% - target achieved!)
```

### Time Savings

```
Without automation:
- Audit all services: 50 services × 15 min = 12.5 hours/week
- Generate docs: 50 services × 8 hours = 400 hours one-time

With automation:
- Audit all services: 0 hours (automatic)
- Generate docs: 50 services × 1 hour = 50 hours one-time

Savings: ~350 hours + 12.5 hours/week ongoing
```

---

## 🛠️ Troubleshooting

### GitHub Action Not Running

**Check:**
```bash
# View action status
cd your-service
gh run list --workflow=techdocs-compliance.yml

# View action logs
gh run view [run-id] --log
```

**Common issues:**
- Workflow file not in `.github/workflows/`
- Invalid YAML syntax
- Cron schedule not reached yet (wait until Monday)

### Issues Not Created

**Check permissions:**
```yaml
# In workflow file, verify:
permissions:
  issues: write  # Allows creating issues
```

### Teams Don't Know About Skills

**Communicate:**
- Post in #engineering-all
- Demo at all-hands
- Include in onboarding docs
- Share success stories

---

## ✅ Success Criteria

Platform-wide standardization complete when:

- [ ] GitHub Action deployed to 100% of Backstage component repos
- [ ] 80%+ services achieve basic compliance
- [ ] Teams can self-service new service documentation
- [ ] Compliance tracked automatically
- [ ] New developers report improved documentation experience

---

## 📞 Support

**For deployment help:**
- Slack: #platform-engineering
- This guide: Re-read sections above

**For skill usage:**
- See: INSTALLATION.md
- See: QUICK_START.md

---

**You're ready to standardize documentation across ALL services - without needing access to all repos!** 🚀

#!/usr/bin/env node

'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');

const SKILLS_DIR = path.join(os.homedir(), '.claude', 'skills');
const PACKAGE_SKILLS_DIR = path.join(__dirname, '..', 'skills');

const green = s => process.stdout.isTTY ? `\x1b[32m${s}\x1b[0m` : s;
const red   = s => process.stdout.isTTY ? `\x1b[31m${s}\x1b[0m` : s;
const bold  = s => process.stdout.isTTY ? `\x1b[1m${s}\x1b[0m` : s;

function log(msg = '') { console.log(msg); }

function copyDirSync(src, dest) {
  fs.mkdirSync(dest, { recursive: true });
  for (const entry of fs.readdirSync(src, { withFileTypes: true })) {
    const srcPath = path.join(src, entry.name);
    const destPath = path.join(dest, entry.name);
    if (entry.isDirectory()) {
      copyDirSync(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
}

// Parse args: --skill <name> (repeatable), --list
const args = process.argv.slice(2);
const requestedSkills = [];
let listOnly = false;

for (let i = 0; i < args.length; i++) {
  if (args[i] === '--list') {
    listOnly = true;
  } else if (args[i] === '--skill') {
    if (!args[i + 1] || args[i + 1].startsWith('--')) {
      console.error(`Error: --skill requires a name argument`);
      process.exit(1);
    }
    requestedSkills.push(args[++i]);
  } else {
    console.error(`Unknown argument: ${args[i]}`);
    console.error('Usage: npx platform-claude-skills [--skill <name>] [--list]');
    process.exit(1);
  }
}

// Discover available skills from package
let availableSkills;
try {
  availableSkills = fs.readdirSync(PACKAGE_SKILLS_DIR, { withFileTypes: true })
    .filter(e => e.isDirectory())
    .map(e => e.name)
    .sort();
} catch (err) {
  console.error(`Error: Cannot read skills directory: ${err.message}`);
  process.exit(1);
}

if (availableSkills.length === 0) {
  console.error('Error: No skills found in package.');
  process.exit(1);
}

// --list mode
if (listOnly) {
  log(bold('Available skills:'));
  for (const s of availableSkills) log(`  - ${s}`);
  log();
  log(`Install all:         npx platform-claude-skills`);
  log(`Install one:         npx platform-claude-skills --skill <name>`);
  process.exit(0);
}

// Validate requested skills
if (requestedSkills.length > 0) {
  const unknown = requestedSkills.filter(s => !availableSkills.includes(s));
  if (unknown.length > 0) {
    console.error(`Error: Unknown skill(s): ${unknown.join(', ')}`);
    console.error(`Available: ${availableSkills.join(', ')}`);
    process.exit(1);
  }
}

const skillsToInstall = requestedSkills.length > 0 ? requestedSkills : availableSkills;

log();
log(bold('Installing Claude Code Skills'));
log('='.repeat(32));
log();

// Ensure ~/.claude/skills/ exists
if (!fs.existsSync(SKILLS_DIR)) {
  fs.mkdirSync(SKILLS_DIR, { recursive: true });
  log(`  ${green('✓')} Created ${SKILLS_DIR}`);
} else {
  log(`  ${green('✓')} ${SKILLS_DIR}`);
}

log();

let installed = 0;
let failed = 0;

for (const skillName of skillsToInstall) {
  const src = path.join(PACKAGE_SKILLS_DIR, skillName);
  const dest = path.join(SKILLS_DIR, skillName);
  const skillMd = path.join(src, 'SKILL.md');

  process.stdout.write(`  Installing ${skillName}... `);

  if (!fs.existsSync(skillMd)) {
    log(red('✗'));
    console.error(`    SKILL.md not found in package for: ${skillName}`);
    failed++;
    continue;
  }

  try {
    if (fs.existsSync(dest)) {
      fs.rmSync(dest, { recursive: true, force: true });
    }
    copyDirSync(src, dest);
    log(green('✓'));
    installed++;
  } catch (err) {
    log(red('✗'));
    console.error(`    ${err.message}`);
    failed++;
  }
}

log();
log('='.repeat(32));

if (failed === 0) {
  log(green(`✅ ${installed} skill(s) installed`));
  log();
  log('Start Claude Code and try:');
  for (const s of skillsToInstall) log(`  /${s}`);
  log();
} else {
  log(red(`⚠️  Installed: ${installed}, Failed: ${failed}`));
  log();
  log('Retry with: npx platform-claude-skills');
  process.exit(1);
}

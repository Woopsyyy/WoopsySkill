#!/usr/bin/env node

const { execSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const ROOT = path.resolve(__dirname, '..');
const args = process.argv.slice(2);
const cmd = args[0] || 'help';

function run(cmd) {
  try { return execSync(cmd, { encoding: 'utf-8', cwd: ROOT }).trim(); }
  catch { return ''; }
}

const COMMANDS = {
  help() {
    console.log(`
  BrainDead — AI Agent Skills

  USAGE
    npx @woopsy/braindead <command>

  COMMANDS
    install       Install skills to all detected agents
    vault         Connect or scaffold an Obsidian vault
    backup        Backup Knowledge Vault to GitHub
    help          Show this help

  ALSO
    npx skills add https://github.com/Woopsyyy/BrainDead
`);
  },

  install() {
    console.log('Installing BrainDead skills...\n');
    require(path.join(ROOT, 'scripts', 'install.js'));
  },

  vault() {
    const isWin = process.platform === 'win32';
    const psScript = path.join(ROOT, 'install.ps1');
    const shScript = path.join(ROOT, 'install.sh');

    if (isWin && fs.existsSync(psScript)) {
      run(`powershell.exe -ExecutionPolicy Bypass -File "${psScript}" -SkipAgentDetect`);
    } else if (fs.existsSync(shScript)) {
      run(`bash "${shScript}" --skip-agent-detect`);
    } else {
      console.log('No installer found for this platform.');
    }
  },

  backup() {
    require(path.join(ROOT, 'scripts', 'backup-knowledge-graph.js'));
  }
};

if (COMMANDS[cmd]) {
  COMMANDS[cmd]();
} else {
  console.log(`Unknown command: ${cmd}\n`);
  COMMANDS.help();
}

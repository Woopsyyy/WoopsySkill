const { execSync } = require('child_process');
const path = require('path');
const fs = require('fs');

const ROOT = path.resolve(__dirname, '..');

function run(cmd) {
  try {
    return execSync(cmd, { encoding: 'utf-8', cwd: ROOT }).trim();
  } catch { return ''; }
}

async function main() {
  console.log('============================================');
  console.log('   AI Agent Skills — Installer');
  console.log('============================================\n');

  // Detect platform
  const isWin = process.platform === 'win32';
  const isWSL = run('uname -r').toLowerCase().includes('microsoft');

  if (isWSL && isWin) {
    // Running on Windows but WSL detected — use PowerShell
    console.log('→ WSL detected. Using PowerShell installer...\n');
    const psScript = path.resolve(ROOT, 'install.ps1');
    if (fs.existsSync(psScript)) {
      run(`powershell.exe -ExecutionPolicy Bypass -File "${psScript}"`);
      return;
    }
  }

  if (isWin) {
    const psScript = path.resolve(ROOT, 'install.ps1');
    if (fs.existsSync(psScript)) {
      run(`powershell.exe -ExecutionPolicy Bypass -File "${psScript}"`);
      return;
    }
  }

  const shScript = path.resolve(ROOT, 'install.sh');
  if (fs.existsSync(shScript)) {
    run(`chmod +x "${shScript}"`);
    run(`bash "${shScript}"`);
    return;
  }

  console.log('No installer found for this platform.');
  console.log('See reference/platform-adapters.md for manual install.');
}

main().catch(console.error);

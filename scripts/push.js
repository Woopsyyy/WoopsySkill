const { execSync } = require('child_process');
const readline = require('readline');
const fs = require('fs');
const path = require('path');

const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
const ask = (q) => new Promise((r) => rl.question(q, r));

const run = (cmd) => {
  try {
    return { ok: true, out: execSync(cmd, { encoding: 'utf-8', stdio: ['pipe', 'pipe', 'pipe'] }).trim() };
  } catch (e) {
    return { ok: false, out: (e.stderr || e.message || '').trim() };
  }
};

function bumpPatch(version) {
  const parts = version.split('.');
  parts[2] = String(parseInt(parts[2], 10) + 1);
  return parts.join('.');
}

async function main() {
  const ROOT = path.resolve(__dirname, '..');
  const pkgPath = path.join(ROOT, 'package.json');

  // --- 1. Check for changes ---
  console.log('Checking working tree...');
  const statusOut = run('git status --porcelain').out;
  if (!statusOut) {
    const ans = await ask('No changes to commit. Force empty commit? [y/N] ');
    if (ans.toLowerCase() !== 'y' && ans.toLowerCase() !== 'yes') {
      console.log('Aborted.');
      process.exit(0);
    }
  } else {
    console.log(`  ${statusOut.split('\n').length} file(s) changed`);
  }

  // --- 2. Commit message ---
  const msg = await ask('Commit message: ');
  if (!msg.trim()) {
    console.log('Commit message required');
    process.exit(1);
  }

  // --- 3. Git add + commit ---
  console.log('\nCommitting...');
  run('git add -A');
  const commitResult = run(`git commit -m "${msg.replace(/"/g, '\\"')}"`);
  if (!commitResult.ok) {
    console.log(`  Commit failed: ${commitResult.out}`);
    process.exit(1);
  }
  console.log('  Committed');

  // --- 4. Push ---
  console.log('\nPushing...');
  const branch = run('git rev-parse --abbrev-ref HEAD').out;
  const pushResult = run(`git push origin ${branch}`);
  if (!pushResult.ok) {
    console.log(`  Push failed: ${pushResult.out}`);
    process.exit(1);
  }
  console.log(`  Pushed to ${branch}`);

  // --- 5. Update npm package? ---
  const updatePkg = await ask('\nUpdate npm package? [Y/n] ');
  if (updatePkg.toLowerCase() === 'n' || updatePkg.toLowerCase() === 'no') {
    console.log('Done. Code pushed without package update.');
    rl.close();
    return;
  }

  // --- 6. Bump version + publish ---
  console.log('\nBumping patch version...');
  const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf-8'));
  const oldVersion = pkg.version;
  const newVersion = bumpPatch(oldVersion);
  pkg.version = newVersion;
  fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + '\n');
  console.log(`  ${oldVersion} -> ${newVersion}`);

  run('git add package.json');
  run(`git commit -m "chore: v${newVersion}"`);
  run(`git push origin ${branch}`);

  console.log('\nPublishing to npm...');
  const publishResult = run('npm publish');
  if (!publishResult.ok) {
    console.log(`  Publish failed: ${publishResult.out}`);
    process.exit(1);
  }
  console.log(`  Published @woopsy/braindead@${newVersion}`);

  rl.close();
}

main().catch((e) => {
  console.error('Unexpected error:', e.message);
  process.exit(1);
  rl.close();
});

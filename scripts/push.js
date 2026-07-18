const { execSync } = require('child_process');
const readline = require('readline');
const path = require('path');

const rl = readline.createInterface({ input: process.stdin, output: process.stdout });

const ask = (q) => new Promise((r) => rl.question(q, r));
const run = (cmd, opts = {}) => {
  try {
    const out = execSync(cmd, { encoding: 'utf-8', stdio: ['pipe', 'pipe', 'pipe'], ...opts });
    return { ok: true, out: out.trim() };
  } catch (e) {
    return { ok: false, out: (e.stderr || e.message || '').trim() };
  }
};
const npmScriptExists = (name) => {
  const { ok, out } = run(`npm run ${name} --dry-run 2>&1 || true`);
  return ok && !out.includes('missing script');
};

async function main() {
  // --- 1. OS detection ---
  const isWSL = run('uname -r').out.toLowerCase().includes('microsoft') ||
                process.env.WSLENV !== undefined;
  console.log(isWSL ? '🌐 Environment: WSL' : '🖥  Environment: Windows');

  // --- 2. Check dev branch exists ---
  console.log('\n📋 Checking branches...');
  const branches = run('git branch -a').out;
  const hasDev = /\bdev\b/.test(branches);
  if (!hasDev) {
    console.log('  ✗ No "dev" branch found. Create it: git checkout -b dev');
    process.exit(1);
  }
  console.log('  ✓ dev branch exists');

  // --- 3. Check current branch ---
  const { ok: brOk, out: branch } = run('git rev-parse --abbrev-ref HEAD');
  if (!brOk) { console.log('  ✗ Not a git repository'); process.exit(1); }
  console.log(`  Current branch: ${branch}`);

  if (branch === 'prod' || branch === 'main') {
    const ans = await ask('  ⛔ PUSHING TO PROD IS BLOCKED. Switch to dev? [Y/n] ');
    if (ans.toLowerCase() === 'n' || ans.toLowerCase() === 'no') {
      console.log('  Aborted.');
      process.exit(1);
    }
    // Stash if dirty then switch
    const status = run('git status --porcelain');
    if (status.out) {
      run('git stash push -m "auto-stash before dev switch"');
      run('git switch dev');
      console.log('  ✓ Stashed changes, switched to dev');
    } else {
      run('git switch dev');
      console.log('  ✓ Switched to dev');
    }
  } else if (branch !== 'dev') {
    const ans = await ask(`  ⚠️  On "${branch}", not dev. Switch to dev? [Y/n] `);
    if (ans.toLowerCase() !== 'n' && ans.toLowerCase() !== 'no') {
      const st = run('git status --porcelain');
      if (st.out) {
        run('git stash push -m "auto-stash before dev switch"');
        run('git switch dev');
        console.log('  ✓ Stashed changes, switched to dev');
      } else {
        run('git switch dev');
        console.log('  ✓ Switched to dev');
      }
    }
  } else {
    console.log('  ✓ On dev branch');
  }

  // Re-read branch after potential switch
  const finalBranch = run('git rev-parse --abbrev-ref HEAD').out;

  // --- 4. Check remote ---
  console.log('\n📡 Checking remote...');
  const { ok: hasRemote, out: remoteUrl } = run('git remote get-url origin');
  if (!hasRemote) {
    console.log('  ⚠️  No remote repository configured.');
    console.log('  Set one up: git remote add origin <url>');
    process.exit(1);
  }
  const displayUrl = remoteUrl.replace(/^git@(.+):(.+)$/, 'https://$1/$2');
  console.log(`  → Push target: ${displayUrl}`);

  // --- 5. CI Checks ---
  console.log('\n🔬 Running pre-push checks...');
  let allPassed = true;

  const checks = [
    { name: 'Lint', script: 'lint' },
    { name: 'Type Check', script: 'typecheck' },
    { name: 'Test', script: 'test' },
  ];

  for (const check of checks) {
    if (npmScriptExists(check.script)) {
      process.stdout.write(`  ${check.name}...`);
      const result = run(`npm run ${check.script}`);
      if (result.ok) {
        console.log(' ✓');
      } else {
        console.log(' ✗');
        console.log(`    ${result.out.split('\n').slice(0, 5).join('\n    ')}`);
        allPassed = false;
      }
    } else {
      console.log(`  ${check.name}... ⏭  (not configured)`);
    }
  }

  if (!allPassed) {
    console.log('\n  ✗ Pre-push checks failed. Fix errors before pushing.');
    process.exit(1);
  }
  console.log('  ✓ All checks passed');

  // --- 6. Check for changes ---
  console.log('\n📝 Checking working tree...');
  const statusOut = run('git status --porcelain').out;
  let forceEmpty = false;

  if (!statusOut) {
    const ans = await ask('  ℹ️  No changes to commit. Force empty commit? [y/N] ');
    if (ans.toLowerCase() !== 'y' && ans.toLowerCase() !== 'yes') {
      console.log('  Aborted.');
      process.exit(1);
    }
    forceEmpty = true;
  } else {
    console.log(`  ${statusOut.split('\n').length} file(s) changed`);
  }

  // --- 7. Changelog prompt ---
  console.log('\n📖 SecondaryBrain changelog check...');
  const vaultHint = process.env.VAULT_PATH || '';
  if (vaultHint) {
    console.log(`  Vault: ${vaultHint}`);
  }
  const changelogAns = await ask('  Did you update the changelog (_Changelog/YYYY-MM-DD.md)? [y/N] ');
  if (changelogAns.toLowerCase() !== 'y' && changelogAns.toLowerCase() !== 'yes') {
    console.log('  ✗ Please update the changelog first.');
    console.log('    Document what changed and why in _Changelog/YYYY-MM-DD.md');
    process.exit(1);
  }
  console.log('  ✓ Changelog confirmed');

  // --- 8. Commit message ---
  const msg = await ask('\n✏️  Commit message: ');
  if (!msg.trim()) {
    console.log('  ✗ Commit message required');
    process.exit(1);
  }

  // --- 9. Commit and push ---
  console.log('\n🚀 Pushing...');
  run('git add -A');

  const commitCmd = forceEmpty
    ? `git commit --allow-empty -m "${msg.replace(/"/g, '\\"')}"`
    : `git commit -m "${msg.replace(/"/g, '\\"')}"`;
  const commitResult = run(commitCmd);

  if (!commitResult.ok) {
    console.log(`  ✗ Commit failed:\n    ${commitResult.out}`);
    process.exit(1);
  }
  console.log('  ✓ Committed');

  const pushResult = run(`git push origin ${finalBranch}`);
  if (pushResult.ok) {
    console.log(`  ✓ Pushed to ${finalBranch}`);
    console.log(`  → ${displayUrl}`);
  } else {
    console.log(`  ✗ Push failed:\n    ${pushResult.out}`);
    console.log('  Check:');
    console.log('    - Remote URL correct?');
    console.log('    - You have push access?');
    console.log('    - Branch protection rules?');
    process.exit(1);
  }

  rl.close();
}

main().catch((e) => {
  console.error('Unexpected error:', e.message);
  process.exit(1);
  rl.close();
});

#!/bin/bash
# ⚔️ AIVO GUARDIAN: Local CI Pre-flight Check
# Philosophy: "Green Local, Green CI, Green Empire."

set -e

echo "🛡️ Starting Aivo Guardian Review..."

# 1. BRANCH SYNC CHECK
echo "🔍 Checking Branch Sync with origin/main..."
git fetch origin main > /dev/null 2>&1

LOCAL=$(git rev-parse @)
REMOTE=$(git rev-parse origin/main)
BASE=$(git merge-base @ origin/main)

if [ "$LOCAL" = "$REMOTE" ]; then
    echo "✅ Branch is Up-to-date."
elif [ "$LOCAL" = "$BASE" ]; then
    echo "❌ ERROR: Your branch is BEHIND origin/main. Please run 'git pull origin main' first."
    exit 1
elif [ "$REMOTE" = "$BASE" ]; then
    echo "✅ Branch is AHEAD (No conflicts detected)."
else
    echo "❌ ERROR: Branch has DIVERGED/CONFLICTS. Please merge or rebase with origin/main."
    exit 1
fi

# 2. THE POLICE (LINTING & FORMATTING)
echo "👮 Running The Police (Biome Linting)..."
export PATH="$HOME/.bun/bin:/usr/local/go/bin:$HOME/.foundry/bin:$PATH"
bun run lint

# 3. THE PROSECUTOR (TESTING SUITE)
echo "⚖️ Running The Prosecutor (Turbo Test Suite)..."
# Menjalankan seluruh tes sesuai mandat 100% Coverage
bun run test

echo "--------------------------------------------------"
echo "🛡️ GUARDIAN VERDICT: GREEN."
echo "✅ Everything is identical to CI. You are safe to push."
echo "--------------------------------------------------"
echo "Command suggestion: git push origin $(git branch --show-current)"

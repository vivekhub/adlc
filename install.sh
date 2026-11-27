#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/vivekhub/adlc.git"
SKILLS=("srv-spec-plan" "srv-spec-execute" "srv-spec-revise")
BASE_DIR="."

if [[ "${1:-}" == "--global" || "${1:-}" == "-g" ]]; then
  BASE_DIR="$HOME"
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Fetching ADLC skills from vivekhub/adlc..."
git clone --depth 1 "$REPO_URL" "$TMP_DIR" >/dev/null 2>&1

for agent_dir in ".claude/skills" ".codex/skills" ".opencode/skills"; do
  target="$BASE_DIR/$agent_dir"
  mkdir -p "$target"
  for skill in "${SKILLS[@]}"; do
    rm -rf "$target/$skill"
    cp -r "$TMP_DIR/skills/$skill" "$target/$skill"
  done
done

echo "Installed ADLC skills (srv-spec-plan, srv-spec-execute, srv-spec-revise) by @vivekhub into $BASE_DIR!"

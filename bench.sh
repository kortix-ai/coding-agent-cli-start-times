#!/bin/bash
# Install each coding-agent CLI the way its docs say, then time its first start and five more (median).
export DEBIAN_FRONTEND=noninteractive
ms() { echo $(( ($2 - $1) / 1000000 )); }
s=$(date +%s%N); apt-get update -qq >/dev/null 2>&1; apt-get install -y -qq nodejs npm >/dev/null 2>&1; e=$(date +%s%N)
printf 'harness\tinstall_ms\tfirst_start_ms\twarm_start_ms\tversion\n'
printf 'node+npm (apt)\t%s\t-\t-\t%s\n' "$(ms $s $e)" "$(node --version)"
while IFS='^' read -r name install bin; do
  s=$(date +%s%N); sh -c "$install" >/tmp/install.log 2>&1; rc=$?; e=$(date +%s%N); inst=$(ms $s $e)
  s=$(date +%s%N); v=$("$bin" --version 2>&1 | head -1); vrc=$?; e=$(date +%s%N); first=$(ms $s $e)
  if ! command -v "$bin" >/dev/null || ! "$bin" --version >/dev/null 2>&1; then
    printf '%s\t%s\t-\t-\tfailed (install exit %s): %s\n' "$name" "$inst" "$rc" "$(printf '%s' "$v" | tr '\t\n' '  ' | cut -c1-120)"; continue; fi
  w=$(for i in 1 2 3 4 5; do s=$(date +%s%N); "$bin" --version >/dev/null 2>&1; e=$(date +%s%N); ms $s $e; done | sort -n | sed -n 3p)
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$inst" "$first" "$w" "$v"
done <<'LIST'
Claude Code^npm install -g --no-audit --no-fund @anthropic-ai/claude-code^claude
Codex CLI^npm install -g --no-audit --no-fund @openai/codex^codex
Gemini CLI^npm install -g --no-audit --no-fund @google/gemini-cli^gemini
Qwen Code^npm install -g --no-audit --no-fund @qwen-code/qwen-code^qwen
LIST

#!/usr/bin/env python3
import json, re, subprocess, sys

data = json.load(sys.stdin)
cmd = data.get("tool_input", {}).get("command", "")

if re.search(r"\bgit\s+commit\b", cmd) and "--no-edit" not in cmd:
    if not re.search(r"\b(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([\w./-]+\))?!?: \S", cmd):
        print("Message hors Conventional Commits : utilise /commit-commands:commit.", file=sys.stderr)
        sys.exit(2)

if re.search(r"\bgit\s+push\b", cmd):
    branch = subprocess.run(["git", "branch", "--show-current"], cwd=data.get("cwd"),
                            capture_output=True, text=True).stdout.strip()
    if branch in ("main", "master") or re.search(r"\b(main|master)\b", cmd):
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "ask",
            "permissionDecisionReason": f"Push direct sur {branch or 'main'}, confirme."}}))

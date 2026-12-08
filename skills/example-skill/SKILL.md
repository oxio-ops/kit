---
name: example-skill
description: Example shared skill demonstrating how to invoke a remote Go CLI tool via `go run`.
---

# Example Skill

Use this skill when you need to run the example Go-based diagnostic CLI tool against the current workspace.

## Prerequisites

- Ensure `go` is available on `$PATH`.

## Instructions

1. Run the remote Go tool directly without installing it locally:
   ```bash
   go run github.com/yourname/yourtool@latest --path .
   ```
2. Inspect the command output and summarize any warnings or errors for the user.
3. If the command fails because `go` is missing or cannot reach the module proxy, report the error clearly instead of falling back to ad-hoc scripts.

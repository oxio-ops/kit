#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
SHARED_DIR="$REPO_ROOT/.agents/shared"

if ! command -v go >/dev/null 2>&1; then
  echo "Warning: 'go' was not found in PATH. Shared Go-based tools and MCP servers require Go." >&2
fi

sync_dir() {
  local src="$1"
  local dest="$2"
  local rel_prefix="$3"

  mkdir -p "$dest"

  # Remove stale symlinks pointing into shared/ while leaving repo-local files untouched.
  local entry target
  for entry in "$dest"/*; do
    [ -L "$entry" ] || continue
    target="$(readlink "$entry")"
    if [[ "$target" == *shared/* ]] && [ ! -e "$entry" ]; then
      rm -f "$entry"
    fi
  done

  [ -d "$src" ] || return 0

  # Symlink each item from shared into destination, skipping local non-symlink overrides.
  local item name dest_path
  for item in "$src"/*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    dest_path="$dest/$name"

    if [ -e "$dest_path" ] && [ ! -L "$dest_path" ]; then
      echo "Skipping '$dest_path': local override exists."
      continue
    fi

    if [ -L "$dest_path" ] && [[ "$(readlink "$dest_path")" != *shared/* ]]; then
      echo "Skipping '$dest_path': local symlink exists."
      continue
    fi

    ln -sfn "$rel_prefix/$name" "$dest_path"
  done
}

sync_dir "$SHARED_DIR/skills" "$REPO_ROOT/.agents/skills" "../shared/skills"
sync_dir "$SHARED_DIR/agents" "$REPO_ROOT/.agents/agents" "../shared/agents"

# Merge shared mcp.json with optional repo-local .agents/mcp.local.json into .mcp.json.
SHARED_MCP="$SHARED_DIR/mcp.json"
LOCAL_MCP="$REPO_ROOT/.agents/mcp.local.json"
OUT_MCP="$REPO_ROOT/.mcp.json"

if [ -f "$SHARED_MCP" ]; then
  if [ -f "$LOCAL_MCP" ]; then
    if ! command -v jq >/dev/null 2>&1; then
      echo "Error: 'jq' is required to merge '$LOCAL_MCP' with '$SHARED_MCP'. Please install jq and re-run." >&2
      exit 1
    fi
    jq -s '.[0] * .[1]' "$SHARED_MCP" "$LOCAL_MCP" > "$OUT_MCP"
  else
    cp "$SHARED_MCP" "$OUT_MCP"
  fi
fi

echo "Shared agent toolkit installed into '$REPO_ROOT'."

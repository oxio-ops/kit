# oxio-ops-kit

A shared, portable AI agent toolkit (skills, subagents, MCP server definitions, and exceptional local tools) designed to be mounted as a Git submodule at `.agents/shared` inside host repositories.

Mounting at `.agents/shared` keeps shared assets isolated from repository-specific files in `.agents/`, while `install.sh` symlinks them into place and merges MCP configuration without clobbering local overrides.

## Repository Layout

```text
.
├── .gitignore
├── README.md
├── install.sh              # Syncs symlinks and merges MCP config in the host repo
├── mcp.json                # Shared MCP server definitions
├── skills/                 # Shared agent skills (symlinked into .agents/skills/)
│   └── example-skill/
│       └── SKILL.md
├── agents/                 # Shared subagent definitions (symlinked into .agents/agents/)
│   └── example-agent.md
└── tools/                  # Reserved strictly for non-Go exceptions
    └── README.md
```

## Prerequisites

Host machines should have the following installed:

- **Go (`go`)**: Required to run remote Go-based CLI tools and MCP servers via `go run`.
- **`jq`**: Required by `install.sh` when merging `.agents/shared/mcp.json` with a repo-local `.agents/mcp.local.json`.

## Tools Policy

- **Go-first (default):** Do not distribute standard tools in `tools/`. Tools should be written in Go and invoked remotely via:
  ```bash
  go run github.com/yourname/yourtool@latest [args]
  ```
- **Exceptions (`tools/`):** The `tools/` directory is strictly reserved for cases where `go run` is not possible—such as third-party binaries/scripts or private internal tools. See [tools/README.md](tools/README.md) for details.

## Usage in Host Repositories

### Initial Setup

Run from the root of your host repository:

```bash
git submodule add <repo-url> .agents/shared && ./.agents/shared/install.sh
```

### Updating

Pull the latest version of the shared toolkit and re-sync symlinks and MCP config:

```bash
git submodule update --remote .agents/shared && ./.agents/shared/install.sh
```

## Local Overrides

- **Skills & Agents:** `install.sh` creates relative symlinks in `.agents/skills/` and `.agents/agents/`. If a host repository already defines a local (non-symlink) file or directory with the same name, `install.sh` skips it so local overrides are preserved.
- **MCP Configuration:** Add repo-specific MCP servers in `.agents/mcp.local.json`. Running `install.sh` deep-merges `.agents/shared/mcp.json` and `.agents/mcp.local.json` into `.mcp.json` at the repository root (with local entries taking precedence).

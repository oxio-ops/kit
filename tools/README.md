# Tools Directory (Exceptions Only)

This directory is **intentionally empty by default**.

## Policy

Standard tools in this toolkit are Go-based and invoked remotely via:

```bash
go run github.com/yourname/yourtool@latest [args]
```

Only place files in `tools/` when `go run` is **not possible**, such as:

- Third-party scripts or prebuilt binaries that cannot be distributed as Go modules.
- Private internal tools that cannot be fetched remotely.

## Maintainer Checklist

When committing a script to `tools/`, make sure it has executable permissions tracked in Git:

```bash
chmod +x tools/your-script.sh
git update-index --chmod=+x tools/your-script.sh
```

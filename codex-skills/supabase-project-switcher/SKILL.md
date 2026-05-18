---
name: supabase-project-switcher
description: Switch a workspace between Supabase projects safely. Use when configuring or verifying Supabase MCP project_ref/read_only settings, Codex MCP global config, supabase link, project-scoped .mcp.json files, local env references, GitHub secrets, or backend-ops trackers across multiple Supabase projects or organizations.
---

# Supabase Project Switcher

Use this skill to point the current workspace and Codex MCP setup at the intended Supabase project without accidentally changing schema, data, or production behavior.

## Safety Rules

- Default MCP to `read_only=true`.
- Verify the intended project ref before changing anything.
- Do not run migrations, seeds, destructive SQL, project transfer, project pause/restore, RLS changes, Auth provider changes, Storage changes, or secret rotation unless the user explicitly asks for that specific action.
- Never print full database URLs, passwords, service-role keys, secret keys, PATs, or JWTs.
- If Supabase app connector tools disagree with `codex mcp get supabase` or `supabase projects list`, report the mismatch and prefer explicitly verified CLI/MCP state for read-only checks.
- Keep repo-local trackers/docs synchronized when they exist, especially `docs/backend-ops-tracker.md` and `project-tracker.md`.

## Standard Workflow

1. Resolve the intended project ref from user input, repo docs, `.mcp.json`, `supabase/.temp/project-ref`, env files, or `supabase projects list`.
2. Validate the project ref shape and confirm the project appears in `supabase projects list` when possible.
3. Configure repo-local `.mcp.json`:

```json
{
  "mcpServers": {
    "supabase": {
      "type": "http",
      "url": "https://mcp.supabase.com/mcp?project_ref=<ref>&read_only=true"
    }
  }
}
```

4. Configure Codex global MCP for the active workspace:

```bash
codex mcp remove supabase
codex mcp add supabase --url "https://mcp.supabase.com/mcp?project_ref=<ref>&read_only=true"
codex mcp get supabase
```

5. Link Supabase CLI:

```bash
supabase link --project-ref "<ref>" --yes
```

If the CLI needs a database password, use `SUPABASE_DB_PASSWORD` or ask the user to provide/sign in. Do not expose the password.

6. Verify with read-only checks:

```bash
curl -so /dev/null -w "%{http_code}" "https://mcp.supabase.com/mcp?project_ref=<ref>&read_only=true"
supabase projects list -o json
supabase db query --linked "select current_database(), current_setting('server_version');" -o json
```

Expected MCP endpoint result without OAuth is `401`, which confirms the endpoint is reachable.

## Helper Script

For routine switching, use:

```bash
/Users/justin.johnson/.codex/skills/supabase-project-switcher/scripts/switch_supabase_project.sh <project-ref>
```

Options:

- `--write-enabled`: omit `read_only=true` from the MCP URL. Use only with explicit user approval.
- `--skip-codex`: update `.mcp.json` and Supabase CLI link only.
- `--skip-link`: update MCP settings only.
- `--project-name NAME`: include a label in output.

The script intentionally does not update app env files, GitHub secrets, Cloudflare secrets, database schema, or tracker docs. Do those separately and explicitly.

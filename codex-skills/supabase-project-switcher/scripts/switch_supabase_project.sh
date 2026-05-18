#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: switch_supabase_project.sh <project-ref> [options]

Options:
  --write-enabled       Configure MCP without read_only=true. Requires explicit user approval.
  --skip-codex          Do not update Codex global MCP config.
  --skip-link           Do not run supabase link.
  --project-name NAME   Optional label for output only.
  -h, --help            Show this help.

Environment:
  SUPABASE_DB_PASSWORD  Optional database password passed to supabase link.
USAGE
}

project_ref=""
read_only="true"
skip_codex="false"
skip_link="false"
project_name=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --write-enabled)
      read_only="false"
      shift
      ;;
    --skip-codex)
      skip_codex="true"
      shift
      ;;
    --skip-link)
      skip_link="true"
      shift
      ;;
    --project-name)
      project_name="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -n "$project_ref" ]]; then
        echo "Only one project ref is allowed." >&2
        exit 2
      fi
      project_ref="$1"
      shift
      ;;
  esac
done

if [[ -z "$project_ref" ]]; then
  usage >&2
  exit 2
fi

if [[ ! "$project_ref" =~ ^[a-z0-9]{20}$ ]]; then
  echo "Project ref must be 20 lowercase letters/digits: $project_ref" >&2
  exit 2
fi

if [[ "$read_only" == "true" ]]; then
  mcp_url="https://mcp.supabase.com/mcp?project_ref=${project_ref}&read_only=true"
else
  mcp_url="https://mcp.supabase.com/mcp?project_ref=${project_ref}"
fi

python3 - "$mcp_url" <<'PY'
import json
import sys
from pathlib import Path

url = sys.argv[1]
path = Path(".mcp.json")
if path.exists():
    data = json.loads(path.read_text())
else:
    data = {}
servers = data.setdefault("mcpServers", {})
servers["supabase"] = {"type": "http", "url": url}
path.write_text(json.dumps(data, indent=2) + "\n")
PY

if [[ "$skip_codex" != "true" ]]; then
  if command -v codex >/dev/null 2>&1; then
    codex mcp remove supabase >/dev/null 2>&1 || true
    codex mcp add supabase --url "$mcp_url" >/dev/null
  else
    echo "codex command not found; skipped global MCP config." >&2
  fi
fi

if [[ "$skip_link" != "true" ]]; then
  if command -v supabase >/dev/null 2>&1; then
    if [[ -n "${SUPABASE_DB_PASSWORD:-}" ]]; then
      supabase link --project-ref "$project_ref" --password "$SUPABASE_DB_PASSWORD" --yes
    else
      supabase link --project-ref "$project_ref" --yes
    fi
  else
    echo "supabase command not found; skipped CLI link." >&2
  fi
fi

echo "Configured Supabase project ${project_name:+$project_name }(${project_ref})"
echo "MCP URL: $mcp_url"

if command -v codex >/dev/null 2>&1 && [[ "$skip_codex" != "true" ]]; then
  codex mcp get supabase || true
fi

if command -v curl >/dev/null 2>&1; then
  status="$(curl -so /dev/null -w "%{http_code}" "$mcp_url" || true)"
  echo "MCP endpoint HTTP status: $status"
fi

if command -v supabase >/dev/null 2>&1; then
  supabase projects list -o json 2>/dev/null | jq --arg ref "$project_ref" -r '.[] | select(.ref==$ref) | {name,ref,organization_id,region,status,linked}' 2>/dev/null || true
fi

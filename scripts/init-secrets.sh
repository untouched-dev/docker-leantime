#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SECRETS_DIR="${LEANTIME_SECRETS_DIR:-${ROOT_DIR}/secrets}"
DB_SECRET="${SECRETS_DIR}/leantime_agora_password"
SESSION_SECRET="${SECRETS_DIR}/leantime_session_password"

if ! command -v openssl >/dev/null 2>&1; then
    echo "openssl is required to generate the session secret" >&2
    exit 1
fi

mkdir -p "${SECRETS_DIR}"
chmod 700 "${SECRETS_DIR}"

if [[ ! -s "${DB_SECRET}" ]]; then
    echo "Missing ${DB_SECRET}. It must match Agora's 'leantime' account password." >&2
    exit 1
fi

if [[ ! -s "${SESSION_SECRET}" ]]; then
    umask 077
    openssl rand -hex 32 | tr -d '\n' > "${SESSION_SECRET}"
fi

chmod 600 "${DB_SECRET}" "${SESSION_SECRET}"
echo "Leantime secrets are ready (host files mode 600)."

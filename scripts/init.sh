#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage:
  scripts/init.sh "<project_name>" [destination_root]

Examples:
  scripts/init.sh "my_project"
  scripts/init.sh "my_project" /tmp
EOF
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$(cd "${SCRIPT_DIR}/../template" && pwd)"

PROJECT_NAME="$1"
DEST_ROOT="${2:-.}"

if [[ ! -d "${TEMPLATE_DIR}" ]]; then
    echo "Template directory not found: ${TEMPLATE_DIR}" >&2
    exit 1
fi

slugify() {
    local input="$1"
    local slug
    slug="$(printf '%s' "${input}" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//; s/-+/-/g')"
    printf '%s' "${slug}"
}

escape_sed_replacement() {
    printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'
}

PROJECT_SLUG="$(slugify "${PROJECT_NAME}")"
if [[ -z "${PROJECT_SLUG}" ]]; then
    echo "Project name must include at least one alphanumeric character." >&2
    exit 1
fi

PACKAGE_NAME="${PROJECT_SLUG//-/_}"
TARGET_DIR="${DEST_ROOT%/}/${PROJECT_SLUG}"
CURRENT_YEAR="$(date +%Y)"

get_git_config() {
    local key="$1"
    git config --get "${key}" 2>/dev/null || git config --global --get "${key}" 2>/dev/null || true
}

AUTHOR_NAME="${AUTHOR_NAME:-$(get_git_config user.name)}"
AUTHOR_EMAIL="${AUTHOR_EMAIL:-$(get_git_config user.email)}"

if [[ -z "${AUTHOR_NAME}" ]]; then
    AUTHOR_NAME="Your Name"
fi
if [[ -z "${AUTHOR_EMAIL}" ]]; then
    AUTHOR_EMAIL="you@example.com"
fi

if [[ -e "${TARGET_DIR}" ]]; then
    echo "Target already exists: ${TARGET_DIR}" >&2
    exit 1
fi

mkdir -p "${TARGET_DIR}"
cp -R "${TEMPLATE_DIR}/." "${TARGET_DIR}"

while IFS= read -r -d '' path; do
    new_path="${path//__PACKAGE_NAME__/${PACKAGE_NAME}}"
    if [[ "${path}" != "${new_path}" ]]; then
        mv "${path}" "${new_path}"
    fi
done < <(find "${TARGET_DIR}" -depth \( -name '*__PACKAGE_NAME__*' \) -print0)

PROJECT_NAME_ESCAPED="$(escape_sed_replacement "${PROJECT_NAME}")"
PROJECT_SLUG_ESCAPED="$(escape_sed_replacement "${PROJECT_SLUG}")"
PACKAGE_NAME_ESCAPED="$(escape_sed_replacement "${PACKAGE_NAME}")"
AUTHOR_NAME_ESCAPED="$(escape_sed_replacement "${AUTHOR_NAME}")"
AUTHOR_EMAIL_ESCAPED="$(escape_sed_replacement "${AUTHOR_EMAIL}")"
CURRENT_YEAR_ESCAPED="$(escape_sed_replacement "${CURRENT_YEAR}")"

while IFS= read -r -d '' file; do
    sed \
        -e "s/__PROJECT_NAME__/${PROJECT_NAME_ESCAPED}/g" \
        -e "s/__PROJECT_SLUG__/${PROJECT_SLUG_ESCAPED}/g" \
        -e "s/__PACKAGE_NAME__/${PACKAGE_NAME_ESCAPED}/g" \
        -e "s/__AUTHOR_NAME__/${AUTHOR_NAME_ESCAPED}/g" \
        -e "s/__AUTHOR_EMAIL__/${AUTHOR_EMAIL_ESCAPED}/g" \
        -e "s/__CURRENT_YEAR__/${CURRENT_YEAR_ESCAPED}/g" \
        "${file}" > "${file}.tmp"
    mv "${file}.tmp" "${file}"
done < <(find "${TARGET_DIR}" -type f -print0)

echo "Created project from template:"
echo "  name: ${PROJECT_NAME}"
echo "  slug: ${PROJECT_SLUG}"
echo "  package: ${PACKAGE_NAME}"
echo "  author: ${AUTHOR_NAME} <${AUTHOR_EMAIL}>"
echo "  path: ${TARGET_DIR}"

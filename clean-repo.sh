#!/usr/bin/env bash
#
# clean-repo.sh — Remove untracked files from the repository,
# keeping only repo files plus INSTRUCTIONS.md and prompt.txt.
#
# Usage:
#   ./clean-repo.sh         # Remove untracked files
#   ./clean-repo.sh -n      # Dry-run: show what would be removed
#   ./clean-repo.sh -x      # Also remove git-ignored files
#   ./clean-repo.sh -p      # Post-install: remove installer artifacts, keep running VM
#
# Flags:
#   -n   Dry-run mode (no changes made)
#   -x   Include git-ignored files in cleanup
#   -p   Post-install cleanup (removes installer files, keeps macOS.vdi)
#   -h   Show this help message
#

set -euo pipefail

# ── Defaults ────────────────────────────────────────────────────────
DRY_RUN=0
CLEAN_IGNORED=0
POST_INSTALL=0

# ── Functions ───────────────────────────────────────────────────────
usage() {
    cat <<'EOF'
Usage: clean-repo.sh [OPTIONS]

Options:
  -n    Dry-run mode (show what would be removed without deleting)
  -x    Also remove git-ignored files
  -p    Post-install cleanup (remove installer artifacts, keep macOS.vdi)
  -h    Show this help message

Removes untracked files from the repository while preserving:
  - Tracked files (LICENSE, README.md, macos-guest-virtualbox.sh)
  - INSTRUCTIONS.md
  - prompt.txt

The -p flag removes all git-ignored files EXCEPT macOS.vdi (the running VM),
including: installer parts, .pkg, bootable installer VDI, base system VDI,
.dmg, .chunklist, .plist, .viso, .bin, .txt, .nsh, .zip, .efi files.
EOF
    exit 0
}

die() {
    printf 'Error: %s\n' "$1" >&2
    exit 1
}

# ── Parse arguments ─────────────────────────────────────────────────
while getopts ":nxph" opt; do
    case ${opt} in
        n) DRY_RUN=1 ;;
        x) CLEAN_IGNORED=1 ;;
        p) POST_INSTALL=1 ;;
        h) usage ;;
        :) die "Option -${OPTARG} requires an argument" ;;
        \?) die "Unknown option: -${OPTARG}" ;;
    esac
done
shift $((OPTIND - 1))

# ── Verify we are inside a git repository ──────────────────────────
if [[ ! -d ".git" ]]; then
    die "Not inside a git repository (no .git/ directory found)"
fi

# ── Build git clean command ────────────────────────────────────────
GIT_CLEAN_ARGS=(-f -d)

# Exclude files that must remain
GIT_CLEAN_ARGS+=(--exclude='INSTRUCTIONS.md')
GIT_CLEAN_ARGS+=(--exclude='prompt.txt')
GIT_CLEAN_ARGS+=(--exclude='clean-repo.sh')
GIT_CLEAN_ARGS+=(--exclude='.gitignore')

# Post-install mode: remove all git-ignored installer artifacts but keep macOS.vdi
if (( POST_INSTALL )); then
    GIT_CLEAN_ARGS+=(-x)
    GIT_CLEAN_ARGS+=(--exclude='macOS.vdi')
# Optionally include git-ignored files
elif (( CLEAN_IGNORED )); then
    GIT_CLEAN_ARGS+=(-x)
fi

# Dry-run mode
if (( DRY_RUN )); then
    GIT_CLEAN_ARGS+=(-n)
    echo "=== DRY RUN — no files will be deleted ==="
    echo
fi

# ── List untracked files before cleaning ────────────────────────────
if (( DRY_RUN )); then
    echo "Untracked files that WOULD be removed:"
    echo "---"
    git clean "${GIT_CLEAN_ARGS[@]}" 2>&1 || true
    echo "---"
    echo
    echo "Files that WILL remain:"
else
    echo "Removing untracked files..."
    echo
    git clean "${GIT_CLEAN_ARGS[@]}" 2>&1 || true
    echo
    echo "Files that remain:"
fi

# ── Show remaining files ───────────────────────────────────────────
git ls-files --cached --others --exclude-standard | sort
echo
echo "Done."

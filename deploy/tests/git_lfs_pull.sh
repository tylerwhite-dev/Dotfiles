#!/usr/bin/env bash
set -Eeuo pipefail

script_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "${script_root}/logic/load.sh"

fixture_dir="$(mktemp -d)"
trap 'rm -rf -- "$fixture_dir"' EXIT
repo_dir="${fixture_dir}/repo"
mkdir -p "${repo_dir}" "${fixture_dir}/bin" "${fixture_dir}/empty-bin"
repo_pwd="$(cd -- "$repo_dir" && pwd)"
export GIT_LFS_FIXTURE_CALLS="${fixture_dir}/calls"
export GIT_LFS_FIXTURE_LIST="${fixture_dir}/list"
export GIT_LFS_FIXTURE_LIST_STATUS=0
export GIT_LFS_FIXTURE_PULL_STATUS=0

cat > "${fixture_dir}/bin/git-lfs" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
printf '%s:%s\n' "$PWD" "$*" >> "$GIT_LFS_FIXTURE_CALLS"
case "$1" in
  ls-files)
    cat "$GIT_LFS_FIXTURE_LIST"
    exit "$GIT_LFS_FIXTURE_LIST_STATUS"
    ;;
  pull)
    exit "$GIT_LFS_FIXTURE_PULL_STATUS"
    ;;
  *) exit 2 ;;
esac
MOCK
chmod +x "${fixture_dir}/bin/git-lfs"
PATH="${fixture_dir}/bin:${PATH}"

reports=()
error_report() { reports+=("$1"); }
reset_fixture() {
  reports=()
  : > "$GIT_LFS_FIXTURE_CALLS"
  GIT_LFS_FIXTURE_LIST_STATUS=0
  GIT_LFS_FIXTURE_PULL_STATUS=0
}

# Missing Git LFS is reported before any repository command runs.
(
  PATH="${fixture_dir}/empty-bin"
  executor_brew_bin() { printf '%s\n' "${fixture_dir}/missing-brew"; }
  reports=()
  error_report() { reports+=("$1"); }
  actual=0
  action_git_lfs_pull fedora "$repo_dir" >/dev/null 2>&1 || actual=$?
  [[ "$actual" == 1 && "${reports[*]}" == error.command_missing ]]
)
[[ ! -s "$GIT_LFS_FIXTURE_CALLS" ]]

# A repository without LFS files needs no pull.
reset_fixture
: > "$GIT_LFS_FIXTURE_LIST"
action_git_lfs_pull fedora "$repo_dir" >/dev/null
[[ "$(cat "$GIT_LFS_FIXTURE_CALLS")" == "${repo_pwd}:ls-files" ]]
[[ "${#reports[@]}" == 0 ]]

# Fully downloaded objects need no pull.
reset_fixture
printf '%s\n' \
  '6d95405198 * configs/Pictures/Wallpapers/forest.png' \
  '01a6ba7f27 * configs/Pictures/Wallpapers/mac-pro.png' > "$GIT_LFS_FIXTURE_LIST"
action_git_lfs_pull fedora "$repo_dir" >/dev/null
[[ "$(cat "$GIT_LFS_FIXTURE_CALLS")" == "${repo_pwd}:ls-files" ]]
[[ "${#reports[@]}" == 0 ]]

# An LFS pointer triggers one pull from the repository directory.
reset_fixture
printf '%s\n' \
  '6d95405198 * configs/Pictures/Wallpapers/forest.png' \
  '01a6ba7f27 - configs/Pictures/Wallpapers/mac-pro.png' > "$GIT_LFS_FIXTURE_LIST"
action_git_lfs_pull fedora "$repo_dir" >/dev/null
[[ "$(cat "$GIT_LFS_FIXTURE_CALLS")" == "${repo_pwd}:ls-files"$'\n'"${repo_pwd}:pull" ]]
[[ "${#reports[@]}" == 0 ]]

# Inspection failure stops before pull and reports the repository error.
reset_fixture
: > "$GIT_LFS_FIXTURE_LIST"
GIT_LFS_FIXTURE_LIST_STATUS=7
actual=0
action_git_lfs_pull fedora "$repo_dir" >/dev/null 2>&1 || actual=$?
[[ "$actual" == 1 && "${reports[*]}" == error.git_lfs_repository_failed ]]
[[ "$(cat "$GIT_LFS_FIXTURE_CALLS")" == "${repo_pwd}:ls-files" ]]

# Pull failure stops the procedure and reports the download error.
reset_fixture
printf '%s\n' '01a6ba7f27 - configs/Pictures/Wallpapers/mac-pro.png' > "$GIT_LFS_FIXTURE_LIST"
GIT_LFS_FIXTURE_PULL_STATUS=9
actual=0
action_git_lfs_pull fedora "$repo_dir" >/dev/null 2>&1 || actual=$?
[[ "$actual" == 1 && "${reports[*]}" == error.git_lfs_pull_failed ]]
[[ "$(cat "$GIT_LFS_FIXTURE_CALLS")" == "${repo_pwd}:ls-files"$'\n'"${repo_pwd}:pull" ]]

printf 'Git LFS pull validation passed.\n'

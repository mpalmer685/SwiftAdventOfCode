# shellcheck shell=bash disable=SC2034 # variables here are used by the scripts that source this file
# Shared helpers for the ./run and ./profile scripts. Source this file; don't execute it.
# Written for the macOS system bash (3.2): no namerefs, associative arrays, etc.

# Run everything from the repo root: aoc reads Data/ and Benchmarks/ relative to the cwd.
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root" || exit 1

year=$(date +'%Y')
today_day=$(date +'%-d')

# Swift Build (the default build system since Swift 6.4) shares one build tree
# between debug and release, so switching configs triggers a full rebuild.
# Giving release its own scratch path keeps both configs incremental.
release_scratch_args=(--scratch-path .build/scratch-release)

# Prints the day number for a "today" or numeric argument; fails on anything else.
resolve_day() {
    case $1 in
        today)
            echo "$today_day"
            ;;
        '' | *[!0-9]*)
            echo "Expected a day number or 'today', got '$1'" >&2
            return 1
            ;;
        *)
            echo "$1"
            ;;
    esac
}

# Prints the command (shell-quoted), then runs it.
run_logged() {
    echo "Running: $(printf '%q ' "$@")"
    "$@"
}

# Builds the aoc executable in release and sets aoc_bin to its path.
build_release_aoc() {
    run_logged swift build -c release "${release_scratch_args[@]}" --product aoc || return 1
    aoc_bin="$(swift build -c release "${release_scratch_args[@]}" --show-bin-path)/aoc"
}

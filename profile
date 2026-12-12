#!/usr/bin/env bash

# Records a release run of one puzzle under Instruments (xctrace) and opens the trace.
#
# Usage:
#    ./profile <day>|today [--part 1|2] [--year <year>] [--template <name>] [--no-open]
#
# Runs pass -x so profiler-inflated timings aren't saved as benchmarks, and
# --non-interactive so a run never stops at a prompt.
#
# Recordings with the same year/day/part/template are appended as named runs to one
# Traces/*.trace file, so Instruments can compare before and after a change.
# List templates with: xcrun xctrace list templates

source "$(dirname "${BASH_SOURCE[0]}")/scripts/common.sh"

usage() {
    echo "Usage: ./profile <day>|today [--part 1|2] [--year <year>] [--template <name>] [--no-open]" >&2
    exit 1
}

[[ $# -gt 0 ]] || usage
day=$(resolve_day "$1") || usage
shift

part=""
template="Time Profiler"
open_trace=true

while [[ $# -gt 0 ]]; do
    case $1 in
        --part)
            part=$2
            shift 2
            ;;
        --year)
            year=$2
            shift 2
            ;;
        --template)
            template=$2
            shift 2
            ;;
        --no-open)
            open_trace=false
            shift
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage
            ;;
    esac
done

if [[ -n $part && $part != 1 && $part != 2 ]]; then
    echo "--part must be 1 or 2, got '$part'" >&2
    exit 1
fi

build_release_aoc || exit 1

slug=$(echo "$template" | tr '[:upper:]' '[:lower:]' | tr ' ' '-')
part_label=${part:+p$part}
trace="Traces/$year-day$(printf '%02d' "$day")-${part_label:-all}-$slug.trace"
mkdir -p Traces

record=(xcrun xctrace record --template "$template" --output "$trace")
if [[ -e $trace ]]; then
    # xctrace requires --append-run for an existing trace (and ignores --template then,
    # which is why the template is part of the file name).
    record+=(--append-run)
fi

revision=$(git rev-parse --short HEAD)
if [[ -n $(git status --porcelain --untracked-files=no) ]]; then
    revision+="-dirty"
fi
record+=(--run-name "$(date +'%Y-%m-%d %H:%M:%S') @ $revision")

aoc_args=(--year "$year" --day "$day" -x --non-interactive)
if [[ -n $part ]]; then
    aoc_args+=(--part "$part")
fi

run_logged "${record[@]}" --target-stdout - --launch -- "$aoc_bin" "${aoc_args[@]}"

if [[ ! -e $trace ]]; then
    echo "Recording failed: no trace at $trace" >&2
    exit 1
fi

echo "Trace: $trace"
if $open_trace; then
    open "$trace"
fi

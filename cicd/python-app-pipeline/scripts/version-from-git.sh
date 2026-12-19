#!/usr/bin/env bash
#
# Print a SemVer version for HEAD, derived from the nearest release tag.
# The Build stage runs this; it runs the same way in a local clone.

set -euo pipefail

readonly PROG=${0##*/}

usage() {
  cat <<EOF
Usage: $PROG [-p PREFIX] [-f FORMAT]

Print the version of HEAD, derived from the nearest release tag.
A release tag is PREFIX followed by MAJOR.MINOR.PATCH, e.g. v1.4.2.
Tags with a pre-release suffix (v1.5.0-rc.1) are ignored.

  HEAD is tagged PREFIX1.4.2       1.4.2
  5 commits after PREFIX1.4.2      1.4.3-dev.5     (pep440: 1.4.3.dev5)
  no release tag yet, 12 commits   0.0.1-dev.12    (pep440: 0.0.1.dev12)

Options:
  -p, --tag-prefix PREFIX   tag prefix to match (default: v)
  -f, --format FORMAT       semver (default), or pep440 for Python packaging
  -h, --help                show this help

Exit codes:
  0  version printed on stdout
  1  git missing, not inside a work tree, or no commits yet
  2  bad arguments
  3  shallow clone, so tags or history are missing (Azure Pipelines: fetchDepth: 0)
  4  nearest release tag is not PREFIX followed by MAJOR.MINOR.PATCH
EOF
}

die() {
  local code=$1
  shift
  printf '%s: %s\n' "$PROG" "$*" >&2
  exit "$code"
}

have() {
  command -v "$1" >/dev/null 2>&1
}

main() {
  local prefix=v format=semver

  while (($# > 0)); do
    case $1 in
      -p | --tag-prefix)
        (($# >= 2)) || die 2 "$1 needs a value"
        prefix=$2
        shift 2
        ;;
      --tag-prefix=*)
        prefix=${1#*=}
        shift
        ;;
      -f | --format)
        (($# >= 2)) || die 2 "$1 needs a value"
        format=$2
        shift 2
        ;;
      --format=*)
        format=${1#*=}
        shift
        ;;
      -h | --help)
        usage
        exit 0
        ;;
      *)
        usage >&2
        die 2 "unknown argument: $1"
        ;;
    esac
  done

  case $format in
    semver | pep440) ;;
    *) die 2 "unknown format '$format' (use semver or pep440)" ;;
  esac

  have git || die 1 "git is not installed"
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die 1 "not inside a Git work tree"
  if [[ $(git rev-parse --is-shallow-repository) == true ]]; then
    die 3 "shallow clone, so tags and history are incomplete; fetch full history (Azure Pipelines: fetchDepth: 0)"
  fi

  local describe commits major minor patch
  local release_re='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
  if describe=$(git describe --tags --long --match "${prefix}[0-9]*" --exclude "${prefix}*-*" 2>/dev/null); then
    # describe looks like <tag>-<commits since tag>-g<abbreviated hash>
    local rest=${describe%-g*}
    commits=${rest##*-}
    local tag=${rest%-*}
    local core=${tag#"$prefix"}
    [[ $core =~ $release_re ]] || die 4 "nearest release tag '$tag' is not ${prefix}MAJOR.MINOR.PATCH"
    major=${BASH_REMATCH[1]}
    minor=${BASH_REMATCH[2]}
    patch=${BASH_REMATCH[3]}
  else
    commits=$(git rev-list --count HEAD 2>/dev/null) || die 1 "no commits yet"
    major=0 minor=0 patch=0
    printf '%s: no %sMAJOR.MINOR.PATCH tag yet, counting from 0.0.0\n' "$PROG" "$prefix" >&2
  fi

  local semver pep440
  if ((commits == 0)); then
    semver="$major.$minor.$patch"
    pep440=$semver
  else
    # Commits after a release belong to the next patch: 1.4.3-dev.5 sorts after
    # 1.4.2 and before 1.4.3, in SemVer and PEP 440 alike.
    local next="$major.$minor.$((patch + 1))"
    semver="$next-dev.$commits"
    pep440="$next.dev$commits"
  fi

  if [[ $format == pep440 ]]; then
    printf '%s\n' "$pep440"
  else
    printf '%s\n' "$semver"
  fi
}

main "$@"

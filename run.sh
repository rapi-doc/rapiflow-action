#!/usr/bin/env bash
# Runs `rapidoc flow run` for action.yml. Every input arrives as an environment variable (FLOW_*,
# and RAPIDOC_FLOW_OUTPUT_DIR, which the CLI reads itself), so nothing an input holds is run as
# shell code. Writes the step's outputs and exits 0: action.yml uploads the results first, then
# fails the step with the exit code.
set -uo pipefail

# Lists the CLI takes in a variable are comma-separated: new lines become commas
as_list() { printf '%s' "$1" | tr '\n' ',' | sed -e 's/,,*/,/g' -e 's/^,//' -e 's/,$//'; }

[ -n "${FLOW_WORKFLOW:-}" ] && export RAPIDOC_FLOW_WORKFLOW="$(as_list "$FLOW_WORKFLOW")"
[ -n "${FLOW_SKIP:-}" ] && export RAPIDOC_FLOW_SKIP="$(as_list "$FLOW_SKIP")"
[ -n "${FLOW_SERVER:-}" ] && export RAPIDOC_FLOW_SERVER="$(as_list "$FLOW_SERVER")"
if [ -n "${FLOW_INPUTS:-}" ]; then
  # A JSON object stays whole; key=value lines become a list
  case "$(printf '%s' "$FLOW_INPUTS" | sed -e 's/^[[:space:]]*//')" in
    "{"*) export RAPIDOC_FLOW_INPUT="$FLOW_INPUTS" ;;
    *) export RAPIDOC_FLOW_INPUT="$(as_list "$FLOW_INPUTS")" ;;
  esac
fi
[ "${FLOW_MOCK:-false}" = "true" ] && export RAPIDOC_FLOW_MOCK=true

packages=(-p "@rapidoc/cli@${FLOW_CLI_VERSION}")
[ "${FLOW_MOCK:-false}" = "true" ] && packages+=(-p "@rapidoc/mock@${FLOW_CLI_VERSION}")

# Files and extra options are split on white space, as on a command line (no quotes, no globbing)
set -f
read -r -d '' -a files < <(printf '%s\0' "${FLOW_FILES:-}")
read -r -d '' -a extra < <(printf '%s\0' "${FLOW_ARGS:-}")
set +f

# ${a[@]+"${a[@]}"}: an empty list is no argument, also under set -u in bash 3.2 (macOS runners)
npx --yes "${packages[@]}" rapidoc flow run ${files[@]+"${files[@]}"} ${extra[@]+"${extra[@]}"}
code=$?

case "$code" in
  0) result=passed ;;
  1) result=failed ;;
  *) result=error ;;
esac
dir="${RAPIDOC_FLOW_OUTPUT_DIR:-flow-results}"
case "$dir" in
  /*) ;;
  *) dir="$(pwd)/$dir" ;;
esac
{
  echo "exit-code=$code"
  echo "result=$result"
  echo "dir=$dir"
  echo "report=$dir/report.json"
  echo "html=$dir/report.html"
} >>"$GITHUB_OUTPUT"
exit 0

#!/bin/sh
set -eu
SKILL_ACTION=remove exec "$(dirname "$0")/install.sh" "$@"

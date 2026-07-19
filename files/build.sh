#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKSPACE="${SCRIPT_DIR}/../Ss6PlayerExamples/Ss6PlayerExamples (Mac).xcworkspace"
LOG_FILE="${SCRIPT_DIR}/out.log"

xcodebuild -workspace "$WORKSPACE" -scheme "Ss6PlayerExamplesEditor" -configuration "Development" build > "$LOG_FILE" 2>&1 || exit 1
xcodebuild -workspace "$WORKSPACE" -scheme "Ss6PlayerExamples" -configuration "Development" build > "$LOG_FILE" 2>&1 || exit 1

echo "Build Success!"
exit 0

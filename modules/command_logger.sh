#!/bin/bash

# Command Logging Module

run_and_log() {

    REPORT_FILE="$1"
    shift

    echo "" >> "$REPORT_FILE"
    echo "------------------------------------" >> "$REPORT_FILE"
    echo "Execution Time: $(date)" >> "$REPORT_FILE"

    printf "Command: " >> "$REPORT_FILE"
    printf "%s " "$@" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"

    echo "Command Output:" >> "$REPORT_FILE"

    "$@" >> "$REPORT_FILE" 2>&1

    COMMAND_STATUS=$?

    echo "Exit Status: $COMMAND_STATUS" >> "$REPORT_FILE"
    echo "------------------------------------" >> "$REPORT_FILE"
}

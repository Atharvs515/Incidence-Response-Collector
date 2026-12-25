#!/bin/bash

# System Information Collection Module

collect_system_info() {

   local REPORT_FILE="$1"

    echo "====================================" >> "$REPORT_FILE"
    echo "      SYSTEM INFORMATION REPORT" >> "$REPORT_FILE"
    echo "====================================" >> "$REPORT_FILE"

    echo "" >> "$REPORT_FILE"
    echo "SYSTEM DETAILS" >> "$REPORT_FILE"

    run_and_log "$REPORT_FILE" date

    run_and_log "$REPORT_FILE" hostname

    run_and_log "$REPORT_FILE" whoami

    run_and_log "$REPORT_FILE" uptime

    run_and_log "$REPORT_FILE" who

    run_and_log "$REPORT_FILE" sw_vers

    run_and_log "$REPORT_FILE" uname -a

    echo "" >> "$REPORT_FILE"
    echo "System Information Collection Completed." >> "$REPORT_FILE"

}

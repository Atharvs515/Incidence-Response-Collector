#!/bin/bash

# Process Information Collection Module

collect_process_info() {

   local REPORT_FILE="$1"

    echo "====================================" >> "$REPORT_FILE"
    echo "       PROCESS INFORMATION" >> "$REPORT_FILE"
    echo "====================================" >> "$REPORT_FILE"

    echo "" >> "$REPORT_FILE"
    echo "PROCESS DETAILS" >> "$REPORT_FILE"

    if command -v ps >/dev/null 2>&1; then

        run_and_log "$REPORT_FILE" ps -A -o pid,ppid,user,%cpu,%mem,etime,comm

    else

        echo "ERROR: ps command unavailable." >> "$REPORT_FILE"

    fi

    echo "" >> "$REPORT_FILE"
    echo "Process Information Collection Completed." >> "$REPORT_FILE"

}

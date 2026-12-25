#!/bin/bash

# Network Information Collection Module

collect_network_info() {

   local REPORT_FILE="$1"

    echo "====================================" >> "$REPORT_FILE"
    echo "       NETWORK INFORMATION" >> "$REPORT_FILE"
    echo "====================================" >> "$REPORT_FILE"

    echo "" >> "$REPORT_FILE"
    echo "NETWORK INTERFACE DETAILS" >> "$REPORT_FILE"

    if command -v ifconfig >/dev/null 2>&1; then

        run_and_log "$REPORT_FILE" ifconfig -a

    else

        echo "ERROR: ifconfig command unavailable." >> "$REPORT_FILE"

    fi

    echo "" >> "$REPORT_FILE"
    echo "Network Information Collection Completed." >> "$REPORT_FILE"

}

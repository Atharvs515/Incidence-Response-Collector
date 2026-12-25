
#!/bin/bash

# Mounted Filesystem Collection Module

collect_filesystem_info() {

    local REPORT_FILE="$1"

    echo "====================================" >> "$REPORT_FILE"
    echo "     MOUNTED FILESYSTEM INFORMATION" >> "$REPORT_FILE"
    echo "====================================" >> "$REPORT_FILE"

    echo "" >> "$REPORT_FILE"
    echo "Collection Time:" >> "$REPORT_FILE"
    date >> "$REPORT_FILE"

    echo "" >> "$REPORT_FILE"
    echo "Filesystem Disk Usage:" >> "$REPORT_FILE"

    if command -v df >/dev/null 2>&1; then

        df -h >> "$REPORT_FILE" 2>&1

    else

        echo "ERROR: df command unavailable." >> "$REPORT_FILE"

    fi

    echo "" >> "$REPORT_FILE"
    echo "Mounted Filesystems:" >> "$REPORT_FILE"

    if command -v mount >/dev/null 2>&1; then

        mount >> "$REPORT_FILE" 2>&1

    else

        echo "ERROR: mount command unavailable." >> "$REPORT_FILE"

    fi

    echo "" >> "$REPORT_FILE"
    echo "Filesystem Collection Completed." >> "$REPORT_FILE"
}


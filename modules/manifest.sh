#!/bin/bash

# Evidence Manifest Module

create_manifest() {

    local EVIDENCE_DIR="$1"
    local MANIFEST_FILE="$EVIDENCE_DIR/manifest.txt"
    local FILE

    echo "====================================" > "$MANIFEST_FILE"
    echo "       EVIDENCE MANIFEST" >> "$MANIFEST_FILE"
    echo "====================================" >> "$MANIFEST_FILE"

    echo "" >> "$MANIFEST_FILE"
    echo "Manifest Creation Time: $(date)" >> "$MANIFEST_FILE"

    echo "" >> "$MANIFEST_FILE"
    echo "SHA-256 File Hashes:" >> "$MANIFEST_FILE"

    for FILE in "$EVIDENCE_DIR"/*.txt
    do
        if [ "$FILE" != "$MANIFEST_FILE" ] && [ -f "$FILE" ]; then

            if command -v shasum >/dev/null 2>&1; then
                shasum -a 256 "$FILE" >> "$MANIFEST_FILE"

            elif command -v sha256sum >/dev/null 2>&1; then
                sha256sum "$FILE" >> "$MANIFEST_FILE"

            else
                echo "ERROR: SHA-256 utility unavailable." >> "$MANIFEST_FILE"
            fi

        fi
    done

    echo "" >> "$MANIFEST_FILE"
    echo "Manifest Creation Completed." >> "$MANIFEST_FILE"

}
#!/bin/bash

# Incident Evidence Collector

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Load command logger first
source "$PROJECT_DIR/modules/command_logger.sh"

# Load collection modules
source "$PROJECT_DIR/modules/system_info.sh"
source "$PROJECT_DIR/modules/process_info.sh"
source "$PROJECT_DIR/modules/network_info.sh"
source "$PROJECT_DIR/modules/filesystem_info.sh"
source "$PROJECT_DIR/modules/manifest.sh"

# Create unique evidence directory
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

EVIDENCE_DIR="$PROJECT_DIR/evidence/collection_$TIMESTAMP"

mkdir -p "$EVIDENCE_DIR"

# Report locations
REPORT_FILE="$EVIDENCE_DIR/system_info.txt"
PROCESS_FILE="$EVIDENCE_DIR/process_info.txt"
NETWORK_FILE="$EVIDENCE_DIR/network_info.txt"
FILESYSTEM_FILE="$EVIDENCE_DIR/filesystem_info.txt"

echo "======================================"
echo "     INCIDENT EVIDENCE COLLECTOR"
echo "======================================"

# Collect system information
collect_system_info "$REPORT_FILE"

# Collect process information
collect_process_info "$PROCESS_FILE"

# Collect network information
collect_network_info "$NETWORK_FILE"

# Collect filesystem information
collect_filesystem_info "$FILESYSTEM_FILE"

# Create evidence manifest
create_manifest "$EVIDENCE_DIR"

echo ""
echo "Evidence collection completed!"
echo ""
echo "Generated reports:"
printf "%s\n" "$REPORT_FILE"
printf "%s\n" "$PROCESS_FILE"
printf "%s\n" "$NETWORK_FILE"
printf "%s\n" "$FILESYSTEM_FILE"
printf "%s\n" "$EVIDENCE_DIR/manifest.txt"


# Incident Evidence Collector

A Bash-based digital forensics utility that collects basic system information and generates timestamped evidence reports with SHA-256 integrity hashes.

## 1. Project Overview

The Incident Evidence Collector is designed as a safe first-response tool for collecting basic system information from a machine.

It collects system details, running processes, network interfaces and mounted filesystems. It records collection timestamps, command outputs and exit statuses, and generates a SHA-256 manifest for evidence integrity verification.

## 2. Project Objectives

- Collect basic system information.
- Record running processes.
- Collect network interface information.
- Record mounted filesystem information.
- Maintain timestamps and command execution logs.
- Generate a SHA-256 evidence manifest.
- Avoid collecting passwords, private keys, browser data or personal documents.

## 3. Technologies Used

- Bash Shell Scripting
- Linux / UNIX command-line utilities
- Standard system commands
- SHA-256 hashing
- macOS-compatible commands for the current development environment

## 4. Project Structure

```text
Incident-Evidence-Collector/
│
├── incident_collector.sh
│
├── modules/
│   ├── command_logger.sh
│   ├── system_info.sh
│   ├── process_info.sh
│   ├── network_info.sh
│   ├── filesystem_info.sh
│   └── manifest.sh
│
├── evidence/
│   └── collection_TIMESTAMP/
│       ├── system_info.txt
│       ├── process_info.txt
│       ├── network_info.txt
│       ├── filesystem_info.txt
│       └── manifest.txt
│
├── logs/
│
└── README.md
```

## 5. Requirements

- Bash shell
- UNIX/Linux or macOS environment
- Standard system utilities:
  - date
  - hostname
  - uptime
  - who
  - whoami
  - ps
  - ifconfig
  - df
  - mount
- SHA-256 utility:
  - `shasum` on macOS
  - `sha256sum` on Linux

## 6. Installation

Clone the repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Enter the project directory:

```bash
cd Incident-Evidence-Collector
```

Check the Bash version:

```bash
bash --version
```

Check the project files:

```bash
ls -R
```

No external packages are required for the current Bash implementation.

## 7. Running the Project

Run the complete evidence collection using one command:

```bash
bash incident_collector.sh
```
# Display all five evidence reports
```bash
LATEST_COLLECTION=$(ls -td evidence/collection_* | head -1); for FILE in system_info.txt process_info.txt network_info.txt filesystem_info.txt manifest.txt; do echo "\n========== $FILE =========="; cat "$LATEST_COLLECTION/$FILE"; done
```

This single command executes all collection modules and generates the five evidence files.

### Expected terminal output

```text
======================================
     INCIDENT EVIDENCE COLLECTOR
======================================

Evidence collection completed!

Generated reports:

.../system_info.txt
.../process_info.txt
.../network_info.txt
.../filesystem_info.txt
.../manifest.txt
```

The collection directory is automatically timestamped to avoid overwriting previous collections.

## 8. Evidence Collection Modules

### A. System Information

File: `system_info.txt`

Collects:

- Hostname
- Current date and time
- Current username
- System uptime
- Logged-in users
- Operating system details
- Kernel information

Commands used include:

```bash
date
hostname
whoami
uptime
who
sw_vers
uname -a
```

Note: `sw_vers` is macOS-specific.

### B. Process Information

File: `process_info.txt`

Collects a summary of running processes, including:

- Process ID (PID)
- Parent Process ID (PPID)
- User
- CPU usage
- Memory usage
- Elapsed execution time
- Command name

Command used:

```bash
ps -A -o pid,ppid,user,%cpu,%mem,etime,comm
```

### C. Network Information

File: `network_info.txt`

Collects available network interface information.

Command used:

```bash
ifconfig -a
```

### D. Filesystem Information

File: `filesystem_info.txt`

Collects mounted filesystem information and disk usage.

Commands used:

```bash
df -h
mount
```

### E. Evidence Manifest

File: `manifest.txt`

Generates SHA-256 hashes for the four collected evidence reports.

Commands used:

```bash
shasum -a 256 filename
```

On Linux, the equivalent command is:

```bash
sha256sum filename
```

The manifest does not include its own hash.

## 9. Viewing the Latest Evidence Collection

Find the latest collection directory:

```bash
LATEST_COLLECTION=$(ls -td evidence/collection_* | head -1)
```

Display its location:

```bash
echo "$LATEST_COLLECTION"
```

List all generated files:

```bash
ls -lh "$LATEST_COLLECTION"
```

View individual reports:

```bash
cat "$LATEST_COLLECTION/system_info.txt"
```

```bash
cat "$LATEST_COLLECTION/process_info.txt"
```

```bash
cat "$LATEST_COLLECTION/network_info.txt"
```

```bash
cat "$LATEST_COLLECTION/filesystem_info.txt"
```

View the manifest:

```bash
cat "$LATEST_COLLECTION/manifest.txt"
```

## 10. SHA-256 Integrity Verification

The SHA-256 manifest can be used to check whether evidence files have changed after collection.

### macOS

```bash
grep -E '^[0-9a-f]{64}  ' "$LATEST_COLLECTION/manifest.txt" | shasum -a 256 -c
```

### Linux

```bash
grep -E '^[0-9a-f]{64}  ' "$LATEST_COLLECTION/manifest.txt" | sha256sum -c
```

Expected result:

```text
filesystem_info.txt: OK
network_info.txt: OK
process_info.txt: OK
system_info.txt: OK
```

An `OK` result means the file matches the hash recorded in the manifest.

## 11. Running Individual Commands

The complete collector is designed to run all modules together.

For individual system checks, the following commands can also be executed directly:

```bash
date
hostname
uptime
who
uname -a
ps -A
ifconfig -a
df -h
mount
```

These commands display their results directly in the terminal and do not generate the complete evidence collection.

## 12. Privacy and Safety

The collector is designed for read-only information gathering.

It does not intentionally collect:

- Passwords
- Private keys
- Browser history or browser data
- Personal documents

Use the collector only on systems you own or have permission to inspect.

Evidence reports may contain usernames, process names, network addresses and other system details. Keep them private and redact sensitive information before sharing publicly.

## 13. Troubleshooting

### Permission denied

Run the script through Bash:

```bash
bash incident_collector.sh
```

### Command not found

Check whether a command is available:

```bash
command -v COMMAND_NAME
```

### Evidence directory not found

Check the evidence directory:

```bash
ls -lh evidence/
```

### View the latest collection

```bash
ls -td evidence/collection_*
```

### Manifest not found

Confirm that the manifest module exists:

```bash
ls -l modules/manifest.sh
```

Then run:

```bash
bash incident_collector.sh
```

## 14. Project Status

Current implementation:

- System information collection
- Process information collection
- Network interface collection
- Mounted filesystem collection
- Command execution logging
- Timestamped evidence directories
- SHA-256 manifest generation



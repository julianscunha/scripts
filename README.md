# Veeam Tape Expired Control

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)](https://microsoft.com/powershell)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Repository](https://img.shields.io/badge/GitHub-Veeam.Tape.Expired.Control-black.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control)
[![Language](https://img.shields.io/badge/Language-PowerShell-blue.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control)
[![Last Updated](https://img.shields.io/badge/Last%20Updated-2026--03--30-orange.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control/commits)

## Overview

Veeam Tape Expired Control is a PowerShell automation script designed to identify and remove expired tape media from Veeam Backup & Replication media pools. It provides an interactive, logged workflow that helps administrators safely unprotect and remove expired, software-protected tapes.

## Key Features

- Automated scanning for expired tapes across all media pools
- Interactive confirmations before any removal
- Detailed logging for auditing and troubleshooting
- Targets only software-protected tapes with expiration date <= current date
- Displays tape details (Name, MediaSet, ExpirationDate) before removal

## Requirements

- Windows Server 2016 or later
- PowerShell 5.1 or newer
- Veeam.Backup.PowerShell (Veeam Backup & Replication PowerShell snap-in)
- Administrative permissions on the Veeam server
- Access to the Veeam Backup & Replication console

## Installation

Clone the repository or download the script:

```powershell
git clone https://github.com/julianscunha/Veeam.Tape.Expired.Control.git
cd Veeam.Tape.Expired.Control
```

Allow script execution if needed:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

Confirm Veeam snap-in is available:

```powershell
Get-PSSnapin -Registered | Where-Object { $_.Name -like "*Veeam*" }
```

## Usage

Run the script with administrator privileges:

```powershell
.\vbr_tape_expired_remove.ps1
```

Workflow summary:
1. Load Veeam PowerShell snap-in and initialize logging
2. Retrieve all media pools
3. Prompt user to select which pools to check
4. Identify expired tapes that are software-protected
5. Show tape details and ask for removal confirmation
6. For confirmed tapes: Disable protection and remove from pool
7. Log all actions and produce a final summary

Interactive prompts (in Portuguese, as in the script):
- "Deseja verificar o pool '[PoolName]'? (S/N)" — answer 'S' to check pool
- "Deseja DESPROTEGER e REMOVER essas fitas...? (S/N)" — answer 'S' to remove

## Configuration

Default log location is defined in the script:

```powershell
$log = "C:\temp\tape_expired_remove.log"
```

Change this path as needed and ensure the directory exists.

## Tape Selection Criteria

The script removes tape media that meet all of the following:
- ProtectedBySoftware -eq $true
- ExpirationDate is not null
- ExpirationDate <= current date

## Output & Logging

Log file (default): C:\temp\tape_expired_remove.log

Logs include:
- Execution timestamp
- Pool verification choices
- Expired tape lists per pool
- Per-tape removal success/errors
- Final summary of removed tapes

Example log snippet:

```
[2026-03-30 10:00:00]
===== INÍCIO DA EXECUÇÃO =====
Pool: WarehousePool | Verificar: S
Fitas expiradas no pool WarehousePool:
SUCESSO: TAPE-001 removida do pool WarehousePool
===== FIM DA EXECUÇÃO =====
```

## Error Handling & Troubleshooting

- If Veeam module fails to load: verify Veeam Backup & Replication is installed and accessible.
- If no pools are found: check tape infrastructure configuration in Veeam.
- If access denied: run PowerShell as Administrator and ensure Veeam console permissions.
- Log file errors: verify the configured log path is writable.

## Limitations

- Script is interactive by design; not safe for unattended execution without modification.
- Only software-protected tapes are targeted.
- Requires Veeam Backup & Replication to be installed and running.
- Physical tapes themselves are not destroyed; the script removes catalog entries.

## Security Considerations

- Run with least privilege necessary.
- Store logs securely; they may contain sensitive infrastructure details.
- Restrict script access to trusted administrators.
- Test in a non-production environment first.

## Backup & Recovery

- If removals are incorrect, restore Veeam tape catalog backups or re-import media as needed.
- Physical tapes remain intact; only catalog entries are changed.

## Contributing

1. Fork the repository
2. Create a branch: git checkout -b feature/your-feature
3. Commit and push
4. Open a pull request

## License

MIT — see the LICENSE file.

## How It Works (diagram)

```mermaid
graph TD;
    A[Start Script] --> B[Load Veeam Module];
    B --> C[Initialize Logging];
    C --> D[Retrieve All Media Pools];
    D --> E{Pools Found?};
    E -->|No| F[Exit Script];
    E -->|Yes| G[Loop Through Each Pool];
    G --> H{Verify Pool?};
    H -->|No| G;
    H -->|Yes| I[Find Expired Tapes];
    I --> J{Expired Tapes Found?};
    J -->|No| G;
    J -->|Yes| K[Display Tape Details];
    K --> L{Confirm Removal?};
    L -->|No| G;
    L -->|Yes| M[Disable Tape Protection];
    M --> N[Remove Tape Medium];
    N --> O[Log Success/Error];
    O --> G;
    G --> P[Display Removal Summary];
    P --> Q[End Script];
```

---

**Last Updated:** 2026-03-30

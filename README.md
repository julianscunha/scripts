# Veeam Tape Expired Control

![PowerShell](https://img.shields.io/badge/PowerShell-7+-blue.svg)
![Veeam](https://img.shields.io/badge/Veeam-VBR%20v13-green.svg)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)

---

## Overview

This script automates the identification and removal of expired tape media in Veeam Backup & Replication.

It is designed for administrators who need a controlled and interactive workflow to review expired software-protected tapes, confirm the action, remove write protection, and remove the media from the selected media pool.

---

## How It Works

1. Loads the Veeam PowerShell module  
2. Retrieves all available tape media pools  
3. Prompts the operator to choose which pools should be checked  
4. Filters tapes where:
   - `ProtectedBySoftware = $true`
   - `ExpirationDate` is defined
   - `ExpirationDate <= current date`
5. Displays matching tapes before confirmation  
6. Removes software protection and removes the tape from the pool  
7. Writes all actions to a log file  

---

## Requirements

- Veeam Backup & Replication v13 recommended
- PowerShell 7 recommended
- Windows Server
- Veeam Backup Console / PowerShell module available
- Administrative rights on the Veeam server

---

## Installation

```bash
git clone https://github.com/julianscunha/Veeam.Tape.Expired.Control.git
cd Veeam.Tape.Expired.Control
```

---

## Usage

```powershell
pwsh.exe -File .\vbr_tape_expired_remove.ps1
```

---

## With parameters

```powershell
pwsh.exe -File .\vbr_tape_expired_remove.ps1 `
    -LogPath "C:\Temp\tape_expired_remove.log"
```

---

## Accept TLS Certificate (for remote execution)

This script currently runs locally against the Veeam PowerShell session and does not expose a remote TLS switch by default.

If you decide to add remote connectivity later, the recommended pattern is:

```powershell
Connect-VBRServer -Server "veeam01.domain.local" -ForceAcceptTlsCertificate
```

---

## Parameters

| Parameter | Description | Default |
|----------|------------|--------|
| LogPath | Log file location | `C:\Temp\tape_expired_remove.log` |

---

## Log Output Example

```text
2026-03-30 22:01:10 [INFO] ===== START =====
2026-03-30 22:01:11 [INFO] Pool: DailyPool | Check: Y
2026-03-30 22:01:12 [INFO] Expired tapes found: 3
2026-03-30 22:01:20 [SUCCESS] Tape TAPE-001 removed from pool DailyPool
2026-03-30 22:01:21 [SUCCESS] Tape TAPE-002 removed from pool DailyPool
2026-03-30 22:01:30 [INFO] ===== END =====
```

---

## Important Notes

- The workflow is interactive by design  
- The script only targets tapes that are already expired  
- The current repository version was originally written without a formal PowerShell help header and without `#requires`, so standardizing the script is recommended  
- For VBR v13 environments, using PowerShell 7 and explicit module/session validation is the safer approach  

---

## Recommended Use Case

- Tape rotation environments
- Manual review of expired media
- Air-gapped backup operations
- Administrative cleanup of expired software-protected tapes

---

## Scheduling Example (Windows Task Scheduler)

Because this script is interactive, scheduled execution is not the best default use case.

If adapted to run non-interactively, the task pattern would be:

Program:
```text
pwsh.exe
```

Arguments:
```text
-File "C:\Scripts\vbr_tape_expired_remove.ps1"
```

Options:
- Run whether user is logged on or not
- Run with highest privileges

---

## Future Improvements

- Add formal parameters for server, pool filter, and log path
- Add `#requires -Version 7.0`
- Add structured logging function
- Add optional silent mode for automation
- Add optional CSV / HTML reporting
- Add remote Veeam server connection support

---

## License

MIT License

---

## References

https://helpcenter.veeam.com/docs/vbr/powershell/  
https://helpcenter.veeam.com/docs/vbr/userguide/tape_backup.html  
https://helpcenter.veeam.com/docs/vbr/powershell/remove-vbrtapemedium.html  
https://helpcenter.veeam.com/docs/vbr/powershell/disable-vbrtapeprotection.html  

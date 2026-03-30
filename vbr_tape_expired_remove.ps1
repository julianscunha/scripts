#requires -Version 7.0
<#
.SYNOPSIS
    Identifies expired software-protected tapes and removes them from selected
    Veeam tape media pools.

.DESCRIPTION
    This script reviews all tape media pools available in Veeam Backup &
    Replication, prompts the operator to choose which pools to check, identifies
    expired tapes, displays the matching media, and removes software protection
    before removing the tape from the pool.

.PARAMETER LogPath
    Path to the execution log file.

.EXAMPLE
    pwsh.exe -File .\vbr_tape_expired_remove.ps1

.EXAMPLE
    pwsh.exe -File .\vbr_tape_expired_remove.ps1 -LogPath "C:\Temp\vbr_tape_expired_remove.log"

.NOTES
    Version      : 2.0.0
    Requirements : PowerShell 7+, Veeam Backup & Replication v13 recommended
#>

[CmdletBinding()]
param(
    [string]$LogPath = "C:\Temp\vbr_tape_expired_remove.log"
)

$ErrorActionPreference = "Stop"

function Initialize-Log {
    $folder = Split-Path -Path $LogPath -Parent
    if ($folder -and -not (Test-Path $folder)) {
        New-Item -Path $folder -ItemType Directory -Force | Out-Null
    }

    if (Test-Path $LogPath) {
        Remove-Item -Path $LogPath -Force
    }

    New-Item -Path $LogPath -ItemType File -Force | Out-Null
}

function Write-Log {
    param(
        [Parameter(Mandatory)]
        [string]$Message,

        [ValidateSet("INFO","SUCCESS","WARNING","ERROR")]
        [string]$Level = "INFO"
    )

    $line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Write-Host $line
    Add-Content -Path $LogPath -Value $line
}

try {
    Initialize-Log
    Write-Log "===== START ====="

    Import-Module Veeam.Backup.PowerShell -ErrorAction Stop
    Write-Log "Veeam.Backup.PowerShell module loaded." "SUCCESS"

    $now = Get-Date
    $removedTapes = @()
    $pools = Get-VBRTapeMediaPool

    if (-not $pools) {
        Write-Log "No tape media pools were found." "WARNING"
        exit 0
    }

    foreach ($pool in $pools) {
        Write-Host ""
        $answer = Read-Host "Do you want to check the pool '$($pool.Name)'? (Y/N)"
        Write-Log "Pool: $($pool.Name) | Check: $answer"

        if ($answer -notmatch "^[Yy]$") {
            continue
        }

        $expiredTapes = Get-VBRTapeMedium -MediaPool $pool | Where-Object {
            $_.ProtectedBySoftware -eq $true -and
            $_.ExpirationDate -ne $null -and
            $_.ExpirationDate -le $now
        }

        if (-not $expiredTapes) {
            Write-Log "No expired tapes were found in pool '$($pool.Name)'."
            continue
        }

        Write-Host ""
        Write-Host "Expired tapes found in pool '$($pool.Name)':"
        Write-Host ""
        $expiredTapes |
            Select-Object Name, MediaSet, ExpirationDate |
            Sort-Object ExpirationDate |
            Format-Table -AutoSize

        Write-Log "Expired tapes found in pool '$($pool.Name)':"
        ($expiredTapes |
            Select-Object Name, MediaSet, ExpirationDate |
            Sort-Object ExpirationDate |
            Format-Table -AutoSize |
            Out-String).TrimEnd() | Add-Content -Path $LogPath

        Write-Host ""
        $confirm = Read-Host "Do you want to UNPROTECT and REMOVE these tapes from pool '$($pool.Name)'? (Y/N)"
        Write-Log "Removal confirmation for pool '$($pool.Name)': $confirm"

        if ($confirm -notmatch "^[Yy]$") {
            Write-Log "Removal cancelled for pool '$($pool.Name)'."
            continue
        }

        foreach ($tape in $expiredTapes) {
            try {
                Disable-VBRTapeProtection -Medium $tape
                Remove-VBRTapeMedium -Medium $tape -Confirm:$false
                $removedTapes += $tape.Name
                Write-Log "Tape '$($tape.Name)' removed from pool '$($pool.Name)'." "SUCCESS"
            }
            catch {
                Write-Log "Failed to remove tape '$($tape.Name)': $($_.Exception.Message)" "ERROR"
            }
        }
    }

    Write-Host ""
    Write-Host "===== REMOVED TAPES ====="

    if ($removedTapes.Count -eq 0) {
        Write-Log "No tapes were removed."
    }
    else {
        $removedTapes | Sort-Object | ForEach-Object {
            Write-Host $_
            Write-Log "Removed tape: $_"
        }
    }

    Write-Log "===== END ====="
    exit 0
}
catch {
    Write-Log $_.Exception.Message "ERROR"
    exit 1
}


# Veeam Tape Expired Control

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)](https://microsoft.com/powershell)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Repository](https://img.shields.io/badge/GitHub-Veeam.Tape.Expired.Control-black.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control)
[![Language](https://img.shields.io/badge/Language-PowerShell-blue.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control)
[![Last Updated](https://img.shields.io/badge/Last%20Updated-2026-orange.svg)](https://github.com/julianscunha/Veeam.Tape.Expired.Control/commits)

## Overview

**Veeam Tape Expired Control** is a PowerShell automation solution designed to efficiently manage expired tapes in Veeam Backup & Replication environments. This script provides a robust, interactive approach to identifying, validating, and removing expired tape media from your backup infrastructure.

## Key Features

- 🎯 **Automated Tape Monitoring** - Identifies expired tapes across multiple media pools
- 🛡️ **Safety Confirmations** - Interactive prompts for pool verification and removal confirmation
- 📊 **Comprehensive Logging** - Detailed logs for audit and compliance tracking
- 🔐 **Software-Protected Tapes** - Targets only software-protected tape media for removal
- 📋 **Detailed Reporting** - Displays tape details before removal (Name, MediaSet, ExpirationDate)
- ⚙️ **Pool-Based Management** - Process tapes individually by media pool

## Use Cases

- **Tape Inventory Management** - Regularly audit and clean up expired tape inventory
- **Compliance & Auditing** - Generate detailed logs for regulatory compliance requirements
- **Storage Optimization** - Free up tape storage by removing expired media
- **Backup Infrastructure Maintenance** - Automate routine tape lifecycle management

## Requirements

### Operating System
- Windows Server 2016 or later

### PowerShell Environment
- PowerShell 5.1 or higher

### Required Modules
- **Veeam.Backup.PowerShell** - Veeam Backup & Replication PowerShell snap-in

### Permissions
- Administrator privileges on the Veeam Backup & Replication server
- Access to Veeam Backup & Replication console with appropriate permissions
- Read/Write access to tape management objects

### Optional
- Veeam Backup & Replication 12.x or higher (recommended)
- Internet access for documentation and updates

## Installation

1. **Clone the repository** or download the script:
   ```powershell
   git clone https://github.com/julianscunha/Veeam.Tape.Expired.Control.git
   cd Veeam.Tape.Expired.Control

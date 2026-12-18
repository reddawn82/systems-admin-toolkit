# Workstation administration

| Utility | Usage guide |
| --- | --- |
| [`Test-CertPadding.ps1`](Test-CertPadding.ps1); [`Enable-CertPadding.ps1`](Enable-CertPadding.ps1) | [Certificate padding: check and separate remediation](../docs/certificate-padding.md) |
| [`Get-RemoteLoggedOnUser.ps1`](Get-RemoteLoggedOnUser.ps1) | [Read-only session report](../docs/network-session-utilities.md#get-remoteloggedonuserps1) |
| [`Export-DeviceUserSessions.ps1`](Export-DeviceUserSessions.ps1) | [Device list to timestamped CSV](#device-session-reports) |
| [`Set-RemoteServiceState.ps1`](Set-RemoteServiceState.ps1) | [Remote service state](../docs/workstation-administration.md#set-remoteservicestateps1) |
| [`Uninstall-Application.ps1`](Uninstall-Application.ps1) | [Application discovery and uninstall](../docs/workstation-administration.md#uninstall-applicationps1) |
| [`Reset-WindowsUpdateComponents.ps1`](Reset-WindowsUpdateComponents.ps1) | [Windows Update reset](../docs/windows-update-reset.md) |

## Device session reports

Use `Get-RemoteLoggedOnUser.ps1` for a quick lookup or when another PowerShell command needs the session objects. It also accepts a computer list and can export a CSV. Use `Export-DeviceUserSessions.ps1` for a maintenance window when you want progress, a timestamped CSV and a count of distinct devices by outcome.

From the repository root on Windows, use an authorized account with remote QUser access. Put one computer name per line in `C:\Scripts\Devices.txt`. Blank lines, duplicates and lines starting with # are ignored.

```powershell
.\Workstation\Get-RemoteLoggedOnUser.ps1 -ComputerName PC001
.\Workstation\Export-DeviceUserSessions.ps1 -DeviceList C:\Scripts\Devices.txt
```

The exporter queries sequentially. It writes one row per session or a status row for a device with no sessions or a failed query. The default report is `C:\Scripts\UserSessions_yyyyMMdd_HHmmss.csv`. Use `-OutputFile` to choose a new file in an existing folder. Keep lists and reports private.

Disconnected sessions count as signed in. A malformed row puts that device in the parsing failure total even if another row parsed successfully. Review failures before maintenance. Only the English QUser message `No User exists for *` produces an empty-session result. Usernames containing spaces are unsupported.

The exporter was checked with a simulated QUser command on Linux under PowerShell 7.4.19. Checks covered active and disconnected sessions, empty sessions, access denial, malformed output, duplicate devices and CSV overwrite protection. Live Windows queries and Windows PowerShell 5.1 remain untested for this script.

## Existing section links

### Certificate-padding checks

Continue to the [usage guide](../docs/workstation-administration.md#certificate-padding-checks).

### Set-RemoteServiceState.ps1

Continue to the [usage guide](../docs/workstation-administration.md#set-remoteservicestateps1).

### Uninstall-Application.ps1

Continue to the [usage guide](../docs/workstation-administration.md#uninstall-applicationps1).

### Windows Update cache reset

Continue to the [usage guide](../docs/workstation-administration.md#windows-update-cache-reset).

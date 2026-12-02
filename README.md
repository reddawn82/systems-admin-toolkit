# Systems administration toolkit

Practical Windows administration scripts with usage notes and reproducible checks. These utilities grew out of scripts I have used throughout my systems administration career. Test coverage below applies to the versions in this repository.

## Start here

Clone or download this repository, then open PowerShell in the repository root on Windows.

For a quick first run, check whether your own computer responds to a ping. This test only checks localhost and doesn’t change system settings.

```powershell
.\Network\Test-ComputerAvailability.ps1 -ComputerName 127.0.0.1 -Count 2
```

A successful run should show `127.0.0.1` as `Online`, with two successful replies out of two attempts. This is an ICMP check, not a service-health check. The [computer availability guide](docs/computer-availability.md) explains the output. For a second read-only example, see the [folder-size report](docs/folder-size-report.md).

## Utilities

Browse the [usage guides](docs/README.md) for prerequisites, safe previews, and script-specific limits. Start with reporting; use admin or destructive tools only after reviewing their warnings and testing on disposable data.

| Area | Scripts | Notes |
| --- | --- | --- |
| [Active Directory](AD/README.md) | User export/import, password updates, inactive-computer report | AD commands tested with mocks; no live domain validation |
| [Data management](DataManagement/README.md) | Folder-size report, directory-contents purge | Folder report: synthetic/junction fixtures. Purge: list-only preview, no live deletion; [warnings](docs/directory-purge.md) |
| [Network](Network/README.md) | ICMP availability | Real loopback and file/CSV tests |
| [Network and sessions](docs/network-session-utilities.md) | iPerf3 launcher, remote logged-on sessions | Harmless native stub and command mocks |
| [Registry](Registry/README.md) | Remote registry key/value report | Remoting and registry-query mocks |
| [Workstation](Workstation/README.md) | Certificate-padding check/remediation, service state, application uninstall, Windows Update cache reset | Registry, WMI, process-launch and reset-recovery mocks |

## Use and verification

Tests passed on Windows PowerShell 5.1.26100.9818 and PowerShell 7.6.9. This does not mean every script supports both runtimes: the remote-service utility needs Windows PowerShell 5.1 for real WMI operations. See each area's documentation for dependencies, examples, tested cases, and gaps.

No real AD accounts, remote services, registry settings, installed applications, or Windows Update state were changed during validation. Mock tests establish local logic, not production compatibility. Test in your own lab before operational use, especially for account changes, remediation, service changes, and uninstall operations. Use `-WhatIf` where supported.

Keep credentials, target lists, and generated reports private. Only operate on systems you are authorized to administer. Mutation operations are not transactional and may partially succeed before an error.

See [tests](tests/README.md) for reproduction steps. No production-readiness or comprehensive security certification is implied.

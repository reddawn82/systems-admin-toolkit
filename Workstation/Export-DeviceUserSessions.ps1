<#
.SYNOPSIS
Queries Windows devices sequentially and saves a timestamped user session report.
.EXAMPLE
.\Export-DeviceUserSessions.ps1 -DeviceList C:\Scripts\Devices.txt
.NOTES
Use one authorized host per line. Blank lines and # comments are ignored.
Requires Windows, quser.exe, remote query rights and network access.
Designed for English QUser output and usernames without whitespace.
Disconnected users count as signed in. Unknown results require review.
Keep device lists and exported reports outside source control.
#>
[CmdletBinding()]
param(
    [string]$DeviceList = 'C:\Scripts\Devices.txt',
    [string]$OutputFile = "C:\Scripts\UserSessions_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
)

$Devices = @(Get-Content -LiteralPath $DeviceList -ErrorAction Stop |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and $_ -notmatch '^#' } |
    Sort-Object -Unique)

if (!$Devices.Count) { throw 'No devices supplied.' }

$Quser = "$env:SystemRoot\System32\quser.exe"
if (Test-Path -LiteralPath "$env:SystemRoot\Sysnative\quser.exe") {
    $Quser = "$env:SystemRoot\Sysnative\quser.exe"
}
if (!(Test-Path -LiteralPath $Quser -PathType Leaf)) { throw 'quser.exe not found.' }

function Invoke-DeviceQuery {
    param([string]$Computer)
    # Capture native stderr even when the caller uses Stop in Windows PowerShell.
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    $Lines = @(& $Quser "/server:$Computer" 2>&1)
    [pscustomobject]@{ Lines = $Lines; Code = $LASTEXITCODE }
}

$Pattern = '^(?<User>\S+)\s+(?:(?<Session>\S+)\s+)?(?<ID>\d+)\s+(?<State>\S+)\s+(?<Idle>\S+)\s+(?<Logon>.+)$'
$Counter = 0
$Summary = @{}

$Results = foreach ($Device in $Devices) {
    $Counter++
    Write-Progress -Activity 'Querying user sessions' -Status "$Device ($Counter of $($Devices.Count))" -PercentComplete (100 * $Counter / $Devices.Count)
    Write-Host "Querying $Device..." -ForegroundColor Cyan

    $Record = [ordered]@{
        ComputerName = $Device
        Username     = $null
        SessionName  = $null
        SessionID    = $null
        State        = $null
        IdleTime     = $null
        LogonTime    = $null
        Status       = 'Query Failed'
        Error        = $null
        QueryTime    = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    }

    try {
        $Query = Invoke-DeviceQuery -Computer $Device
        $OutputText = ($Query.Lines -join ' ').Trim()
        $Rows = @($Query.Lines | Select-Object -Skip 1 | Where-Object { "$_".Trim() })

        if ($Query.Code -eq 0 -and $Rows.Count -gt 0) {
            $Summary[$Device] = 'User Logged In'
            foreach ($Line in $Rows) {
                $Row = [pscustomobject]$Record
                $Text = ("$Line" -replace '^\s*>?\s*', '').Trim()
                if ($Text -match $Pattern) {
                    $Row.Username = $Matches.User
                    $Row.SessionName = $Matches.Session
                    $Row.SessionID = $Matches.ID
                    $Row.State = $Matches.State
                    $Row.IdleTime = $Matches.Idle
                    $Row.LogonTime = $Matches.Logon
                    $Row.Status = 'User Logged In'
                    Write-Host "  $($Row.Username) - $($Row.State)" -ForegroundColor Green
                }
                else {
                    $Row.Status = 'Parsing Failed'
                    $Row.Error = $Text
                    # Count mixed results once under the status that needs review.
                    $Summary[$Device] = $Row.Status
                    Write-Host '  Parsing Failed' -ForegroundColor Red
                }
                $Row
            }
            continue
        }
        elseif ($OutputText -match '^No User exists for \*$') {
            $Record.Status = 'No User Logged In'
        }
        else {
            $Record.Error = "Exit $($Query.Code) - $OutputText"
        }
    }
    catch {
        $Record.Error = $_.Exception.Message
    }

    $Summary[$Device] = $Record.Status
    $Color = if ($Record.Error) { 'Red' } else { 'Yellow' }
    Write-Host "  $($Record.Status)" -ForegroundColor $Color
    [pscustomobject]$Record
}

Write-Progress -Activity 'Querying user sessions' -Completed
$Results | Export-Csv -LiteralPath $OutputFile -NoTypeInformation -Encoding UTF8 -NoClobber -ErrorAction Stop
$Results | Format-Table ComputerName, Username, State, IdleTime, Status -AutoSize

Write-Host "Total devices: $($Devices.Count)" -ForegroundColor Cyan
$Summary.Values | Group-Object | Sort-Object Name | ForEach-Object {
    Write-Host "$($_.Name): $($_.Count)"
}
Write-Host "Report saved to $OutputFile" -ForegroundColor Green

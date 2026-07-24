$isAdmin = [System.Security.Principal.WindowsPrincipal]::new([System.Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "`n╔══════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║           ADMINISTRATOR PRIVILEGES REQUIRED       ║" -ForegroundColor Red
    Write-Host "║     Please run this script as Administrator!      ║" -ForegroundColor Red
    Write-Host "╚══════════════════════════════════════════════════╝" -ForegroundColor Red
    exit
}

Write-Host "made with love by lily<3 & extra detections by drvalor" -ForegroundColor Cyan
Write-Host ""

try {
    $bootTime = (Get-CimInstance -ClassName Win32_OperatingSystem).LastBootUpTime
    $uptime = (Get-Date) - $bootTime
    Write-Host "SYSTEM BOOT TIME" -ForegroundColor Cyan
    Write-Host ("  Last Boot: {0}" -f $bootTime.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor White
    Write-Host ("  Uptime: {0} days, {1:D2}:{2:D2}:{3:D2}" -f $uptime.Days, $uptime.Hours, $uptime.Minutes, $uptime.Seconds) -ForegroundColor White
} catch {
    Write-Host "Unable to retrieve boot time information" -ForegroundColor Red
}

$drives = Get-CimInstance -ClassName Win32_LogicalDisk | Where-Object { $_.DriveType -ne 5 }
if ($drives) {
    Write-Host "`nCONNECTED DRIVES" -ForegroundColor Cyan
    foreach ($drive in $drives) {
        Write-Host ("  {0}: {1}" -f $drive.DeviceID, $drive.FileSystem) -ForegroundColor Green
    }
}

Write-Host "`nSERVICE STATUS" -ForegroundColor Cyan

$services = @(
    @{Name = "SysMain"; DisplayName = "SysMain"},
    @{Name = "PcaSvc"; DisplayName = "Program Compatibility Assistant Service"},
    @{Name = "DPS"; DisplayName = "Diagnostic Policy Service"},
    @{Name = "EventLog"; DisplayName = "Windows Event Log"},
    @{Name = "Schedule"; DisplayName = "Task Scheduler"},
    @{Name = "Bam"; DisplayName = "Background Activity Moderator"},
    @{Name = "Dusmsvc"; DisplayName = "Data Usage"},
    @{Name = "Appinfo"; DisplayName = "Application Information"},
    @{Name = "CDPSvc"; DisplayName = "Connected Devices Platform Service"},
    @{Name = "DcomLaunch"; DisplayName = "DCOM Server Process Launcher"},
    @{Name = "PlugPlay"; DisplayName = "Plug and Play"},
    @{Name = "wsearch"; DisplayName = "Windows Search"},
    @{Name = "DiagTrack"; DisplayName = "Connected User Experiences and Telemetry"},
    @{Name = "Power"; DisplayName = "Power"}
)

foreach ($svc in $services) {
    $service = Get-Service -Name $svc.Name -ErrorAction SilentlyContinue
    if ($service) {
        if ($service.Status -eq "Running") {
            $displayName = $service.DisplayName
            if ($displayName.Length -gt 40) {
                $displayName = $displayName.Substring(0, 37) + "..."
            }
            Write-Host ("  {0,-12} {1,-40}" -f $svc.Name, $displayName) -ForegroundColor Green -NoNewline
            
            if ($svc.Name -eq "Bam") {
                Write-Host " | Enabled" -ForegroundColor Yellow
            } else {
                try {
                    $process = Get-CimInstance Win32_Service -Filter "Name='$($svc.Name)'" | Select-Object ProcessId
                    if ($process.ProcessId -gt 0) {
                        $proc = Get-Process -Id $process.ProcessId -ErrorAction SilentlyContinue
                        if ($proc) {
                            Write-Host (" | {0}" -f $proc.StartTime.ToString("HH:mm:ss")) -ForegroundColor Yellow
                        } else {
                            Write-Host " | N/A" -ForegroundColor Yellow
                        }
                    } else {
                        Write-Host " | N/A" -ForegroundColor Yellow
                    }
                } catch {
                    Write-Host " | N/A" -ForegroundColor Yellow
                }
            }
        } else {
            $displayName = $service.DisplayName
            if ($displayName.Length -gt 40) {
                $displayName = $displayName.Substring(0, 37) + "..."
            }
            Write-Host ("  {0,-12} {1,-40} {2}" -f $svc.Name, $displayName, $service.Status) -ForegroundColor Red
        }
    } else {
        Write-Host ("  {0,-12} {1,-40} {2}" -f $svc.Name, "Not Found", "Stopped") -ForegroundColor Yellow
    }
}

Write-Host "`nPOWERSHELL LOGGING STATUS" -ForegroundColor Cyan

# Check Script Block Logging
$sbPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging"
if (Test-Path $sbPath) {
    $sbProps = Get-ItemProperty -Path $sbPath
    
    Write-Host "  Script Block Logging: " -NoNewline -ForegroundColor White
    if ($sbProps.EnableScriptBlockLogging -eq 1) {
        Write-Host "Enabled" -ForegroundColor Green
    } else {
        Write-Host "Disabled" -ForegroundColor Red
    }
    
    Write-Host "  Script Block Invocation Logging: " -NoNewline -ForegroundColor White
    if ($sbProps.EnableScriptBlockInvocationLogging -eq 1) {
        Write-Host "Enabled" -ForegroundColor Green
    } else {
        Write-Host "Disabled" -ForegroundColor Red
    }
} else {
    Write-Host "  Script Block Logging: " -NoNewline -ForegroundColor White
    Write-Host "Not Configured" -ForegroundColor Yellow
    
    Write-Host "  Script Block Invocation Logging: " -NoNewline -ForegroundColor White
    Write-Host "Not Configured" -ForegroundColor Yellow
}

# Check Module Logging
$mlPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging"
if (Test-Path $mlPath) {
    $mlProps = Get-ItemProperty -Path $mlPath
    Write-Host "  Module Logging: " -NoNewline -ForegroundColor White
    if ($mlProps.EnableModuleLogging -eq 1) {
        Write-Host "Enabled" -ForegroundColor Green
    } else {
        Write-Host "Disabled" -ForegroundColor Red
    }
} else {
    Write-Host "  Module Logging: " -NoNewline -ForegroundColor White
    Write-Host "Not Configured" -ForegroundColor Yellow
}

# Check Transcription
$transPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\Transcription"
if (Test-Path $transPath) {
    $transProps = Get-ItemProperty -Path $transPath
    Write-Host "  PowerShell Transcription: " -NoNewline -ForegroundColor White
    if ($transProps.EnableTranscripting -eq 1) {
        Write-Host "Enabled" -ForegroundColor Green
        if ($transProps.OutputDirectory) {
            Write-Host "    Output Directory: $($transProps.OutputDirectory)" -ForegroundColor White
        }
    } else {
        Write-Host "Disabled" -ForegroundColor Red
    }
} else {
    Write-Host "  PowerShell Transcription: " -NoNewline -ForegroundColor White
    Write-Host "Not Configured" -ForegroundColor Yellow
}

Write-Host "`nREGISTRY" -ForegroundColor Cyan

$settings = @(
    @{ Name = "CMD"; Path = "HKCU:\Software\Policies\Microsoft\Windows\System"; Key = "DisableCMD"; Warning = "Disabled"; Safe = "Available" },
    @{ Name = "Activities Cache"; Path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"; Key = "EnableActivityFeed"; Warning = "Disabled"; Safe = "Enabled" },
    @{ Name = "Prefetch Enabled"; Path = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters"; Key = "EnablePrefetcher"; Warning = "Disabled"; Safe = "Enabled" }
)

foreach ($s in $settings) {
    $status = Get-ItemProperty -Path $s.Path -Name $s.Key -ErrorAction SilentlyContinue
    Write-Host "  " -NoNewline
    if ($status -and $status.$($s.Key) -eq 0) {
        Write-Host "$($s.Name): " -NoNewline -ForegroundColor White
        Write-Host "$($s.Warning)" -ForegroundColor Red
    } else {
        Write-Host "$($s.Name): " -NoNewline -ForegroundColor White
        Write-Host "$($s.Safe)" -ForegroundColor Green
    }
}

Write-Host "  " -NoNewline
$tmPol = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System" -Name DisableTaskMgr -ErrorAction SilentlyContinue
if ($tmPol -and $tmPol.DisableTaskMgr -eq 1) {
    Write-Host "Task Manager: " -NoNewline -ForegroundColor White
    Write-Host "Blocked" -ForegroundColor Red
} else {
    Write-Host "Task Manager: " -NoNewline -ForegroundColor White
    Write-Host "Available" -ForegroundColor Green
}

Write-Host "  " -NoNewline
$regPol = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System" -Name DisableRegistryTools -ErrorAction SilentlyContinue
if ($regPol -and $regPol.DisableRegistryTools -eq 1) {
    Write-Host "Registry Editor: " -NoNewline -ForegroundColor White
    Write-Host "Blocked" -ForegroundColor Red
} else {
    Write-Host "Registry Editor: " -NoNewline -ForegroundColor White
    Write-Host "Available" -ForegroundColor Green
}

Write-Host "  " -NoNewline
$sf = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" -Name EnableSuperfetch -ErrorAction SilentlyContinue
if ($sf -and $sf.EnableSuperfetch -eq 0) {
    Write-Host "EnableSuperfetch: " -NoNewline -ForegroundColor White
    Write-Host "Disabled" -ForegroundColor Red
} else {
    Write-Host "EnableSuperfetch: " -NoNewline -ForegroundColor White
    if ($sf) { Write-Host "Enabled" -ForegroundColor Green } else { Write-Host "Default" -ForegroundColor Green }
}

Write-Host "  " -NoNewline
if (Test-Path "$env:SystemRoot\System32\gpedit.msc") {
    Write-Host "Group Policy Editor: " -NoNewline -ForegroundColor White
    Write-Host "Present" -ForegroundColor Green
} else {
    Write-Host "Group Policy Editor: " -NoNewline -ForegroundColor White
    Write-Host "Not found (e.g. Windows Home)" -ForegroundColor Yellow
}

function Check-EventLog {
    param ($logName, $eventID, $message)
    $event = Get-WinEvent -LogName $logName -FilterXPath "*[System[EventID=$eventID]]" -MaxEvents 1 -ErrorAction SilentlyContinue
    if ($event) {
        Write-Host "  $message at: " -NoNewline -ForegroundColor White
        Write-Host $event.TimeCreated.ToString("MM/dd HH:mm") -ForegroundColor Yellow
    } else {
        Write-Host "  $message - No records found" -ForegroundColor Green
    }
}

function Check-RecentEventLog {
    param ($logName, $eventIDs, $message)
    $event = Get-WinEvent -LogName $logName -FilterXPath "*[System[EventID=$($eventIDs -join ' or EventID=')]]" -MaxEvents 1 -ErrorAction SilentlyContinue
    if ($event) {
        Write-Host "  $message (ID: $($event.Id)) at: " -NoNewline -ForegroundColor White
        Write-Host $event.TimeCreated.ToString("MM/dd HH:mm") -ForegroundColor Yellow
    } else {
        Write-Host "  $message - No records found" -ForegroundColor Green
    }
}

function Check-DeviceDeleted {
    try {
        $event = Get-WinEvent -LogName "Microsoft-Windows-Kernel-PnP/Configuration" -FilterXPath "*[System[EventID=400]]" -MaxEvents 1 -ErrorAction SilentlyContinue
        if ($event) {
            Write-Host "  Device configuration changed at: " -NoNewline -ForegroundColor White
            Write-Host $event.TimeCreated.ToString("MM/dd HH:mm") -ForegroundColor Yellow
            return
        }
    } catch {}

    try {
        $event = Get-WinEvent -FilterHashtable @{LogName="System"; ID=225} -MaxEvents 1 -ErrorAction SilentlyContinue
        if ($event) {
            Write-Host "  Device removed at: " -NoNewline -ForegroundColor White
            Write-Host $event.TimeCreated.ToString("MM/dd HH:mm") -ForegroundColor Yellow
            return
        }
    } catch {}

    try {
        $events = Get-WinEvent -LogName "System" | Where-Object {$_.Id -eq 225 -or $_.Id -eq 400} | Sort-Object TimeCreated -Descending | Select-Object -First 1
        if ($events) {
            Write-Host "  Last device change at: " -NoNewline -ForegroundColor White
            Write-Host $events.TimeCreated.ToString("MM/dd HH:mm") -ForegroundColor Yellow
            return
        }
    } catch {}

    Write-Host "  Device changes - No records found" -ForegroundColor Green
}

Write-Host "`nEVENT LOGS" -ForegroundColor Cyan

Check-EventLog "Application" 3079 "USN Journal cleared"
Check-RecentEventLog "System" @(104, 1102) "Event Logs cleared"
Check-EventLog "Security" 1102 "Security log cleared (1102)"
Check-EventLog "Security" 104 "Audit / log cleared (104)"
Check-EventLog "System" 1074 "Last PC Shutdown"
Check-EventLog "Security" 4616 "System time changed"
Check-EventLog "System" 6005 "Event Log Service started"
Check-DeviceDeleted


$prefetchPath = "$env:SystemRoot\Prefetch"
if (Test-Path $prefetchPath) {
    Write-Host "`nPREFETCH INTEGRITY" -ForegroundColor Cyan
    
    $files = Get-ChildItem -Path $prefetchPath -Filter *.pf -Force -ErrorAction SilentlyContinue
    if (-not $files) {
        Write-Host "  No prefetch found?? Check the folder please" -ForegroundColor Yellow
    } else {
        $hashTable = @{}
        $suspiciousFiles = @{}
        $totalFiles = $files.Count

        Write-Host ("  Total .pf files: {0}" -f $totalFiles) -ForegroundColor White
        if ($totalFiles -lt 30) {
            Write-Host "  Very low .pf count (possible cleanup)" -ForegroundColor Yellow
        } elseif ($totalFiles -lt 100) {
            Write-Host "  Low .pf count (possible cleanup)" -ForegroundColor Yellow
        }

        $pfKeywords = @("FSUTIL", "WEVTUTIL", "REG", "CLEANER", "CCLEANER", "PRIVACY", "DISKCLEAN", "WIPER", "CMD", "POWERSHELL", "CODE", "PYTHON", "VSCODE")
        $keywordHits = @()
        foreach ($pf in $files) {
            $up = $pf.Name.ToUpperInvariant()
            foreach ($kw in $pfKeywords) {
                if ($up.Contains($kw)) {
                    $keywordHits += $pf
                    break
                }
            }
        }
        if ($keywordHits.Count -gt 0) {
            Write-Host "  Prefetch name pattern matches (cleaning / tools):" -ForegroundColor Yellow
            foreach ($h in $keywordHits | Select-Object -First 25) {
                Write-Host ("    {0}" -f $h.Name) -ForegroundColor White
            }
        } else {
            Write-Host "  Cleaning-tool name patterns in .pf: None obvious" -ForegroundColor Green
        }

        $pfTimes = $files | ForEach-Object { $_.LastWriteTime }
        $minT = ($pfTimes | Measure-Object -Minimum).Minimum
        $maxT = ($pfTimes | Measure-Object -Maximum).Maximum
        if ($minT -and $maxT) {
            Write-Host ("  Oldest .pf: {0}" -f $minT.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor White
            Write-Host ("  Newest .pf: {0}" -f $maxT.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor White
            if (($maxT - $minT).TotalDays -lt 2) {
                Write-Host "  Narrow prefetch time range (< 2 days)" -ForegroundColor Yellow
            }
        }

        $hiddenFiles = @()
        $readOnlyFiles = @()
        $hiddenAndReadOnlyFiles = @()
        $errorFiles = @()

        foreach ($file in $files) {
            try {
                $isHidden = $file.Attributes -band [System.IO.FileAttributes]::Hidden
                $isReadOnly = $file.Attributes -band [System.IO.FileAttributes]::ReadOnly
                
                if ($isHidden -and $isReadOnly) {
                    $hiddenAndReadOnlyFiles += $file
                    if (-not $suspiciousFiles.ContainsKey($file.Name)) {
                        $suspiciousFiles[$file.Name] = "Hidden and Read-only"
                    }
                } elseif ($isHidden) {
                    $hiddenFiles += $file
                    if (-not $suspiciousFiles.ContainsKey($file.Name)) {
                        $suspiciousFiles[$file.Name] = "Hidden file"
                    }
                } elseif ($isReadOnly) {
                    $readOnlyFiles += $file
                    if (-not $suspiciousFiles.ContainsKey($file.Name)) {
                        $suspiciousFiles[$file.Name] = "Read-only file"
                    }
                }

                $hash = Get-FileHash -Path $file.FullName -Algorithm SHA256 -ErrorAction SilentlyContinue
                if ($hash) {
                    if ($hashTable.ContainsKey($hash.Hash)) {
                        $hashTable[$hash.Hash].Add($file.Name)
                    } else {
                        $hashTable[$hash.Hash] = [System.Collections.Generic.List[string]]::new()
                        $hashTable[$hash.Hash].Add($file.Name)
                    }
                }
            } catch {
                $errorFiles += $file
                if (-not $suspiciousFiles.ContainsKey($file.Name)) {
                    $suspiciousFiles[$file.Name] = "Error analyzing file: $($_.Exception.Message)"
                }
            }
        }

        if ($hiddenAndReadOnlyFiles.Count -gt 0) {
            Write-Host "  Hidden & Read-only Files: $($hiddenAndReadOnlyFiles.Count) found" -ForegroundColor Yellow
            foreach ($file in $hiddenAndReadOnlyFiles) {
                Write-Host ("    {0}" -f $file.Name) -ForegroundColor White
            }
        }

        if ($hiddenFiles.Count -gt 0) {
            Write-Host "  Hidden Files: $($hiddenFiles.Count) found" -ForegroundColor Yellow
            foreach ($file in $hiddenFiles) {
                Write-Host ("    {0}" -f $file.Name) -ForegroundColor White
            }
        } else {
            Write-Host "  Hidden Files: None" -ForegroundColor Green
        }

        if ($readOnlyFiles.Count -gt 0) {
            Write-Host "  Read-Only Files: $($readOnlyFiles.Count)" -ForegroundColor Yellow
            foreach ($file in $readOnlyFiles) {
                Write-Host ("    {0}" -f $file.Name) -ForegroundColor White
            }
        } else {
            Write-Host "  Read-Only Files: None" -ForegroundColor Green
        }

        $repeatedHashes = $hashTable.GetEnumerator() | Where-Object { $_.Value.Count -gt 1 }
        if ($repeatedHashes) {
            Write-Host "  Duplicate Files: $($repeatedHashes.Count) sets found" -ForegroundColor Yellow
            foreach ($entry in $repeatedHashes) {
                foreach ($file in $entry.Value) {
                    if (-not $suspiciousFiles.ContainsKey($file)) {
                        $suspiciousFiles[$file] = "Duplicate file"
                    }
                }
                Write-Host ("    Duplicate set: {0}" -f ($entry.Value -join ", ")) -ForegroundColor White
            }
        } else {
            Write-Host "  Duplicates: None" -ForegroundColor Green
        }

        if ($suspiciousFiles.Count -gt 0) {
            Write-Host "`n  SUSPICIOUS FILES FOUND: $($suspiciousFiles.Count)/$totalFiles" -ForegroundColor Yellow
            foreach ($entry in $suspiciousFiles.GetEnumerator() | Sort-Object Key) {
                Write-Host ("    {0} : {1}" -f $entry.Key, $entry.Value) -ForegroundColor White
            }
        } else {
            Write-Host "`n  Prefetch integrity: Clean ($totalFiles files checked)" -ForegroundColor Green
        }
    }
} else {
    Write-Host "`nCouldnt find prefetch folder?? (check yo paths hoe)" -ForegroundColor Red
}

try {
    Write-Host "`nRecycle Bin" -ForegroundColor Cyan

    $logicalDisks = @(Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction SilentlyContinue)
    if ($logicalDisks.Count -eq 0) {
        $logicalDisks = @([PSCustomObject]@{ DeviceID = $env:SystemDrive.TrimEnd('\') })
    }

    foreach ($disk in $logicalDisks) {
        $recycleBinPath = Join-Path $disk.DeviceID '$Recycle.Bin'
        Write-Host ("  Drive {0}" -f $disk.DeviceID) -ForegroundColor White

        if (Test-Path -LiteralPath $recycleBinPath) {
            $recycleBinFolder = Get-Item -LiteralPath $recycleBinPath -Force
            $userFolders = Get-ChildItem -LiteralPath $recycleBinPath -Directory -Force -ErrorAction SilentlyContinue

            if ($userFolders) {
                $allDeletedItems = @()
                $latestModTime = $recycleBinFolder.LastWriteTime

                foreach ($userFolder in $userFolders) {
                    if ($userFolder.LastWriteTime -gt $latestModTime) {
                        $latestModTime = $userFolder.LastWriteTime
                    }

                    $userItems = Get-ChildItem -LiteralPath $userFolder.FullName -File -Force -ErrorAction SilentlyContinue
                    if ($userItems) {
                        $allDeletedItems += $userItems

                        $latestFile = $userItems | Sort-Object LastWriteTime -Descending | Select-Object -First 1
                        if ($latestFile -and $latestFile.LastWriteTime -gt $latestModTime) {
                            $latestModTime = $latestFile.LastWriteTime
                        }
                    }
                }

                Write-Host "    Last Modified: " -NoNewline -ForegroundColor White
                Write-Host $latestModTime.ToString("yyyy-MM-dd HH:mm:ss") -ForegroundColor Yellow

                if ($allDeletedItems.Count -gt 0) {
                    Write-Host "    Total Items: " -NoNewline -ForegroundColor White
                    Write-Host $allDeletedItems.Count -ForegroundColor Yellow

                    $latestItem = $allDeletedItems | Sort-Object LastWriteTime -Descending | Select-Object -First 1
                    Write-Host "    Latest Item: " -NoNewline -ForegroundColor White
                    Write-Host $latestItem.Name -ForegroundColor Gray
                } else {
                    Write-Host "    Status: " -NoNewline -ForegroundColor White
                    Write-Host "Folders present but empty" -ForegroundColor Green
                }
            } else {
                Write-Host "    Status: " -NoNewline -ForegroundColor White
                Write-Host "Emptyy" -ForegroundColor Green
                Write-Host "    Last Modified: " -NoNewline -ForegroundColor White
                Write-Host $recycleBinFolder.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss") -ForegroundColor Green
            }
        } else {
            Write-Host "    Not found at: $recycleBinPath" -ForegroundColor Yellow
        }
    }

    $clearEvent = Get-WinEvent -FilterHashtable @{LogName="System"; Id=10006} -MaxEvents 1 -ErrorAction SilentlyContinue
    if ($clearEvent) {
        Write-Host "  Last Cleared (Event): " -NoNewline -ForegroundColor White
        Write-Host $clearEvent.TimeCreated.ToString("yyyy-MM-dd HH:mm:ss") -ForegroundColor Red
    }

    Write-Host "`nRECENT FOLDER" -ForegroundColor Cyan
    $recentPath = "$env:APPDATA\Microsoft\Windows\Recent"
    if (Test-Path -LiteralPath $recentPath) {
        $recentItems = Get-ChildItem -LiteralPath $recentPath -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notmatch '(?i)\.(lnk|tmp|dat)$' }
        if ($recentItems) {
            Write-Host "  Not empty ($($recentItems.Count) non-shortcut items)" -ForegroundColor Yellow
            $rm = (Get-Item -LiteralPath $recentPath -Force).LastWriteTime
            Write-Host "  Last Modified: " -NoNewline -ForegroundColor White
            Write-Host $rm.ToString("yyyy-MM-dd HH:mm:ss") -ForegroundColor Yellow
        } else {
            Write-Host "  Empty (or only .lnk/.tmp/.dat)" -ForegroundColor Green
        }
    } else {
        Write-Host "  Not found" -ForegroundColor Yellow
    }

    Write-Host "`nACTIVITIES CACHE" -ForegroundColor Cyan
    $actPaths = @(
        "$env:LOCALAPPDATA\ConnectedDevicesPlatform",
        "$env:LOCALAPPDATA\Microsoft\Windows\ActivityHistory",
        "C:\ProgramData\Microsoft\Windows\ActivityHistory"
    )
    $actFound = $false
    foreach ($ap in $actPaths) {
        if (-not (Test-Path -LiteralPath $ap)) { continue }
        Get-ChildItem -LiteralPath $ap -Filter "ActivitiesCache.db" -Recurse -Depth 4 -ErrorAction SilentlyContinue | ForEach-Object {
            $actFound = $true
            $sz = $_.Length
            Write-Host ("  {0}" -f $_.FullName) -ForegroundColor Green
            Write-Host ("    Size: {0:N1} KB | Modified: {1}" -f ($sz / 1KB), $_.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor White
            if ($sz -lt 1024) {
                Write-Host "    Suspiciously small" -ForegroundColor Yellow
            }
        }
    }
    $ccp = "$env:LOCALAPPDATA\ConnectedDevicesPlatform"
    if (Test-Path -LiteralPath $ccp) {
        Get-ChildItem -LiteralPath $ccp -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like "L.*" } | ForEach-Object {
            Get-ChildItem -LiteralPath $_.FullName -Filter "ActivitiesCache.db" -Recurse -Depth 4 -ErrorAction SilentlyContinue | ForEach-Object {
                $actFound = $true
                Write-Host ("  {0}" -f $_.FullName) -ForegroundColor Green
                Write-Host ("    Size: {0:N1} KB | Modified: {1}" -f ($_.Length / 1KB), $_.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor White
            }
        }
    }
    if (-not $actFound) {
        Write-Host "  ActivitiesCache.db not found in searched paths" -ForegroundColor Yellow
    }

    Write-Host "`nSHELLBAG INI" -ForegroundColor Cyan
    $shellbagName = "shellbag_analyzer_cleaner.ini"
    $shellFound = $false
    foreach ($root in @($env:USERPROFILE, $env:PUBLIC, "$env:SystemRoot\Temp", "$env:ProgramData")) {
        if (-not (Test-Path -LiteralPath $root) -or $shellFound) { continue }
        Get-ChildItem -LiteralPath $root -Filter $shellbagName -Recurse -Depth 5 -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object {
            $shellFound = $true
            Write-Host ("  Found: {0}" -f $_.FullName) -ForegroundColor Yellow
            Write-Host ("    Created: {0} | Modified: {1}" -f $_.CreationTime.ToString("yyyy-MM-dd HH:mm:ss"), $_.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor White
        }
    }
    if (-not $shellFound) {
        Write-Host "  $shellbagName not found (limited search)" -ForegroundColor Green
    }

    Write-Host "`nJAVA PROCESSES" -ForegroundColor Cyan
    $javaHits = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(java|javaw|javaws)\.exe$' }
    if ($javaHits) {
        foreach ($jp in $javaHits) {
            try {
                $st = $jp.StartTime.ToString("HH:mm:ss")
            } catch {
                $st = "N/A"
            }
            Write-Host ("  {0} PID {1} | Started {2}" -f $jp.Name, $jp.Id, $st) -ForegroundColor Yellow
        }
    } else {
        Write-Host "  None" -ForegroundColor Green
    }

    Write-Host "`nRUNNING SCRIPTS" -ForegroundColor Cyan
    $suspiciousRoots = @(
        "$env:SystemRoot\Temp",
        "$env:SystemRoot\System32",
        $env:ProgramData,
        $env:PUBLIC,
        "$env:LOCALAPPDATA\Temp",
        "$env:APPDATA",
        "$env:USERPROFILE\Downloads"
    )
    $batRows = @()
    $pyRows = @()
    $allProc = Get-CimInstance -ClassName Win32_Process -ErrorAction SilentlyContinue
    foreach ($wp in $allProc) {
        $cl = $wp.CommandLine
        if ([string]::IsNullOrWhiteSpace($cl)) { continue }
        if ($cl -match '(?i)\.bat\b') {
            $batRows += [PSCustomObject]@{ ProcessId = $wp.ProcessId; Name = $wp.Name; CommandLine = $cl }
        }
        if ($cl -match '(?i)\.py\b') {
            $pyRows += [PSCustomObject]@{ ProcessId = $wp.ProcessId; Name = $wp.Name; CommandLine = $cl }
        }
    }
    if ($batRows.Count -gt 0) {
        Write-Host "  BAT ($($batRows.Count)):" -ForegroundColor Yellow
        foreach ($b in $batRows | Select-Object -First 15) {
            Write-Host ("    PID {0} {1}" -f $b.ProcessId, $b.Name) -ForegroundColor White
            $low = $b.CommandLine.ToLowerInvariant()
            $bad = $false
            foreach ($sr in $suspiciousRoots) {
                if ($sr -and $low.Contains($sr.ToLowerInvariant())) { $bad = $true; break }
            }
            if ($bad) {
                Write-Host ("      (suspicious path) {0}" -f ($b.CommandLine.Substring(0, [Math]::Min(120, $b.CommandLine.Length)))) -ForegroundColor Red
            } else {
                Write-Host ("      {0}" -f ($b.CommandLine.Substring(0, [Math]::Min(120, $b.CommandLine.Length)))) -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "  BAT: None" -ForegroundColor Green
    }
    if ($pyRows.Count -gt 0) {
        Write-Host "  PY ($($pyRows.Count)):" -ForegroundColor Yellow
        foreach ($p in $pyRows | Select-Object -First 15) {
            Write-Host ("    PID {0} {1}" -f $p.ProcessId, $p.Name) -ForegroundColor White
            $low = $p.CommandLine.ToLowerInvariant()
            $bad = $false
            foreach ($sr in $suspiciousRoots) {
                if ($sr -and $low.Contains($sr.ToLowerInvariant())) { $bad = $true; break }
            }
            if ($bad) {
                Write-Host ("      (suspicious path) {0}" -f ($p.CommandLine.Substring(0, [Math]::Min(120, $p.CommandLine.Length)))) -ForegroundColor Red
            } else {
                Write-Host ("      {0}" -f ($p.CommandLine.Substring(0, [Math]::Min(120, $p.CommandLine.Length)))) -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "  PY: None" -ForegroundColor Green
    }
    $cmdProcs = Get-Process -Name "cmd" -ErrorAction SilentlyContinue
    if ($cmdProcs) {
        Write-Host ("  cmd.exe running: {0}" -f $cmdProcs.Count) -ForegroundColor White
        foreach ($c in $cmdProcs | Select-Object -First 3) {
            try {
                Write-Host ("    PID {0} started {1}" -f $c.Id, $c.StartTime.ToString("HH:mm:ss")) -ForegroundColor White
            } catch {
                Write-Host ("    PID {0}" -f $c.Id) -ForegroundColor White
            }
        }
    }

    $consoleHistoryPath = "$env:USERPROFILE\AppData\Roaming\Microsoft\Windows\PowerShell\PSReadline\ConsoleHost_history.txt"
    Write-Host "`n  Console Host History:" -ForegroundColor Cyan
    
    if (Test-Path $consoleHistoryPath) {
        $historyFile = Get-Item -Path $consoleHistoryPath -Force
        Write-Host "    Last Modified: " -NoNewline -ForegroundColor White
        Write-Host $historyFile.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss") -ForegroundColor Yellow
        

        $attributes = $historyFile.Attributes
        if ($attributes -ne "Archive") {
            Write-Host "    Attributes: " -NoNewline -ForegroundColor White
            Write-Host $attributes -ForegroundColor Yellow
        } else {
            Write-Host "    Attributes: Normal" -ForegroundColor Green
        }
        

        $fileSize = $historyFile.Length
        Write-Host "    File Size: " -NoNewline -ForegroundColor White
        Write-Host "$([math]::Round($fileSize/1024, 2)) KB" -ForegroundColor Yellow
        if ($fileSize -eq 0) {
            Write-Host "    Empty (suspicious)" -ForegroundColor Yellow
        } elseif ($fileSize -lt 100) {
            Write-Host "    Very small file" -ForegroundColor Yellow
        }
        
    } else {
        Write-Host "    File not found: $consoleHistoryPath" -ForegroundColor Yellow
        Write-Host "    Note: PowerShell history may be disabled or never used" -ForegroundColor Gray
    }

} catch {
    Write-Host "  Error accessing system information: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nCheck Complete, hit up @valor4.0 if u run into any issues. " -ForegroundColor Cyan

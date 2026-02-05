# ================================
# Windows Optimization - Interactive Menu Script
# ================================
$ErrorActionPreference = 'Stop'

function Ensure-Admin {
    if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
        ).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
        Write-Host "Please run this script as Administrator." -ForegroundColor Red
        Exit 1
    }
}

function Create-RestorePoint {
    try {
        if (Get-Command -Name Checkpoint-Computer -ErrorAction SilentlyContinue) {
            Checkpoint-Computer -Description "Pre-Optimization Backup" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
            Write-Host "System restore point created." -ForegroundColor Green
        } else {
            Write-Host "System restore not supported / unavailable." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Failed to create restore point: $_" -ForegroundColor Yellow
    }
}

function Backup-StartupItems {
    try {
        $items = Get-CimInstance Win32_StartupCommand -ErrorAction SilentlyContinue
        $exportPath = "$env:USERPROFILE\Desktop\startup-items.csv"
        if ($items) {
            $items | Select-Object Name, Location, Command, User | Export-Csv -Path $exportPath -NoTypeInformation -Force
            Write-Host "Startup items backed up to: $exportPath"
        }
        $folders = @(
            "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup",
            "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup"
        )
        foreach ($f in $folders) {
            if (Test-Path $f) {
                $dest = "$env:USERPROFILE\Desktop\$(Split-Path $f -Leaf)-backup"
                Copy-Item -Path $f -Destination $dest -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    } catch {
        Write-Host "Failed to backup startup items: $_" -ForegroundColor Yellow
    }
}

function Disable-BackgroundApps {
    try {
        $path1 = "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications"
        New-Item -Path $path1 -Force | Out-Null
        Set-ItemProperty -Path $path1 -Name "GlobalUserDisabled" -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "BackgroundAppGlobalToggle" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        Write-Host "Background apps toggled off." -ForegroundColor Green
    } catch {
        Write-Host "Failed to disable background apps: $_" -ForegroundColor Yellow
    }
}

function Set-BestVisualPerformance {
    try {
        $path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
        New-Item -Path $path -Force | Out-Null
        Set-ItemProperty -Path $path -Name VisualFXSetting -Value 2 -ErrorAction SilentlyContinue
        Write-Host "Visual effects set to Best Performance." -ForegroundColor Green
    } catch {
        Write-Host "Failed to set visual effects: $_" -ForegroundColor Yellow
    }
}

function Enable-UltimatePowerPlan {
    try {
        $schemeGuid = "e9a42b02-d5df-448d-aa00-03f14749eb61"
        try { powercfg -duplicatescheme $schemeGuid | Out-Null } catch {}
        $list = powercfg -list 2>$null
        $all = ($list -join "`n")
        if ($all -match "Power Scheme GUID:\s*([0-9a-fA-F-]+)\s*\((?:Ultimate Performance|Ultimate performance)\)") {
            $guid = $Matches[1]
            powercfg -setactive $guid
            Write-Host "Ultimate Performance plan activated." -ForegroundColor Green
        } else {
            Write-Host "Ultimate Performance plan not found/available." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Failed to enable Ultimate Performance: $_" -ForegroundColor Yellow
    }
}

function Run-BasicTasks {
    Write-Host "Running basic optimizations..." -ForegroundColor Cyan
    Create-RestorePoint
    Backup-StartupItems
    Disable-BackgroundApps
    Set-BestVisualPerformance
    Enable-UltimatePowerPlan
    Write-Host "Basic tasks complete. Please review your Desktop for backups." -ForegroundColor Green
}

# Main Menu
Ensure-Admin

while ($true) {
    Write-Host ""
    Write-Host "=== Windows Optimization Menu ===" -ForegroundColor Cyan
    Write-Host "1) Run BASIC tasks only (no debloater)"
    Write-Host "2) Run Chris Titus Tech WinUtil (debloater)"
    Write-Host "3) Run WinHance (debloater)"
    Write-Host "4) Exit"
    $sel = Read-Host "Choose an option (1-4)"
    switch ($sel) {
        '1' {
            Run-BasicTasks
        }
        '2' {
            Write-Host "Launching Chris Titus Tech WinUtil..." -ForegroundColor Yellow
            irm "https://christitus.com/win" | iex
        }
        '3' {
            Write-Host "Launching WinHance..." -ForegroundColor Yellow
            irm "https://get.winhance.net" | iex
        }
        '4' {
            Write-Host "Exiting..." -ForegroundColor Cyan
            break
        }
        default { Write-Host "Invalid selection." -ForegroundColor Red }
    }
}

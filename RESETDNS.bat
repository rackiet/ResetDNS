@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem ResetDNS - Windows DNS cache utility
rem Author: rackiet (https://github.com/rackiet)

set "RESETDNS_NO_PAUSE=0"
set "RESETDNS_EXIT_CODE=0"

if not "%~2"=="" goto :usage_error
if "%~1"=="" goto :run
if /i "%~1"=="/help" goto :help
if "%~1"=="/?" goto :help
if /i "%~1"=="/nopause" (
    set "RESETDNS_NO_PAUSE=1"
    goto :run
)
goto :usage_error

:run
echo ResetDNS - Windows DNS Cache Utility
echo By rackiet - https://github.com/rackiet
echo.

if not exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" (
    echo [ERROR] Windows PowerShell was not found.
    set "RESETDNS_EXIT_CODE=1"
    goto :finish
)

"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "try {" ^
    "    $ipconfigPath = Join-Path $env:SystemRoot 'System32\ipconfig.exe';" ^
    "    $identity = [Security.Principal.WindowsIdentity]::GetCurrent();" ^
    "    $principal = New-Object Security.Principal.WindowsPrincipal($identity);" ^
    "    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {" ^
    "        Write-Host 'Clearing the Windows DNS cache...';" ^
    "        & $ipconfigPath /flushdns;" ^
    "        $flushExitCode = $LASTEXITCODE;" ^
    "    } else {" ^
    "        Write-Host 'Click Yes in the Windows UAC prompt to clear the DNS cache.';" ^
    "        $flushProcess = Start-Process -FilePath $ipconfigPath -ArgumentList '/flushdns' -Verb RunAs -WindowStyle Hidden -PassThru;" ^
    "        $flushProcess.WaitForExit();" ^
    "        $flushExitCode = $flushProcess.ExitCode;" ^
    "    };" ^
    "    if ($null -eq $flushExitCode -or $flushExitCode -ne 0) {" ^
    "        throw ('ipconfig /flushdns failed. Exit code: ' + $flushExitCode);" ^
    "    };" ^
    "    exit 0;" ^
    "} catch {" ^
    "    $failure = $_.Exception;" ^
    "    while ($null -ne $failure) {" ^
    "        if ($failure -is [System.ComponentModel.Win32Exception] -and $failure.NativeErrorCode -eq 1223) {" ^
    "            Write-Host '[CANCELLED] Administrator access was cancelled. The DNS cache was not cleared.';" ^
    "            exit 2;" ^
    "        };" ^
    "        $failure = $failure.InnerException;" ^
    "    };" ^
    "    Write-Host ('[ERROR] ' + $_.Exception.Message);" ^
    "    exit 1;" ^
    "}"

set "RESETDNS_EXIT_CODE=%ERRORLEVEL%"
if not "%RESETDNS_EXIT_CODE%"=="0" goto :finish

echo.
echo [SUCCESS] The Windows DNS cache has been cleared.
echo Try opening the affected website again.
echo.
echo DNS caches in your browser or at your VPN or ISP may take additional time
echo to refresh. See README.md if the website is still unavailable.
goto :finish

:help
echo ResetDNS - Windows DNS Cache Utility
echo.
echo Usage:
echo   RESETDNS.bat            Clear the DNS cache, then wait for a key press.
echo   RESETDNS.bat /nopause   Clear the DNS cache without waiting for a key press.
echo   RESETDNS.bat /help      Display this help message.
echo.
echo Administrator privileges are requested through UAC when needed.
echo The /nopause option still requires UAC approval unless already elevated.
exit /b 0

:usage_error
echo [ERROR] Invalid arguments. Run RESETDNS.bat /help for usage information.
exit /b 3

:finish
echo.
if "%RESETDNS_NO_PAUSE%"=="0" (
    echo Press any key to close...
    pause >nul
)
exit /b %RESETDNS_EXIT_CODE%

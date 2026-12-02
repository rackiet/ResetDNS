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
echo Oleh rackiet - https://github.com/rackiet
echo.

if not exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" (
    echo [GAGAL] Windows PowerShell tidak ditemukan.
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
    "        Write-Host 'Membersihkan cache DNS Windows...';" ^
    "        & $ipconfigPath /flushdns;" ^
    "        $flushExitCode = $LASTEXITCODE;" ^
    "    } else {" ^
    "        Write-Host 'Klik Yes pada dialog UAC Windows untuk membersihkan cache DNS.';" ^
    "        $flushProcess = Start-Process -FilePath $ipconfigPath -ArgumentList '/flushdns' -Verb RunAs -WindowStyle Hidden -PassThru;" ^
    "        $flushProcess.WaitForExit();" ^
    "        $flushExitCode = $flushProcess.ExitCode;" ^
    "    };" ^
    "    if ($null -eq $flushExitCode -or $flushExitCode -ne 0) {" ^
    "        throw ('ipconfig /flushdns gagal. Kode keluar: ' + $flushExitCode);" ^
    "    };" ^
    "    exit 0;" ^
    "} catch {" ^
    "    $failure = $_.Exception;" ^
    "    while ($null -ne $failure) {" ^
    "        if ($failure -is [System.ComponentModel.Win32Exception] -and $failure.NativeErrorCode -eq 1223) {" ^
    "            Write-Host '[BATAL] Permintaan Administrator dibatalkan. Cache DNS belum dibersihkan.';" ^
    "            exit 2;" ^
    "        };" ^
    "        $failure = $failure.InnerException;" ^
    "    };" ^
    "    Write-Host ('[GAGAL] ' + $_.Exception.Message);" ^
    "    exit 1;" ^
    "}"

set "RESETDNS_EXIT_CODE=%ERRORLEVEL%"
if not "%RESETDNS_EXIT_CODE%"=="0" goto :finish

echo.
echo [BERHASIL] Cache DNS Windows sudah dibersihkan.
echo Coba buka kembali situs yang sebelumnya bermasalah.
echo.
echo Cache DNS pada browser, VPN, atau ISP dapat memerlukan waktu tersendiri
echo untuk diperbarui. Lihat README.md jika situs masih belum bisa diakses.
goto :finish

:help
echo ResetDNS - Windows DNS Cache Utility
echo.
echo Penggunaan:
echo   RESETDNS.bat            Bersihkan cache DNS, lalu tunggu tombol ditekan.
echo   RESETDNS.bat /nopause   Bersihkan cache DNS tanpa menunggu tombol.
echo   RESETDNS.bat /help      Tampilkan bantuan ini.
echo.
echo Hak Administrator diminta melalui UAC jika diperlukan.
echo Opsi /nopause tetap memerlukan persetujuan UAC saat belum Administrator.
exit /b 0

:usage_error
echo [GAGAL] Argumen tidak valid. Jalankan RESETDNS.bat /help untuk bantuan.
exit /b 3

:finish
echo.
if "%RESETDNS_NO_PAUSE%"=="0" (
    echo Tekan tombol apa saja untuk menutup...
    pause >nul
)
exit /b %RESETDNS_EXIT_CODE%

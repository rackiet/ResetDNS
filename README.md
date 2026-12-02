# ResetDNS

A Windows utility for clearing the local DNS cache with a single batch file. ResetDNS runs `ipconfig /flushdns`, requests Administrator privileges through User Account Control (UAC) when needed, and reports the result.

**Author:** [rackiet](https://github.com/rackiet)

## Overview

ResetDNS can help when Windows retains outdated DNS lookup results, such as after a server address changes or a new domain becomes active. These cached results may include an old IP address or a response indicating that a domain does not exist (*negative DNS caching*).

Features:

- Automatic requests for Administrator privileges through UAC.
- Success reporting based on the `ipconfig` exit code.
- Clear error messages for failed operations or cancelled UAC requests.
- A terminal mode without a final pause, plus built-in help.
- Uses standard Windows components with no additional dependencies to install.

## Requirements

- Windows 10 or Windows 11.
- Built-in Windows PowerShell available.
- Administrator access or Administrator credentials to approve UAC requests.

## Usage

### File Explorer

1. Save `RESETDNS.bat` to your computer, or download this repository as a ZIP file and extract it.
2. Double-click `RESETDNS.bat`.
3. If a UAC prompt appears, select **Yes**. Windows may request Administrator credentials.
4. Wait for **`[SUCCESS] The Windows DNS cache has been cleared.`**
5. Try opening the affected website again, then press any key to close the ResetDNS window.

### Terminal

Open a terminal in the folder containing the file, then run:

```powershell
.\RESETDNS.bat
```

To exit without waiting for a key press:

```powershell
.\RESETDNS.bat /nopause
```

The `/nopause` option skips the final pause. UAC approval is still required if the terminal is not already running as Administrator.

To display help:

```powershell
.\RESETDNS.bat /help
```

## How It Works

1. The script checks whether the terminal has Administrator privileges.
2. If it does, the script runs `ipconfig /flushdns` directly. Otherwise, PowerShell requests elevated privileges through UAC for **the cache-clearing command only**.
3. The script waits for the process to finish and checks its exit code to determine whether the operation succeeded.

The network operation performed is:

```bat
ipconfig /flushdns
```

This operation clears the DNS cache on the computer. DNS server settings, VPN connections, and domain configuration remain unchanged. Clearing the cache does not require a restart.

## Exit Codes

Check the exit code using `$LASTEXITCODE` in PowerShell or `%ERRORLEVEL%` in Command Prompt.

| Code | Meaning |
| --- | --- |
| `0` | The cache was cleared successfully, or help was displayed. |
| `1` | The operation failed, including when PowerShell is unavailable. |
| `2` | The UAC request was cancelled. |
| `3` | Invalid arguments were supplied. |

## Troubleshooting

The success message confirms that **the Windows DNS cache was cleared**. Website availability must be checked separately.

- **The browser still uses cached results:** close and reopen the browser, then try the website again.
- **Your VPN or ISP DNS resolver still has an old response:** wait for its cache lifetime (*TTL*) to expire. This local command cannot clear caches on those servers.
- **The domain is new or its DNS configuration recently changed:** resolvers may refresh their results at different times. Verify that the DNS records and nameservers are correct.
- **The operation fails:** read the error message, approve the UAC request, or launch the file using **Run as administrator**. On an organization-managed device, contact your Administrator if device policies restrict this operation.

DNS configuration errors, HTTPS certificate issues, and website server failures require fixes specific to their causes.

## References

- [Microsoft Learn: ipconfig](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/ipconfig)
- [Microsoft Learn: Start-Process](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process?view=powershell-5.1)
- [Cloudflare: Newly created record still does not resolve](https://developers.cloudflare.com/dns/troubleshooting/dns-issues/#newly-created-record-still-does-not-resolve)

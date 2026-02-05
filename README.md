# windows-optimization

This repo contains scripts to optimize Windows:

- **Windows-Optimization-Interactive.ps1**: Interactive menu script.
  - Option 1: Run basic safe optimizations only.
  - Option 2: Run Chris Titus Tech WinUtil (debloater, via `irm "https://christitus.com/win" | iex`)
  - Option 3: Run WinHance (debloater, via `irm "https://get.winhance.net" | iex`)
- **windows-optimization-safe.ps1**: Safer, backup-focused optimization script with logging and dry-run support.
- **windows-optimization-original.ps1**: Original fast-optimization script (archival copy).

Instructions:
1. Clone the repo or create files in the repository.
2. Right-click a .ps1 file > Run with PowerShell (as Administrator), or run from an elevated PowerShell console.
3. For maximum safety, start with `windows-optimization-safe.ps1` in dry-run mode to review actions:
   - Example: `.\windows-optimization-safe.ps1 -DryRun`
4. Options 2 & 3 in the interactive script download and execute remote code. Only run those if you trust the remote source and have reviewed the downloaded script.

⚠ Security Warning:
- Options that use `Invoke-RestMethod`/`irm` piped to `iex` execute remote code immediately. This is inherently risky.
- Review any remote script contents before running.
- Backups are saved to your Desktop by default; confirm those backups exist before applying destructive actions.

License: MIT (see LICENSE)
Attribution:
- Chris Titus Tech WinUtil: https://christitus.com/win
- WinHance: https://get.winhance.net

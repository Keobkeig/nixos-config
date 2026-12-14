# Rex panes on this PC ask which shell to open: WSL zsh (in the same folder,
# D:\code -> /mnt/d/code) or PowerShell. Enter or w picks WSL, p picks PowerShell,
# and after 3 seconds it opens WSL. Other terminals, ssh, and `pwsh -Command` runs
# are untouched. Set REX_PWSH=1 to skip the question and keep PowerShell.
$rexScripted = [Environment]::GetCommandLineArgs() | Where-Object { $_ -match '^-(c|command|f|file|e|ec|encodedcommand)$' }
if ($env:REX_BLOCK -and -not $env:REX_PWSH -and -not $rexScripted) {
    Write-Host -NoNewline "Shell?  [Enter/w] WSL zsh   [p] PowerShell  "
    $deadline = (Get-Date).AddSeconds(3)
    while ((Get-Date) -lt $deadline -and -not [Console]::KeyAvailable) { Start-Sleep -Milliseconds 50 }
    $key = if ([Console]::KeyAvailable) { [Console]::ReadKey($true).KeyChar } else { '' }
    Write-Host ''
    if ("$key" -ne 'p') {
        # Rex's own WSLENV (it lists REX_BLOCK and others) makes wsl.exe time out
        # with Wsl/Service/0x8007274c; pass only what zsh needs.
        $env:WSLENV = 'COLORTERM:TERM_PROGRAM'
        wsl.exe -d Ubuntu-24.04
        exit $LASTEXITCODE
    }
}

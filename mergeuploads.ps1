param(
    [string]$TodoFile
)

$lines = Get-Content -Path $TodoFile
$output = @()
$prevSubject = $null

foreach ($line in $lines) {
    # Match "pick" or "p", the commit hash, and capture the commit message subject
    if ($line -match '^(?:pick|p)\s+([0-9a-f]+)\s+(.*)$') {
        $hash = $Matches[1]
        $subject = $Matches[2].Trim()

        if ($subject -eq $prevSubject) {
            # Consecutive duplicate name: squash into the previous commit
            $output += "fixup $hash $subject"
        }
        else {
            # New commit name: keep it and track its subject
            $output += "pick $hash $subject"
            $prevSubject = $subject
        }
    }
    else {
        # Preserve comments, blank lines, or other rebase commands
        $output += $line
    }
}

# Write back using clean UTF-8 without BOM
[System.IO.File]::WriteAllLines(
    $TodoFile, 
    $output, 
    (New-Object System.Text.UTF8Encoding($false))
)

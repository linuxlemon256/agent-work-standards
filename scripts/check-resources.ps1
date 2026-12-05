param(
  [string]$Name,
  [int]$Port,
  [string]$Root = (Join-Path $HOME '.reuseresource'),
  [switch]$WriteStamp
)

$ErrorActionPreference = 'Stop'
$verdict = @()

# Unicode code points preserve compatibility with records created by older templates.
$legacyFields = @{
  'Package' = -join [char[]](0x5305, 0x540d)
  'Model' = -join [char[]](0x6a21, 0x578b, 0x540d)
  'Component' = -join [char[]](0x7ec4, 0x4ef6)
  'Service Name' = -join [char[]](0x670d, 0x52a1, 0x540d)
  'Version' = -join [char[]](0x7248, 0x672c)
  'Platform' = -join [char[]](0x5e73, 0x53f0, 0x6807, 0x7b7e)
  'Model Type' = -join [char[]](0x6a21, 0x578b, 0x7c7b, 0x578b)
  'Architecture' = -join [char[]](0x9002, 0x7528, 0x67b6, 0x6784)
  'Base Model' = -join [char[]](0x4f9d, 0x6258, 0x5e95, 0x6a21)
  'Quantization' = -join [char[]](0x91cf, 0x5316, 0x4f4d)
  'Size' = -join [char[]](0x5927, 0x5c0f)
  'Status' = -join [char[]](0x72b6, 0x6001)
  'Path' = -join [char[]](0x8def, 0x5f84)
  'Process Name' = -join [char[]](0x8fdb, 0x7a0b, 0x5185, 0x670d, 0x52a1, 0x540d)
  'Service Path' = -join [char[]](0x670d, 0x52a1, 0x6587, 0x4ef6, 0x8def, 0x5f84)
  'Issue' = -join [char[]](0x95ee, 0x9898)
}

function Get-FieldPattern($keys) {
  $aliases = foreach ($key in $keys) {
    [regex]::Escape($key)
    if ($legacyFields.ContainsKey($key)) {
      [regex]::Escape($legacyFields[$key])
    }
  }
  return '(?:' + ($aliases -join '|') + ')'
}

function Get-Field($text, $key) {
  $pattern = Get-FieldPattern $key
  $match = [regex]::Match($text, "(?im)^-\s*$pattern\s*:\s*(.+?)\s*$")
  if ($match.Success) { return $match.Groups[1].Value }
  return ''
}

Write-Output "== Resource registry checks: $Root =="

if (-not (Test-Path -LiteralPath $Root)) {
  Write-Output "Note: Registry directory not found ($Root). Skipping registry lookups and checking local state only."
}

$escapedName = if ($Name) { [regex]::Escape($Name) } else { '' }

# Check 0: known issues and fixes.
if ($Name) {
  $issueDir = Join-Path $Root 'issues'
  $issueHits = @()
  if (Test-Path -LiteralPath $issueDir) {
    foreach ($file in Get-ChildItem -LiteralPath $issueDir -File -Filter '*.md') {
      $text = [IO.File]::ReadAllText($file.FullName)
      if ($file.Name -like "*$Name*" -or $text -match $escapedName) {
        $status = Get-Field $text 'Status'
        $issue = Get-Field $text 'Issue'
        if ($issue.Length -gt 60) { $issue = $issue.Substring(0, 60) + '...' }
        $issueHits += "  - $($file.Name) | Status=$status`n    Issue=$issue"
      }
    }
  }
  if ($issueHits.Count -gt 0) {
    Write-Output "Check 0 - Issues: $($issueHits.Count) matches. Read the fixes first."
    $issueHits | Select-Object -First 5 | ForEach-Object { Write-Output $_ }
    if ($issueHits.Count -gt 5) { Write-Output "  ... $($issueHits.Count - 5) more" }
    $verdict += "Issues=matched($($issueHits.Count))"
  } else {
    Write-Output "Check 0 - Issues: no matches"
    $verdict += 'Issues=none'
  }
}

# Check 1: dependencies and other reusable assets.
if ($Name) {
  $hits = @()
  $nameFields = Get-FieldPattern @('Package', 'Model', 'Component', 'Service Name')
  foreach ($category in @('python', 'native', 'models', 'services', 'projects', 'images')) {
    $directory = Join-Path $Root $category
    if (-not (Test-Path -LiteralPath $directory)) { continue }
    foreach ($file in Get-ChildItem -LiteralPath $directory -Recurse -File -Filter '*.md') {
      if ($file.Name -eq 'README.md') { continue }
      $text = [IO.File]::ReadAllText($file.FullName)
      if ($file.Name -like "*$Name*" -or $text -match "(?im)^-\s*$nameFields\s*:\s*.*$escapedName") {
        $package = Get-Field $text 'Package'
        if (-not $package) { $package = Get-Field $text 'Model' }
        $parts = @()
        if ($package) { $parts += "Name=$package" }
        foreach ($key in @('Version', 'Platform', 'Model Type', 'Architecture', 'Base Model', 'Quantization', 'Size', 'Status')) {
          $value = Get-Field $text $key
          if ($value) { $parts += "$key=$value" }
        }
        $path = Get-Field $text 'Path'
        $hits += "  - $($file.Name) | " + ($parts -join ' ') + "`n    Path=$path"
      }
    }
  }
  if ($hits.Count -gt 0) {
    Write-Output "Check 1 - Resources: $($hits.Count) matches. Verify before reusing."
    $hits | Select-Object -First 8 | ForEach-Object { Write-Output $_ }
    if ($hits.Count -gt 8) { Write-Output "  ... $($hits.Count - 8) more. Refine the keyword to see them." }
    $verdict += "Resources=matched($($hits.Count))"
  } else {
    Write-Output "Check 1 - Resources: no matches"
    $verdict += 'Resources=none'
  }
} else {
  $verdict += 'Resources=not checked'
}

# Checks 2 and 3: registered services and live listeners.
if ($Port -gt 0) {
  $serviceDir = Join-Path $Root 'services'
  $services = @()
  if (Test-Path -LiteralPath $serviceDir) {
    $services = Get-ChildItem -LiteralPath $serviceDir -File -Filter "$Port-*.md"
  }
  if ($services.Count -gt 0) {
    Write-Output "Check 2 - Services: $($services.Count) registry entries for port $Port"
    foreach ($file in $services) {
      $text = [IO.File]::ReadAllText($file.FullName)
      Write-Output "  - $($file.Name) | Service=$(Get-Field $text 'Service Name') Process=$(Get-Field $text 'Process Name') Path=$(Get-Field $text 'Service Path')"
    }
    $verdict += "Services=registered($($services.Count))"
  } else {
    Write-Output "Check 2 - Services: no registry entry for port $Port"
    $verdict += 'Services=none'
  }

  $connection = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($connection) {
    $process = Get-Process -Id $connection.OwningProcess -ErrorAction SilentlyContinue
    Write-Output "Check 3 - Listener: port $Port in use | PID=$($connection.OwningProcess) Process=$($process.ProcessName)"
    $verdict += "Listener=in use($($process.ProcessName))"
  } else {
    Write-Output "Check 3 - Listener: port $Port is free"
    $verdict += 'Listener=none'
  }
} else {
  $verdict += 'Port=not checked'
}

Write-Output ("Result: " + ($verdict -join ' / '))

# Read-only by default. Write a stamp only when explicitly requested and the registry exists.
if ($WriteStamp -and (Test-Path -LiteralPath $Root)) {
  $stamp = Join-Path $Root '.gate-stamp'
  try {
    @{ at = (Get-Date).ToString('o'); name = $Name; port = $Port; verdict = ($verdict -join ' / ') } |
      ConvertTo-Json -Compress | Set-Content -LiteralPath $stamp -Encoding UTF8
  } catch { }
}

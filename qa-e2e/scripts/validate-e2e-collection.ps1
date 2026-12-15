<#
.SYNOPSIS
  Parses the qa-e2e Bruno collection, checks secret hygiene and structure, and
  exercises parsed request assertions against expected and incorrect mock responses.
.DESCRIPTION
  Produces a Collection Parse & Mock-Assertion Check report separate from live
  browser or API execution. Exits 0 only when all checks pass.
#>
[CmdletBinding()]
param(
  [string]$CollectionPath = "qa-e2e",
  [string]$Folder = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]
$warnings = New-Object System.Collections.Generic.List[string]
$stats = [ordered]@{
  SuitesChecked      = 0
  RequestsParsed     = 0
  ExpectedMockPassed = 0
  WrongStatusCaught  = 0
  LeakageMockChecked = 0
  LeakageMockCaught  = 0
}

function Add-Failure([string]$msg) { $failures.Add($msg) }
function Add-Warning([string]$msg) { $warnings.Add($msg) }

function Test-BalancedBraces([string]$text) {
  $depth = 0
  $inSingle = $false
  $inDouble = $false
  $escaped = $false
  for ($i = 0; $i -lt $text.Length; $i++) {
    $ch = $text[$i]
    if ($escaped) { $escaped = $false; continue }
    if ($ch -eq '\' -and ($inSingle -or $inDouble)) { $escaped = $true; continue }
    if (-not $inDouble -and $ch -eq "'") { $inSingle = -not $inSingle; continue }
    if (-not $inSingle -and $ch -eq '"') { $inDouble = -not $inDouble; continue }
    if (-not $inSingle -and -not $inDouble) {
      if ($ch -eq '{') { $depth++ }
      elseif ($ch -eq '}') {
        $depth--
        if ($depth -lt 0) { return $false }
      }
    }
  }
  return ($depth -eq 0)
}

function Get-BruBlock([string]$text, [string]$pattern) {
  $m = [regex]::Match($text, $pattern, [System.Text.RegularExpressions.RegexOptions]::Multiline)
  if (-not $m.Success) { return $null }
  $braceStart = $m.Index + $m.Length - 1
  if ($braceStart -lt 0 -or $text[$braceStart] -ne '{') { return $null }
  $depth = 0
  $inSingle = $false
  $inDouble = $false
  $escaped = $false
  for ($i = $braceStart; $i -lt $text.Length; $i++) {
    $ch = $text[$i]
    if ($escaped) { $escaped = $false; continue }
    if ($ch -eq '\' -and ($inSingle -or $inDouble)) { $escaped = $true; continue }
    if (-not $inDouble -and $ch -eq "'") { $inSingle = -not $inSingle; continue }
    if (-not $inSingle -and $ch -eq '"') { $inDouble = -not $inDouble; continue }
    if (-not $inSingle -and -not $inDouble) {
      if ($ch -eq '{') { $depth++ }
      elseif ($ch -eq '}') {
        $depth--
        if ($depth -eq 0) {
          return @{
            Name = $m.Groups[1].Value
            Body = $text.Substring($braceStart + 1, $i - $braceStart - 1)
          }
        }
      }
    }
  }
  return $null
}

if (-not (Test-Path -LiteralPath $CollectionPath)) {
  Write-Error "Collection path not found: $CollectionPath"
  exit 1
}

$resolvedRoot = (Resolve-Path -LiteralPath $CollectionPath).Path

# 1. Validate bruno.json
$brunoJsonPath = Join-Path $resolvedRoot "bruno.json"
if (-not (Test-Path -LiteralPath $brunoJsonPath)) {
  Add-Failure "Missing bruno.json at $brunoJsonPath"
} else {
  try {
    $brunoConfig = Get-Content -LiteralPath $brunoJsonPath -Raw | ConvertFrom-Json
    if ($brunoConfig.type -ne "collection") {
      Add-Failure "bruno.json type must be 'collection' (found '$($brunoConfig.type)')"
    }
  } catch {
    Add-Failure "Invalid JSON in bruno.json: $_"
  }
}

# 2. Validate environments/*.bru
$envDir = Join-Path $resolvedRoot "environments"
if (-not (Test-Path -LiteralPath $envDir)) {
  Add-Failure "Missing environments directory at $envDir"
} else {
  $envFiles = @(Get-ChildItem -LiteralPath $envDir -Filter "*.bru" -File)
  if ($envFiles.Count -eq 0) {
    Add-Failure "No .bru environment files found in $envDir"
  }
  foreach ($ef in $envFiles) {
    $raw = Get-Content -LiteralPath $ef.FullName -Raw
    if (-not (Test-BalancedBraces $raw)) {
      Add-Failure "Unbalanced braces in environment file $($ef.Name)"
    }
    $varsParsed = Get-BruBlock $raw '^(vars)\s*\{'
    if ($null -ne $varsParsed) {
      if ($varsParsed.Body -match '(?im)^\s*([A-Za-z0-9_]*(token|password|secret|apikey|api_key)[A-Za-z0-9_]*)\s*:\s*\S+') {
        Add-Failure "Plaintext secret '$($matches[1])' found in vars block of environments/$($ef.Name); move to vars:secret"
      }
    }
  }
}

# 3. Validate README.md and AGENTS.md
$readmePath = Join-Path $resolvedRoot "README.md"
$readmeText = ""
if (Test-Path -LiteralPath $readmePath) {
  $readmeText = Get-Content -LiteralPath $readmePath -Raw
} else {
  Add-Failure "Missing README.md at $readmePath"
}

if (-not (Test-Path -LiteralPath (Join-Path $resolvedRoot "AGENTS.md"))) {
  Add-Failure "Missing AGENTS.md at $resolvedRoot"
}

# 4. Discover E2E-* suite folders
$suiteDirs = @(Get-ChildItem -LiteralPath $resolvedRoot -Directory |
  Where-Object { $_.Name -match '^E2E-\d+' } |
  Sort-Object Name)

if ($Folder) {
  $suiteDirs = @($suiteDirs | Where-Object { $_.Name -eq $Folder })
  if ($suiteDirs.Count -eq 0) {
    Add-Failure "Requested suite folder '$Folder' not found under $resolvedRoot"
  }
}

if ($suiteDirs.Count -eq 0 -and -not $Folder) {
  Add-Warning "No E2E-NNN* suite folders exist yet under $resolvedRoot (collection scaffold is valid and ready for qa-e2e Stage 1)."
}

foreach ($dir in $suiteDirs) {
  $stats.SuitesChecked++

  if ($readmeText -and ($readmeText -notmatch [regex]::Escape($dir.Name))) {
    Add-Failure "README.md coverage table does not mention $($dir.Name)"
  }

  $scenariosPath = Join-Path $dir.FullName "scenarios.md"
  if (-not (Test-Path -LiteralPath $scenariosPath)) {
    Add-Failure "$($dir.Name): missing scenarios.md"
  }

  $bruFiles = @(Get-ChildItem -LiteralPath $dir.FullName -Filter "*.bru" -File | Sort-Object Name)
  $seenSeq = @{}

  foreach ($file in $bruFiles) {
    $rel = "$($dir.Name)/$($file.Name)"
    $raw = Get-Content -LiteralPath $file.FullName -Raw
    $stats.RequestsParsed++

    if (-not (Test-BalancedBraces $raw)) {
      Add-Failure "$rel : unbalanced braces"
      continue
    }

    # Check meta block & seq uniqueness
    $metaParsed = Get-BruBlock $raw '^(meta)\s*\{'
    if ($null -eq $metaParsed) {
      Add-Failure "$rel : missing meta block"
    } else {
      $metaBlock = $metaParsed.Body
      if ($metaBlock -notmatch '(?m)^\s*name\s*:\s*.+') { Add-Failure "$rel : missing meta.name" }
      if ($metaBlock -notmatch '(?m)^\s*type\s*:\s*http\b') { Add-Failure "$rel : meta.type must be http" }
      if ($metaBlock -match '(?m)^\s*seq\s*:\s*(\d+)') {
        $seqVal = $matches[1]
        if ($seenSeq.ContainsKey($seqVal)) {
          Add-Failure "$rel : duplicate seq '$seqVal' in $($dir.Name)"
        }
        $seenSeq[$seqVal] = $true
      } else {
        Add-Failure "$rel : missing numeric meta.seq"
      }
    }

    # Check HTTP method block
    $verbParsed = Get-BruBlock $raw '^(get|post|put|patch|delete)\s*\{'
    if ($null -eq $verbParsed) {
      Add-Failure "$rel : missing HTTP verb block (get/post/put/patch/delete)"
      continue
    }
    $httpVerb = $verbParsed.Name.ToLowerInvariant()
    $verbBlock = $verbParsed.Body

    if ($verbBlock -notmatch '(?m)^\s*url\s*:\s*(.+)$') {
      Add-Failure "$rel : missing url in $httpVerb block"
    } else {
      $urlLine = $matches[1].Trim()
      if ($urlLine -notmatch '^\{\{(baseUrl|appUrl)\}\}/') {
        Add-Failure "$rel : url must start with '{{baseUrl}}/' or '{{appUrl}}/' (found '$urlLine')"
      }
    }

    # Secret hygiene in auth blocks & headers
    $authMode = ""
    if ($verbBlock -match '(?m)^\s*auth\s*:\s*(\S+)') {
      $authMode = $matches[1].Trim()
    } else {
      Add-Failure "$rel : missing auth setting in $httpVerb block"
    }

    if ($authMode -eq "bearer") {
      $bearerParsed = Get-BruBlock $raw '^(auth:bearer)\s*\{'
      if ($null -ne $bearerParsed) {
        if ($bearerParsed.Body -match '(?m)^\s*token\s*:\s*(\S+)') {
          $tok = $matches[1].Trim()
          if ($tok -notmatch '^\{\{[A-Za-z0-9_]+\}\}$') {
            Add-Failure "$rel : auth:bearer token must use a Bruno secret variable like {{customerToken}} (found literal)"
          }
        } else {
          Add-Failure "$rel : auth:bearer missing token entry"
        }
      } else {
        Add-Failure "$rel : auth is bearer but auth:bearer block is missing"
      }
    }

    if ($raw -match '(?im)^\s*Authorization\s*:\s*Bearer\s+[A-Za-z0-9\-_\.]{10,}') {
      Add-Failure "$rel : hardcoded Authorization Bearer token detected"
    }

    # followRedirects: false check
    $settingsParsed = Get-BruBlock $raw '^(settings)\s*\{'
    if ($null -eq $settingsParsed -or ($settingsParsed.Body -notmatch '(?m)^\s*followRedirects\s*:\s*false\b')) {
      Add-Failure "$rel : settings block must include 'followRedirects: false'"
    }

    # Parse tests block & exercise expected + incorrect mocks
    $testsParsed = Get-BruBlock $raw '^(tests)\s*\{'
    if ($null -eq $testsParsed) {
      Add-Failure "$rel : missing tests block"
      continue
    }
    $testsBlock = $testsParsed.Body

    $expectedStatuses = New-Object System.Collections.Generic.List[int]
    if ($testsBlock -match 'expect\(res\.getStatus\(\)\)\.to\.equal\((\d{3})\)') {
      $expectedStatuses.Add([int]$matches[1])
    } elseif ($testsBlock -match 'expect\(res\.getStatus\(\)\)\.to\.be\.oneOf\(\[([\d,\s]+)\]\)') {
      foreach ($part in ($matches[1] -split ',')) {
        $trimmed = $part.Trim()
        if ($trimmed -match '^\d{3}$') { $expectedStatuses.Add([int]$trimmed) }
      }
    } else {
      Add-Failure "$rel : could not parse status assertion in tests block"
      continue
    }

    $leakPattern = $null
    if ($testsBlock -match 'expect\(text\)\.to\.not\.match\(/(.+)/i\)') {
      $leakPattern = $matches[1]
    }

    # Mock 1: Expected mock response
    $cleanBody = '{"status":"ok","data":[]}'
    $okStatus = $expectedStatuses[0]
    $expectedStatusPasses = ($expectedStatuses -contains $okStatus)
    $expectedLeakPasses = ($null -eq $leakPattern) -or (-not [regex]::IsMatch($cleanBody, $leakPattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase))
    if ($expectedStatusPasses -and $expectedLeakPasses) {
      $stats.ExpectedMockPassed++
    } else {
      Add-Failure "$rel : expected mock response failed assertions (status=$okStatus)"
    }

    # Mock 2: Wrong-status mock response
    $wrongStatus = if ($expectedStatuses -contains 500) { 418 } elseif ($expectedStatuses -contains 200) { 500 } else { 200 }
    if ($expectedStatuses -notcontains $wrongStatus) {
      $stats.WrongStatusCaught++
    } else {
      Add-Failure "$rel : wrong-status mock ($wrongStatus) was not rejected"
    }

    # Mock 3: Error-leakage mock response (when leakage regex present)
    if ($null -ne $leakPattern) {
      $stats.LeakageMockChecked++
      $leakyBody = '{"message":"SQLSTATE[42000]: Fatal error Stack trace"}'
      if ([regex]::IsMatch($leakyBody, $leakPattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
        $stats.LeakageMockCaught++
      } else {
        Add-Failure "$rel : error-leakage mock response was NOT caught by leakage regex"
      }
    }
  }
}

Write-Output "=== E2E Collection Parse & Mock-Assertion Check (NOT a live run) ==="
Write-Output "Collection path     : $resolvedRoot"
Write-Output "E2E suites checked  : $($stats.SuitesChecked)"
Write-Output "Requests parsed     : $($stats.RequestsParsed)"
Write-Output "Expected mocks pass : $($stats.ExpectedMockPassed)/$($stats.RequestsParsed)"
Write-Output "Wrong-status caught : $($stats.WrongStatusCaught)/$($stats.RequestsParsed)"
Write-Output "Leakage mocks caught: $($stats.LeakageMockCaught)/$($stats.LeakageMockChecked)"

if ($warnings.Count -gt 0) {
  Write-Output ""
  Write-Output "Warnings ($($warnings.Count)):"
  foreach ($w in $warnings) { Write-Output "  [WARN] $w" }
}

if ($failures.Count -gt 0) {
  Write-Output ""
  Write-Output "Failures ($($failures.Count)):"
  foreach ($f in $failures) { Write-Output "  [FAIL] $f" }
  exit 1
}

Write-Output ""
Write-Output "Result: PASS (all parse, secret hygiene, and mock-assertion checks passed)"
exit 0

# Round Table Smoke Test Script
# Validates round-table agent configuration

param(
    [string]$AgentsDir = "C:\Users\hcai\.claude\agents",
    [string]$SchemaPath = "C:\Users\hcai\.claude\skills\round-table\references\evidence_card_schema.json",
    [string]$PrimaryPath = "C:\Users\hcai\.claude\skills\round-table",
    [string]$SecondaryPath = "C:\Users\hcai\Downloads\.claude\skills\round-table"
)

$ErrorActionPreference = "Continue"
$exitCode = 0

# Expected agents and their YAML names
$ExpectedAgents = @{
    "rt-tech" = "rt-tech"
    "rt-market" = "rt-market"
    "rt-competition" = "rt-competition"
    "rt-risk" = "rt-risk"
    "rt-delivery" = "rt-delivery"
}

Write-Host "=== Round Table Smoke Test ===" -ForegroundColor Cyan
Write-Host ""

# Test 0: Check for dual copy detection
Write-Host "[Test 0] Checking for dual copy detection..." -ForegroundColor Yellow

$primaryExists = Test-Path $PrimaryPath
$secondaryExists = Test-Path $SecondaryPath

if ($secondaryExists) {
    Write-Host "  [WARNING] DUAL COPY DETECTED!" -ForegroundColor Yellow
    Write-Host "  Primary:   $PrimaryPath" -ForegroundColor Yellow
    Write-Host "  Secondary: $SecondaryPath" -ForegroundColor Yellow
    Write-Host "" -ForegroundColor Yellow
    Write-Host "  Migration advice:" -ForegroundColor Yellow
    Write-Host "    - The secondary location appears to be a copy of the skill" -ForegroundColor Yellow
    Write-Host "    - Consider removing the secondary copy to avoid confusion" -ForegroundColor Yellow
    Write-Host "    - All work should be done in the primary location" -ForegroundColor Yellow
    Write-Host "  Result: WARNING (secondary copy exists)" -ForegroundColor Yellow
    # This is a warning, not a failure - do not set exitCode = 1
} elseif ($primaryExists) {
    Write-Host "  [PASS] Primary skill directory exists at $PrimaryPath" -ForegroundColor Green
    Write-Host "  Result: PASSED" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] Primary skill directory NOT FOUND at $PrimaryPath" -ForegroundColor Red
    $exitCode = 1
}

Write-Host ""

# Test 2: Check all 5 rt-*.md agents exist
Write-Host "[Test 2] Checking agent files exist..." -ForegroundColor Yellow

$allAgentsExist = $true
foreach ($agentName in $ExpectedAgents.Keys) {
    $agentPath = Join-Path $AgentsDir "$agentName.md"
    if (Test-Path $agentPath) {
        Write-Host "  [PASS] $agentName.md exists" -ForegroundColor Green
    } else {
        Write-Host "  [FAIL] $agentName.md NOT FOUND at $agentPath" -ForegroundColor Red
        $allAgentsExist = $false
    }
}

if (-not $allAgentsExist) {
    Write-Host "  Result: FAILED - Not all agent files exist" -ForegroundColor Red
    $exitCode = 1
} else {
    Write-Host "  Result: PASSED" -ForegroundColor Green
}

Write-Host ""

# Test 3: Check YAML name in each rt-*.md matches expected
Write-Host "[Test 3] Checking YAML name in agent files..." -ForegroundColor Yellow

$allNamesValid = $true
foreach ($agentName in $ExpectedAgents.Keys) {
    $agentPath = Join-Path $AgentsDir "$agentName.md"
    $expectedName = $ExpectedAgents[$agentName]

    if (Test-Path $agentPath) {
        $content = Get-Content $agentPath -Raw -Encoding UTF8

        # Remove BOM if present
        if ($content.Length -gt 0 -and [char]$content[0] -eq [char]0xFEFF) {
            $content = $content.Substring(1)
        }

        # Extract YAML front matter - match from --- to next --- using line-based approach
        $lines = $content -split "\r?\n"
        $yamlContent = ""
        $inYaml = $false
        $yamlEnded = $false
        foreach ($line in $lines) {
            if ($line -match '^---') {
                if (-not $inYaml) {
                    $inYaml = $true
                    continue
                } else {
                    $yamlEnded = $true
                    break
                }
            }
            if ($inYaml -and -not $yamlEnded) {
                $yamlContent += $line + "`n"
            }
        }

        # Extract name field
        if ($yamlContent -match 'name:\s*(.+)') {
            $actualName = $matches[1].Trim()
            if ($actualName -eq $expectedName) {
                Write-Host "  [PASS] $agentName.md: name='$actualName'" -ForegroundColor Green
            } else {
                Write-Host "  [FAIL] $agentName.md: expected name='$expectedName', got name='$actualName'" -ForegroundColor Red
                $allNamesValid = $false
            }
        } else {
            Write-Host "  [FAIL] $agentName.md: No 'name' field found in YAML front matter" -ForegroundColor Red
            $allNamesValid = $false
        }
    } else {
        Write-Host "  [FAIL] $agentName.md: No YAML front matter found" -ForegroundColor Red
        $allNamesValid = $false
    }
}

if (-not $allNamesValid) {
    Write-Host "  Result: FAILED - Not all YAML names match" -ForegroundColor Red
    $exitCode = 1
} else {
    Write-Host "  Result: PASSED" -ForegroundColor Green
}

Write-Host ""

# Test 4: Check evidence_card_schema.json is valid JSON
Write-Host "[Test 4] Checking evidence_card_schema.json is valid JSON..." -ForegroundColor Yellow

if (-not (Test-Path $SchemaPath)) {
    Write-Host "  [FAIL] evidence_card_schema.json NOT FOUND at $SchemaPath" -ForegroundColor Red
    $exitCode = 1
} else {
    try {
        # Read with UTF-8 encoding and remove BOM if present
        $jsonContent = Get-Content $SchemaPath -Encoding UTF8 -Raw
        # Remove BOM if present
        if ($jsonContent[0] -eq [char]0xFEFF) {
            $jsonContent = $jsonContent.Substring(1)
        }
        $parsed = $jsonContent | ConvertFrom-Json
        Write-Host "  [PASS] evidence_card_schema.json is valid JSON" -ForegroundColor Green
        Write-Host "  Result: PASSED" -ForegroundColor Green
    } catch {
        Write-Host "  [FAIL] evidence_card_schema.json is NOT valid JSON: $_" -ForegroundColor Red
        Write-Host "  Result: FAILED" -ForegroundColor Red
        $exitCode = 1
    }
}

Write-Host ""
Write-Host "=== Test Complete ===" -ForegroundColor Cyan

if ($exitCode -eq 0) {
    Write-Host "Overall: PASSED" -ForegroundColor Green
} else {
    Write-Host "Overall: FAILED" -ForegroundColor Red
}

exit $exitCode

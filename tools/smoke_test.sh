#!/bin/bash
# Round Table Smoke Test Script
# Validates round-table agent configuration (bash version for macOS/Linux)

# Default paths (POSIX style with ~)
AGENTS_DIR="${AGENTS_DIR:-$HOME/.claude/agents}"
SCHEMA_PATH="${SCHEMA_PATH:-$HOME/.claude/skills/round-table/references/evidence_card_schema.json}"
PRIMARY_PATH="${PRIMARY_PATH:-$HOME/.claude/skills/round-table}"
SECONDARY_PATH="${SECONDARY_PATH:-$HOME/Downloads/.claude/skills/round-table}"

# Expected agents (as space-separated list)
EXPECTED_AGENTS="rt-tech rt-market rt-competition rt-risk rt-delivery"

exitCode=0

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}=== Round Table Smoke Test ===${NC}"
echo ""

# Test 0: Check for dual copy detection
echo -e "${YELLOW}[Test 0] Checking for dual copy detection...${NC}"

primaryExists=false
secondaryExists=false

if [[ -d "$PRIMARY_PATH" ]]; then
    primaryExists=true
fi

if [[ -d "$SECONDARY_PATH" ]]; then
    secondaryExists=true
fi

if [[ "$secondaryExists" == true ]]; then
    echo -e "  ${YELLOW}[WARNING] DUAL COPY DETECTED!${NC}"
    echo -e "  ${YELLOW}Primary:   $PRIMARY_PATH${NC}"
    echo -e "  ${YELLOW}Secondary: $SECONDARY_PATH${NC}"
    echo ""
    echo -e "  ${YELLOW}Migration advice:${NC}"
    echo -e "    ${YELLOW}- The secondary location appears to be a copy of the skill${NC}"
    echo -e "    ${YELLOW}- Consider removing the secondary copy to avoid confusion${NC}"
    echo -e "    ${YELLOW}- All work should be done in the primary location${NC}"
    echo -e "  ${YELLOW}Result: WARNING (secondary copy exists)${NC}"
    # This is a warning, not a failure - do not set exitCode = 1
elif [[ "$primaryExists" == true ]]; then
    echo -e "  ${GREEN}[PASS] Primary skill directory exists at $PRIMARY_PATH${NC}"
    echo -e "  ${GREEN}Result: PASSED${NC}"
else
    echo -e "  ${RED}[FAIL] Primary skill directory NOT FOUND at $PRIMARY_PATH${NC}"
    exitCode=1
fi

echo ""

# Test 2: Check all 5 rt-*.md agents exist
echo -e "${YELLOW}[Test 2] Checking agent files exist...${NC}"

allAgentsExist=true
for agentName in $EXPECTED_AGENTS; do
    agentPath="$AGENTS_DIR/$agentName.md"
    if [[ -f "$agentPath" ]]; then
        echo -e "  ${GREEN}[PASS] $agentName.md exists${NC}"
    else
        echo -e "  ${RED}[FAIL] $agentName.md NOT FOUND at $agentPath${NC}"
        allAgentsExist=false
    fi
done

if [[ "$allAgentsExist" == false ]]; then
    echo -e "  ${RED}Result: FAILED - Not all agent files exist${NC}"
    exitCode=1
else
    echo -e "  ${GREEN}Result: PASSED${NC}"
fi

echo ""

# Test 3: Check YAML name in each rt-*.md matches expected
echo -e "${YELLOW}[Test 3] Checking YAML name in agent files...${NC}"

allNamesValid=true
for agentName in $EXPECTED_AGENTS; do
    agentPath="$AGENTS_DIR/$agentName.md"
    expectedName="$agentName"

    if [[ -f "$agentPath" ]]; then
        # Extract YAML front matter - find content between first --- and second ---
        # Remove BOM if present (handle UTF-8 BOM)
        content=$(cat "$agentPath" | sed '1s/^\xEF\xBB\xBF//')

        # Extract YAML between first --- and second ---
        # Use awk for cross-platform compatibility (macOS head doesn't support -n -1)
        yamlContent=$(echo "$content" | awk '/^---/ { if (!found) { found=1; next } else { exit } } found')

        # Extract name field from YAML
        actualName=$(echo "$yamlContent" | grep '^name:' | sed 's/^name:[[:space:]]*//' | tr -d '[:space:]')

        if [[ -n "$actualName" ]]; then
            if [[ "$actualName" == "$expectedName" ]]; then
                echo -e "  ${GREEN}[PASS] $agentName.md: name='$actualName'${NC}"
            else
                echo -e "  ${RED}[FAIL] $agentName.md: expected name='$expectedName', got name='$actualName'${NC}"
                allNamesValid=false
            fi
        else
            echo -e "  ${RED}[FAIL] $agentName.md: No 'name' field found in YAML front matter${NC}"
            allNamesValid=false
        fi
    else
        echo -e "  ${RED}[FAIL] $agentName.md: File not found${NC}"
        allNamesValid=false
    fi
done

if [[ "$allNamesValid" == false ]]; then
    echo -e "  ${RED}Result: FAILED - Not all YAML names match${NC}"
    exitCode=1
else
    echo -e "  ${GREEN}Result: PASSED${NC}"
fi

echo ""

# Test 4: Check evidence_card_schema.json is valid JSON
echo -e "${YELLOW}[Test 4] Checking evidence_card_schema.json is valid JSON...${NC}"

if [[ ! -f "$SCHEMA_PATH" ]]; then
    echo -e "  ${RED}[FAIL] evidence_card_schema.json NOT FOUND at $SCHEMA_PATH${NC}"
    exitCode=1
else
    # Use python3 for robust JSON validation (handles BOM and various edge cases)
    if command -v python3 &> /dev/null; then
        if python3 -c "import json; json.load(open('$SCHEMA_PATH', 'r'))" 2>/dev/null; then
            echo -e "  ${GREEN}[PASS] evidence_card_schema.json is valid JSON${NC}"
            echo -e "  ${GREEN}Result: PASSED${NC}"
        else
            echo -e "  ${RED}[FAIL] evidence_card_schema.json is NOT valid JSON${NC}"
            echo -e "  ${RED}Result: FAILED${NC}"
            exitCode=1
        fi
    elif command -v python &> /dev/null; then
        if python -c "import json; json.load(open('$SCHEMA_PATH', 'r'))" 2>/dev/null; then
            echo -e "  ${GREEN}[PASS] evidence_card_schema.json is valid JSON${NC}"
            echo -e "  ${GREEN}Result: PASSED${NC}"
        else
            echo -e "  ${RED}[FAIL] evidence_card_schema.json is NOT valid JSON${NC}"
            echo -e "  ${RED}Result: FAILED${NC}"
            exitCode=1
        fi
    else
        # Fallback to grep/sed basic check if no python available
        if grep -q '^{' "$SCHEMA_PATH" 2>/dev/null; then
            echo -e "  ${GREEN}[PASS] evidence_card_schema.json appears valid (basic check)${NC}"
            echo -e "  ${GREEN}Result: PASSED${NC}"
        else
            echo -e "  ${RED}[FAIL] evidence_card_schema.json is NOT valid JSON${NC}"
            echo -e "  ${RED}Result: FAILED${NC}"
            exitCode=1
        fi
    fi
fi

echo ""
echo -e "${CYAN}=== Test Complete ===${NC}"

if [[ $exitCode -eq 0 ]]; then
    echo -e "Overall: ${GREEN}PASSED${NC}"
else
    echo -e "Overall: ${RED}FAILED${NC}"
fi

exit $exitCode

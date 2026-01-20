#!/bin/bash
#
# run_tests.sh
# Comprehensive verification tests for roocode-agents
#
# Test Projects:
#   - test-ios-app: iOS agent installation
#   - test-android-app: Android agent installation
#   - test-multi-agent: Multiple agents installation
#
# Tests:
#   1. Validate agent configurations
#   2. Install ios-developer agent
#   3. Install android-developer agent
#   4. Install multiple agents to same project
#   5. Verify rule numbering for each agent
#   6. Remove agents
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
# Verification directory for artifacts
VERIFICATION_DIR="$PROJECT_ROOT/verification"
mkdir -p "$VERIFICATION_DIR"

TEST_IOS="$VERIFICATION_DIR/test-ios-app"
TEST_ANDROID="$VERIFICATION_DIR/test-android-app"
TEST_MULTI="$VERIFICATION_DIR/test-multi-agent"

echo "============================================"
echo "RooCode Agents Verification Tests"
echo "============================================"
echo ""
echo "Project root: $PROJECT_ROOT"
echo ""

# Colors
GREEN='\033[92m'
RED='\033[91m'
YELLOW='\033[93m'
END='\033[0m'

pass() { echo -e "${GREEN}[PASS]${END} $1"; }
fail() { echo -e "${RED}[FAIL]${END} $1"; exit 1; }
info() { echo -e "${YELLOW}[INFO]${END} $1"; }

# Cleanup function
cleanup() {
    echo ""
    info "Cleaning up test projects..."
    rm -rf "$TEST_IOS" "$TEST_ANDROID" "$TEST_MULTI" "$TEST_REMOVE" "$VERIFICATION_DIR/test-idempotency-app"
}
# trap cleanup EXIT

# Setup test projects
setup_test_projects() {
    echo ""
    echo "=== Setting up Test Projects ==="

    # 1. Setup iOS Project
    if [[ ! -d "$TEST_IOS" ]]; then
        info "Creating test-ios-app..."
        mkdir -p "$TEST_IOS/Sources"
        
        cat > "$TEST_IOS/Package.swift" << 'EOF'
// swift-tools-version:5.9
import PackageDescription
let package = Package(
    name: "TestApp",
    platforms: [.iOS(.v17)],
    products: [.library(name: "TestApp", targets: ["TestApp"])],
    targets: [.target(name: "TestApp", path: "Sources")]
)
EOF
        echo "import Foundation" > "$TEST_IOS/Sources/App.swift"
    fi

    # 2. Setup Android Project
    if [[ ! -d "$TEST_ANDROID" ]]; then
        info "Creating test-android-app..."
        mkdir -p "$TEST_ANDROID/app/src/main/kotlin/com/testapp"
        mkdir -p "$TEST_ANDROID/app/src/main/res/layout"
        
        # Root build.gradle
        cat > "$TEST_ANDROID/build.gradle.kts" << 'EOF'
plugins {
    id("com.android.application") version "8.2.0" apply false
    id("org.jetbrains.kotlin.android") version "1.9.20" apply false
}
EOF
        # settings.gradle
        cat > "$TEST_ANDROID/settings.gradle.kts" << 'EOF'
rootProject.name = "TestAndroidApp"
include(":app")
EOF
        # App build.gradle
        cat > "$TEST_ANDROID/app/build.gradle.kts" << 'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.testapp"
    compileSdk = 34
}
EOF
    fi

    # 3. Setup Multi Agent Project
    if [[ ! -d "$TEST_MULTI" ]]; then
        info "Creating test-multi-agent..."
        mkdir -p "$TEST_MULTI/Sources"
        cat > "$TEST_MULTI/Package.swift" << 'EOF'
// swift-tools-version:5.9
import PackageDescription
let package = Package(
    name: "MultiAgentApp",
    platforms: [.iOS(.v17)],
    products: [.library(name: "MultiAgentApp", targets: ["MultiAgentApp"])],
    targets: [.target(name: "MultiAgentApp", path: "Sources")]
)
EOF
    fi

    # 4. Setup Removal Test Project
    TEST_REMOVE="$VERIFICATION_DIR/test-remove-app"
    if [[ ! -d "$TEST_REMOVE" ]]; then
        info "Creating test-remove-app..."
        mkdir -p "$TEST_REMOVE/Sources"
        cat > "$TEST_REMOVE/Package.swift" << 'EOF'
// swift-tools-version:5.9
import PackageDescription
let package = Package(
    name: "RemoveTestApp",
    targets: [.target(name: "RemoveTestApp")]
)
EOF
    fi
}

# Verify test projects exist
verify_test_projects() {
    setup_test_projects
    
    echo ""
    echo "=== Verifying Test Projects ==="

    if [[ -d "$TEST_IOS" ]]; then
        pass "test-ios-app exists"
    else
        fail "test-ios-app not found"
    fi

    if [[ -d "$TEST_ANDROID" ]]; then
        pass "test-android-app exists"
    else
        fail "test-android-app not found"
    fi

    if [[ -d "$TEST_MULTI" ]]; then
        pass "test-multi-agent exists"
    else
        fail "test-multi-agent not found"
    fi
    
    if [[ -d "$TEST_REMOVE" ]]; then
        pass "test-remove-app exists"
    else
        fail "test-remove-app not found"
    fi
}

# Test 1: Validate agent configurations
test_validate() {
    echo ""
    echo "=== Test 1: Validate Agent & Skill Configurations ==="

    cd "$PROJECT_ROOT"
    
    # 1. Positive Test (Current State)
    if ./scripts/validate.sh --quiet; then
        pass "validate.sh passed on clean state"
    else
        fail "validate.sh failed on clean state"
    fi

    # 2. Negative Test (Invalid Skill)
    echo "Creating invalid skill for negative test..."
    INVALID_SKILL_DIR="$PROJECT_ROOT/shared-assets/test-invalid-skill"
    mkdir -p "$INVALID_SKILL_DIR"
    touch "$INVALID_SKILL_DIR/SKILL.md" # Empty file

    if ! ./scripts/validate.sh --quiet; then
        pass "validate.sh correctly detected invalid skill"
    else
        rm -rf "$INVALID_SKILL_DIR"
        fail "validate.sh failed to detect invalid skill"
    fi

    # Cleanup
    rm -rf "$INVALID_SKILL_DIR"
}

# Test 2: Install ios-developer agent
test_install_ios() {
    echo ""
    echo "=== Test 2: Install ios-developer Agent ==="

    cd "$PROJECT_ROOT"
    ./scripts/manage-mode.sh install ios-developer "$TEST_IOS"

    # Verify .roomodes exists
    if [[ -f "$TEST_IOS/.roomodes" ]]; then
        pass ".roomodes created"
    else
        fail ".roomodes not created"
    fi

    # Verify rules directory exists
    if [[ -d "$TEST_IOS/.roo/rules-ios-developer" ]]; then
        pass "rules directory created"
    else
        fail "rules directory not created"
    fi

    # Verify ios-developer is in .roomodes
    if grep -q "ios-developer" "$TEST_IOS/.roomodes"; then
        pass "ios-developer added to .roomodes"
    else
        fail "ios-developer not found in .roomodes"
    fi

    # Count rules
    rule_count=$(ls -1 "$TEST_IOS/.roo/rules-ios-developer"/*.md 2>/dev/null | wc -l)
    info "Total rules installed: $rule_count"
    if [[ "$rule_count" -gt 0 ]]; then
        pass "Rules installed ($rule_count files)"
    else
        fail "No rules installed"
    fi
}

# Test 3: Install android-developer agent
test_install_android() {
    echo ""
    echo "=== Test 3: Install android-developer Agent ==="

    cd "$PROJECT_ROOT"
    ./scripts/manage-mode.sh install android-developer "$TEST_ANDROID"

    # Verify .roomodes exists
    if [[ -f "$TEST_ANDROID/.roomodes" ]]; then
        pass ".roomodes created"
    else
        fail ".roomodes not created"
    fi

    # Verify rules directory exists
    if [[ -d "$TEST_ANDROID/.roo/rules-android-developer" ]]; then
        pass "rules directory created"
    else
        fail "rules directory not created"
    fi

    # Verify android-developer is in .roomodes
    if grep -q "android-developer" "$TEST_ANDROID/.roomodes"; then
        pass "android-developer added to .roomodes"
    else
        fail "android-developer not found in .roomodes"
    fi

    # Count rules
    rule_count=$(ls -1 "$TEST_ANDROID/.roo/rules-android-developer"/*.md 2>/dev/null | wc -l)
    info "Total rules installed: $rule_count"
    if [[ "$rule_count" -gt 0 ]]; then
        pass "Rules installed ($rule_count files)"
    else
        fail "No rules installed"
    fi
}

# Test 4: Install multiple agents to same project
test_install_multi() {
    echo ""
    echo "=== Test 4: Install Multiple Agents ==="

    cd "$PROJECT_ROOT"

    # Install ios-developer
    ./scripts/manage-mode.sh install ios-developer "$TEST_MULTI"
    pass "ios-developer installed"

    # Install swiftui-expert
    ./scripts/manage-mode.sh install swiftui-expert "$TEST_MULTI"
    pass "swiftui-expert installed"

    # Verify both agents in .roomodes
    if grep -q "ios-developer" "$TEST_MULTI/.roomodes"; then
        pass "ios-developer in .roomodes"
    else
        fail "ios-developer not in .roomodes"
    fi

    if grep -q "swiftui-expert" "$TEST_MULTI/.roomodes"; then
        pass "swiftui-expert in .roomodes"
    else
        fail "swiftui-expert not in .roomodes"
    fi

    # Verify both rules directories exist
    if [[ -d "$TEST_MULTI/.roo/rules-ios-developer" ]]; then
        pass "ios-developer rules directory exists"
    else
        fail "ios-developer rules directory missing"
    fi

    if [[ -d "$TEST_MULTI/.roo/rules-swiftui-expert" ]]; then
        pass "swiftui-expert rules directory exists"
    else
        fail "swiftui-expert rules directory missing"
    fi
}

# Test 5: Verify rule numbering for ios-developer
test_rule_numbering_ios() {
    echo ""
    echo "=== Test 5: Verify iOS Rule Numbering ==="

    rules_dir="$TEST_IOS/.roo/rules-ios-developer"
    agent_rules_dir="$PROJECT_ROOT/agents/ios/ios-developer/rules"

    # Get max rule number from BUILT-IN rules
    max_builtin=0
    for f in "$agent_rules_dir"/[0-9][0-9]-*.md; do
        if [[ -f "$f" ]]; then
            num=$(basename "$f" | sed 's/^\([0-9]*\).*/\1/')
            if [[ "$num" -gt "$max_builtin" ]]; then
                max_builtin=$num
            fi
        fi
    done

    info "Max built-in rule: $max_builtin"

    if [[ "$max_builtin" -eq 0 ]]; then
        fail "No built-in rules found"
    fi

    # Check that imported rules exist and start after max_builtin
    imported_count=0
    for f in "$rules_dir"/*-*.md; do
        if [[ -f "$f" ]]; then
            basename_file=$(basename "$f")
            is_imported=true
            for builtin in "$agent_rules_dir"/[0-9][0-9]-*.md; do
                if [[ -f "$builtin" ]]; then
                    if [[ "$(basename "$builtin")" == "$basename_file" ]]; then
                        is_imported=false
                        break
                    fi
                fi
            done

            if [[ "$is_imported" == true ]]; then
                ((imported_count++))
                num=$(echo "$basename_file" | sed 's/^\([0-9]*\)-.*/\1/')
                if [[ "$num" -le "$max_builtin" ]]; then
                    fail "Imported rule $basename_file has number $num <= max_builtin $max_builtin"
                fi
            fi
        fi
    done

    if [[ "$imported_count" -gt 0 ]]; then
        pass "iOS: All $imported_count imported rules start after max built-in ($max_builtin)"
    else
        fail "iOS: No imported rules found"
    fi
}

# Test 6: Verify rule numbering for android-developer
test_rule_numbering_android() {
    echo ""
    echo "=== Test 6: Verify Android Rule Numbering ==="

    rules_dir="$TEST_ANDROID/.roo/rules-android-developer"
    agent_rules_dir="$PROJECT_ROOT/agents/android/android-developer/rules"

    # Get max rule number from BUILT-IN rules
    max_builtin=0
    for f in "$agent_rules_dir"/[0-9][0-9]-*.md; do
        if [[ -f "$f" ]]; then
            num=$(basename "$f" | sed 's/^\([0-9]*\).*/\1/')
            if [[ "$num" -gt "$max_builtin" ]]; then
                max_builtin=$num
            fi
        fi
    done

    info "Max built-in rule: $max_builtin"

    if [[ "$max_builtin" -eq 0 ]]; then
        fail "No built-in rules found"
    fi

    # Check that imported rules exist and start after max_builtin
    imported_count=0
    for f in "$rules_dir"/*-*.md; do
        if [[ -f "$f" ]]; then
            basename_file=$(basename "$f")
            is_imported=true
            for builtin in "$agent_rules_dir"/[0-9][0-9]-*.md; do
                if [[ -f "$builtin" ]]; then
                    if [[ "$(basename "$builtin")" == "$basename_file" ]]; then
                        is_imported=false
                        break
                    fi
                fi
            done

            if [[ "$is_imported" == true ]]; then
                ((imported_count++))
                num=$(echo "$basename_file" | sed 's/^\([0-9]*\)-.*/\1/')
                if [[ "$num" -le "$max_builtin" ]]; then
                    fail "Imported rule $basename_file has number $num <= max_builtin $max_builtin"
                fi
            fi
        fi
    done

    if [[ "$imported_count" -gt 0 ]]; then
        pass "Android: All $imported_count imported rules start after max built-in ($max_builtin)"
    else
        fail "Android: No imported rules found"
    fi
}

# Test 7: Test Removal Logic (Using dedicated project)
test_removal_logic() {
    echo ""
    echo "=== Test 7: Test Removal Logic (test-remove-app) ==="
    
    local TEST_REMOVE="$VERIFICATION_DIR/test-remove-app"
    cd "$PROJECT_ROOT"

    # Install first
    info "Installing ios-developer for removal test..."
    ./scripts/manage-mode.sh install ios-developer "$TEST_REMOVE"
    
    if ! grep -q "ios-developer" "$TEST_REMOVE/.roomodes"; then
        fail "Setup failed: ios-developer not installed in test-remove-app"
    fi

    # Remove
    info "Removing ios-developer..."
    ./scripts/manage-mode.sh remove ios-developer "$TEST_REMOVE"

    # Verify removal from .roomodes
    if grep -q "ios-developer" "$TEST_REMOVE/.roomodes"; then
        fail "ios-developer still in .roomodes"
    else
        pass "ios-developer removed from .roomodes"
    fi

    # Verify rules directory removed
    if [[ -d "$TEST_REMOVE/.roo/rules-ios-developer" ]]; then
        fail "rules directory still exists"
    else
        pass "rules directory removed"
    fi
}

# Test 8: Test Idempotency (Install same agent twice)
test_idempotency() {
    echo ""
    echo "=== Test 8: Test Idempotency (test-idempotency-app) ==="
    
    local TEST_IDEMPOTENCY="$VERIFICATION_DIR/test-idempotency-app"
    cd "$PROJECT_ROOT"

    # Setup
    if [[ ! -d "$TEST_IDEMPOTENCY" ]]; then
        info "Creating test-idempotency-app..."
        mkdir -p "$TEST_IDEMPOTENCY/Sources"
        cat > "$TEST_IDEMPOTENCY/Package.swift" << 'EOF'
// swift-tools-version:5.9
import PackageDescription
let package = Package(name: "IdemApp", targets: [.target(name: "IdemApp")])
EOF
    fi

    # Install First Time
    info "Installing ios-developer (Round 1)..."
    ./scripts/manage-mode.sh install ios-developer "$TEST_IDEMPOTENCY"
    
    # Check .roomodes line count
    lines_round_1=$(wc -l < "$TEST_IDEMPOTENCY/.roomodes")
    
    # Install Second Time
    info "Installing ios-developer (Round 2)..."
    ./scripts/manage-mode.sh install ios-developer "$TEST_IDEMPOTENCY"
    
    # Check .roomodes line count again
    lines_round_2=$(wc -l < "$TEST_IDEMPOTENCY/.roomodes")
    
    if [[ "$lines_round_1" -eq "$lines_round_2" ]]; then
        pass ".roomodes length unchanged after re-install ($lines_round_1 lines)"
    else
        fail ".roomodes changed length! Round 1: $lines_round_1, Round 2: $lines_round_2"
    fi

    # Verify no duplicate entries in .roomodes
    count=$(grep -c "slug: ios-developer" "$TEST_IDEMPOTENCY/.roomodes" || true)
    if [[ "$count" -eq 1 ]]; then
        pass "Single entry for ios-developer found"
    else
        fail "Found $count entries for ios-developer (expected 1)"
    fi
}

# Run all tests
verify_test_projects
test_validate
test_install_ios
test_install_android
test_install_multi
test_rule_numbering_ios
test_rule_numbering_android
test_removal_logic
test_idempotency
# test_remove_ios      <-- Disabled to preserve artifacts
# test_remove_android  <-- Disabled to preserve artifacts
# test_remove_multi    <-- Disabled to preserve artifacts

echo ""
echo "============================================"
echo -e "${GREEN}All tests passed!${END}"
echo "============================================"

echo ""
read -p "Tests completed. Do you want to delete the test projects? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cleanup
else
    echo ""
    info "Test projects preserved for review:"
    echo "  - $TEST_IOS (Contains ios-developer)"
    echo "  - $TEST_ANDROID (Contains android-developer)"
    echo "  - $TEST_MULTI (Contains ios-developer + swiftui-expert)"
    echo ""
    echo "Run 'rm -rf verification/test-*-app' manually when done."
fi

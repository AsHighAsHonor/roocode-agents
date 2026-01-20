# Verification Test Suite

Comprehensive test suite to ensure `roocode-agents` scripts work correctly across iOS and Android platforms.

## Overview

The `verification/` directory contains:
- `run_tests.sh`: Main test script
- `test-ios-app/`: (Generated) Temporary iOS test project
- `test-android-app/`: (Generated) Temporary Android test project
- `test-multi-agent/`: (Generated) Temporary Multi-agent test project

## Tests Covered

1. **Validation**: Checks `validate.sh` against all agents.
2. **iOS Installation**: Installs `ios-developer` agent and verifies files.
3. **Android Installation**: Installs `android-developer` agent and verifies files.
4. **Multi-Agent**: Installs multiple agents (`ios-developer` + `swiftui-expert`) to the same project.
5. **Rule Numbering**:
   - Verifies imported rules start **after** built-in rules.
   - Example: If built-in max is `05`, imported rules start at `06`.
6. **Removal**: Verifies agents are cleanly removed from `.roomodes` and rule directories.

## Running Tests

```bash
cd verification
./run_tests.sh
```

## Cleanup

The test script automatically cleans up generated test projects (`test-*-app`) upon exit (success or failure).

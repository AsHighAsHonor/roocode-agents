---
name: ios-project-setup
description: Initializing the iOS development environment, installing dependencies (CocoaPods, SwiftLint), and running pod install.
---
# iOS Environment Setup Procedure

When the user asks to "setup the project" or "initialize the environment":

1. **Prerequisite Check**: 
   - Check if `brew` is installed.
   - Check if `cocoapods` and `swiftlint` are installed via `brew list` or `which`.
2. **Execution**:
   - Run the local setup script (e.g., `./scripts/setup.sh`) if it exists.
   - If no script exists, execute:
     ```bash
     brew install swiftlint cocoapods
     pod install
     ```
3. **Verification**:
   - Confirm that the `.xcworkspace` has been generated.
   - Run `swiftlint` once to ensure the configuration is valid.

## Error Handling
- If `pod install` fails due to architecture issues on Apple Silicon, suggest `arch -x86_64 pod install`.
- If Ruby version mismatches occur, check for `.ruby-version` files.

# Environment Maintenance Rules
- [cite_start]**Dependency Awareness**: If you detect changes to `Podfile`, `Podfile.lock`, or `project.yml` after a file read or a git operation, proactively ask the user: "I noticed dependency changes. Should I run the project setup skill?" [cite: 453]
- **Tooling**: Always ensure `SwiftLint` is running in the background via terminal commands if the user is about to commit code.

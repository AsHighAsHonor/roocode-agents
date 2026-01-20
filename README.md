# RooCode Agents

Modular RooCode agents (modes) for mobile development.

## Overview

This project provides specialized RooCode agents that can be installed into target iOS/Android projects. Each agent includes:

- **config.yaml**: Agent configuration (slug, name, description, roleDefinition, groups)
- **rules/**: Mode-specific rules (01-.md files)
- **dependencies.txt**: Shared assets to import (rules and skills)

## Architecture

```
agents/
  ios/
    ios-developer/
      config.yaml
      rules/
        01-core-expertise.md
        02-architecture.md
        ...
      dependencies.txt
    swiftui-expert/
      ...
  android/
    android-developer/
      ...
shared-assets/
  swift-fundamentals/
    SKILL.md
  swiftui-patterns/
    SKILL.md
scripts/
  manage-mode.sh    # Main entry point: Install/remove agents
  validate.sh       # Validate agent configurations
  helpers/
    update_roomodes.rb   # Internal helper for YAML manipulation
```

## Scripts

### manage-mode.sh

The primary script to install or remove an agent into a target project.

```bash
./scripts/manage-mode.sh <install|remove> <agent-slug> <target-path>
```

**Examples:**

```bash
# Install iOS Developer agent
./scripts/manage-mode.sh install ios-developer /path/to/my-ios-app

# Remove iOS Developer agent
./scripts/manage-mode.sh remove ios-developer /path/to/my-ios-app
```

**What gets installed:**

- `.roomodes`: Updated with agent config (idempotent - safe to re-run).
- `.roo/rules-<slug>/`: Rules folder populated with:
  - Built-in rules (from `agents/<slug>/rules/`)
  - Imported rules (from `shared-assets/`, numbered after built-in rules).
- `.roo/skills/`: Shared skills from dependencies（from `shared-assets/`）.

### validate.sh

Validate agent configurations for correctness.

```bash
./scripts/validate.sh [--quiet]
```

**Validation checks:**

- **Agents (`agents/`)**:
  - Required fields: `slug`, `name`, `description`, `roleDefinition`, `groups`.
  - Directory structure matches slug.
- **Skills (`shared-assets/`)**:
  - Presence of `SKILL.md`.
  - Valid YAML frontmatter with `name` and `description`.
  - Name matches directory.

### regression_tests.sh

Run the full verification suite to ensure agents, skills, and scripts are working correctly.

```bash
./scripts/regression_tests.sh
```

**Tests:**
- Validation checks
- Installation (iOS/Android/Multi)
- Rule numbering logic
- Idempotency (re-install safety)
- Removal logic

## Adding a New Agent

1. **Create Directory**: `agents/<platform>/<agent-slug>/`

2. **Define Identity** (`config.yaml`):
```yaml
slug: <agent-slug>
name: "Agent Name"
description: Brief description
roleDefinition: You are an expert...
groups:
  - read
  - edit
  - browser
  - command
whenToUse: |
  Use this agent when...
```

3. **Define Context** (`rules/`):
   - Add Markdown files: `01-<name>.md`, `02-<name>.md`, etc.
   - Numbering determines load order.

4. **Map Dependencies** (`dependencies.txt`):
   - Import shared knowledge from `shared-assets/`.
   - Format: `<type>:<slug>`
```text
rule:swift-fundamentals
rule:swiftui-patterns
skill:ios-project-setup
```

## Rule Numbering Logic

- **Built-in rules**: Preserved as-is (e.g., `01-core.md`, `05-arch.md`).
- **Imported rules**: Automatically numbered starting **after** the highest built-in rule number.
  - *Example*: If built-in rules go up to `05`, imported rules will start at `6` (`6-swift-fundamentals.md`, etc.).

## Dependencies

- **macOS**: Uses native **Ruby** and **Bash**. No Python or external package managers required.
- **Ruby**: Used for robust YAML parsing (pre-installed on macOS).

## Shared Assets (`shared-assets/`)

Reusable knowledge base. Can be imported as:

- **Rule** (`rule:slug`): "Always On" context. Content is stripped of frontmatter and copied to rules directory.
- **Skill** (`skill:slug`): "On Demand" tool. Copied to `.roo/skills/` for the agent to use when needed.

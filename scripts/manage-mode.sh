#!/bin/bash
#
# manage-mode.sh
# Installs or removes RooCode agents (modes) into target projects
#
# Usage: ./scripts/manage-mode.sh <install|remove> <mode-slug> <target-project-path>
#
# Actions:
#   install    Install agent to target project
#   remove     Remove agent from target project
#
# Arguments:
#   mode-slug          Agent identifier (e.g., ios-developer)
#   target-project-path    Path to target project directory
#
# What gets installed:
#   - .roomodes: Updated with agent config
#   - .roo/rules-<slug>/: Mode-specific rules (90+.md files)
#   - .roo/skills/: Shared skills from dependencies.txt
#
# Dependencies:
#   - Ruby (macOS pre-installed)
#   - helpers/update_roomodes.rb
#
# Example:
#   ./scripts/manage-mode.sh install ios-developer /path/to/my-ios-app
#   ./scripts/manage-mode.sh remove ios-developer /path/to/my-ios-app
#

set -e

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
AGENTS_DIR="$PROJECT_ROOT/agents"
SKILLS_DIR="$PROJECT_ROOT/shared-assets"
HELPER_SCRIPT="$SCRIPT_DIR/helpers/update_roomodes.rb"

# Find Ruby (pre-installed on macOS)
if command -v ruby >/dev/null 2>&1; then
    RUBY="$(command -v ruby)"
else
    echo "Error: Ruby not found (macOS should have Ruby pre-installed)"
    exit 1
fi

# Arguments
ACTION=$1
SLUG=$2
TARGET_PATH=$3

# Validation
if [[ -z "$ACTION" || -z "$SLUG" || -z "$TARGET_PATH" ]]; then
    echo "Usage: $0 <install|remove> <mode-slug> <target-project-path>"
    exit 1
fi

# Normalize Target Path
if [[ "$TARGET_PATH" == ~* ]]; then
    TARGET_PATH="${TARGET_PATH/#\~/$HOME}"
fi

# Ensure Target Directory Exists
if [[ ! -d "$TARGET_PATH" ]]; then
    echo "Error: Target directory does not exist: $TARGET_PATH"
    exit 1
fi

TARGET_ROOMODES="$TARGET_PATH/.roomodes"
TARGET_ROO_DIR="$TARGET_PATH/.roo"

# --- Install Action ---
if [[ "$ACTION" == "install" ]]; then
    # Dynamic Agent Lookup
    # Search for directory matching SLUG inside AGENTS_DIR
    SOURCE_AGENT_DIR=$(find "$AGENTS_DIR" -type d -name "$SLUG" -print -quit)
    
    if [[ -z "$SOURCE_AGENT_DIR" ]]; then
        echo "Error: Agent '$SLUG' not found in registry ($AGENTS_DIR)."
        exit 1
    fi
    
    CONFIG_FILE="$SOURCE_AGENT_DIR/config.yaml"
    
    echo "Installing Agent: $SLUG into $TARGET_PATH..."
    
    # 1. Update .roomodes
    echo "  -> Updating .roomodes..."
    "$RUBY" "$HELPER_SCRIPT" "install" "$TARGET_ROOMODES" "$CONFIG_FILE"
    
    # 2. Install Rules (Mode Specific)
    echo "  -> Installing Rules..."
    TARGET_RULES_DIR="$TARGET_ROO_DIR/rules-$SLUG"
    mkdir -p "$TARGET_RULES_DIR"
    
    # Copy all markdown files from rules/
    cp "$SOURCE_AGENT_DIR/rules/"*.md "$TARGET_RULES_DIR/"
    
    # 3. Process Dependencies
    DEP_FILE="$SOURCE_AGENT_DIR/dependencies.txt"
    if [[ -f "$DEP_FILE" ]]; then
        echo "  -> Processing dependencies..."
        mkdir -p "$TARGET_ROO_DIR/skills"

        max_rule=0
        for rule_file in "$SOURCE_AGENT_DIR/rules/"*.md; do
            if [[ -f "$rule_file" ]]; then
                rule_num=$(basename "$rule_file" | sed 's/^\([0-9]*\).*/\1/')
                if [[ -n "$rule_num" && "$rule_num" =~ ^[0-9]+$ && "$rule_num" -gt "$max_rule" ]]; then
                    max_rule=$rule_num
                fi
            fi
        done
        rule_index=$((max_rule + 1))

        while IFS= read -r line || [[ -n "$line" ]]; do
            # Skip empty lines
            [[ -z "$line" ]] && continue
            
            # Parse type:slug
            if [[ "$line" == *":"* ]]; then
                type="${line%%:*}"
                skill_slug="${line#*:}"
            else
                # Default to skill if no type specified (backward compatibility)
                type="skill"
                skill_slug="$line"
            fi
            
            SOURCE_SKILL="$SKILLS_DIR/$skill_slug"
            
            if [[ ! -d "$SOURCE_SKILL" ]]; then
                echo "     ! Warning: Dependency '$skill_slug' not found in registry."
                continue
            fi
            
            if [[ "$type" == "rule" ]]; then
                # Import as Rule (Always On)
                # Copy content of SKILL.md to rules dir, stripping frontmatter
                SKILL_FILE="$SOURCE_SKILL/SKILL.md"
                if [[ -f "$SKILL_FILE" ]]; then
                    TARGET_RULE_FILE="$TARGET_RULES_DIR/${rule_index}-$skill_slug.md"
                    # Ruby one-liner to strip frontmatter (content between first two ---)
                    "$RUBY" -e '
                        content = File.read(ARGV[0])
                        if content =~ /^---\s*\n.*?\n---\s*\n(.*)/m
                            puts $1
                        else
                            puts content
                        end
                    ' "$SKILL_FILE" > "$TARGET_RULE_FILE"
                    ((rule_index++))
                fi
                
            elif [[ "$type" == "skill" ]]; then
                # Import as Skill (On Demand)
                TARGET_SKILL_DIR="$TARGET_ROO_DIR/skills/$skill_slug"
                rm -rf "$TARGET_SKILL_DIR"
                mkdir -p "$TARGET_SKILL_DIR"
                cp -R "$SOURCE_SKILL/"* "$TARGET_SKILL_DIR/"
                # echo "     + Skill: $skill_slug"
            fi
            
        done < "$DEP_FILE"
    fi
    
    echo "✓ Installation Complete!"

# --- Remove Action ---
elif [[ "$ACTION" == "remove" ]]; then
    echo "Removing Agent: $SLUG from $TARGET_PATH..."
    
    # 1. Update .roomodes
    echo "  -> Removing from .roomodes..."
    "$RUBY" "$HELPER_SCRIPT" "remove" "$TARGET_ROOMODES" "$SLUG"
    
    # 2. Remove Rules Directory
    TARGET_RULES_DIR="$TARGET_ROO_DIR/rules-$SLUG"
    if [[ -d "$TARGET_RULES_DIR" ]]; then
        echo "  -> Deleting rules directory..."
        rm -rf "$TARGET_RULES_DIR"
    fi
    
    # 3. Skills?
    # Conservative strategy: Do NOT remove skills.
    echo "  -> Note: Skills in .roo/skills/ were NOT removed (conservative strategy)."
    
    echo "✓ Removal Complete!"

else
    echo "Error: Unknown action '$ACTION'"
    exit 1
fi

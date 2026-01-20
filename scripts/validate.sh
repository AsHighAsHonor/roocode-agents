#!/bin/bash
#
# validate.sh
# Validates RooCode agent config.yaml files for correctness
#
# Usage: ./scripts/validate.sh [--all] [--quiet]
#
# Options:
#   --all      Validate all agents (default behavior)
#   --quiet    Suppress output, only return exit code
#
# Validation checks:
#   - File exists at agents/*/*/config.yaml
#   - Required fields: slug, name, description, roleDefinition, groups
#   - Slug matches parent directory name
#
# Exit codes:
#   0 - All validations passed
#   1 - Errors found
#
# Dependencies:
#   - Ruby (macOS pre-installed)
#
# Example:
#   ./scripts/validate.sh --all
#

# Find Ruby (pre-installed on macOS)
if command -v ruby >/dev/null 2>&1; then
    RUBY="$(command -v ruby)"
else
    echo "Error: Ruby not found (macOS should have Ruby pre-installed)"
    exit 1
fi

# Project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
AGENTS_DIR="$PROJECT_DIR/agents"

# Counters
VALID_COUNT=0
INVALID_COUNT=0

# Parse arguments
VALIDATE_ALL=false
QUIET=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --all) VALIDATE_ALL=true; shift ;;
        --quiet) QUIET=true; shift ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

[[ "$VALIDATE_ALL" == false ]] && VALIDATE_ALL=true

if [[ "$VALIDATE_ALL" == true ]]; then
    [[ "$QUIET" == false ]] && echo "" && echo "=== Validating Agents ==="

    [[ ! -d "$AGENTS_DIR" ]] && { echo "Error: Agents directory not found: $AGENTS_DIR"; exit 1; }

    # Find all config.yaml files recursively
    while IFS= read -r file; do
        [[ ! -f "$file" ]] && continue

        slug=$("$RUBY" -r yaml -e "
file = '$file'
begin
  data = YAML.load_file(file)
  if data && data['slug'] && data['name'] && data['description'] && data['roleDefinition'] && data['groups']
    puts data['slug']
    exit(0)
  end
  puts ''
rescue
  puts ''
end
" 2>/dev/null)

        # Infer expected slug from parent directory name
        dir_name=$(basename "$(dirname "$file")")
        
        if [[ -n "$slug" ]]; then
            if [[ "$slug" == "$dir_name" ]]; then
                VALID_COUNT=$((VALID_COUNT + 1))
                [[ "$QUIET" == false ]] && echo "[OK] $slug"
            else
                INVALID_COUNT=$((INVALID_COUNT + 1))
                echo "[ERROR] $dir_name: Mismatch (Slug: $slug != Dir: $dir_name)"
            fi
        else
            INVALID_COUNT=$((INVALID_COUNT + 1))
            echo "[ERROR] $dir_name: Invalid config.yaml"
        fi
    done < <(find "$AGENTS_DIR" -name "config.yaml")

    [[ "$QUIET" == false ]] && echo "Agents: $VALID_COUNT valid, $INVALID_COUNT errors"

    # --- Validate Skills ---
    [[ "$QUIET" == false ]] && echo "" && echo "=== Validating Skills (Shared Assets) ==="
    SKILLS_DIR="$PROJECT_DIR/shared-assets"
    
    if [[ ! -d "$SKILLS_DIR" ]]; then
        echo "Error: Shared assets directory not found: $SKILLS_DIR"
        exit 1
    fi

    while IFS= read -r skill_dir; do
        [[ ! -d "$skill_dir" ]] && continue
        
        skill_name=$(basename "$skill_dir")
        skill_file="$skill_dir/SKILL.md"
        
        if [[ ! -f "$skill_file" ]]; then
            INVALID_COUNT=$((INVALID_COUNT + 1))
            echo "[ERROR] $skill_name: Missing SKILL.md"
            continue
        fi

        # Parse YAML frontmatter using Ruby
        result=$("$RUBY" -r yaml -e "
file = '$skill_file'
begin
  content = File.read(file)
  if content =~ /^---\s*\n(.*?)\n---\s*\n/m
    frontmatter = \$1
    data = YAML.load(frontmatter)
    if data && data['name'] && data['description']
      puts data['name']
      exit(0)
    else
      exit(1)
    end
  else
    exit(1)
  end
rescue
  exit(1)
end
" 2>/dev/null)
        
        if [[ $? -eq 0 && -n "$result" ]]; then
            # Verify name matches directory
            # Note: We relax this slightly if needed, but strict is better
            if [[ "$result" == "$skill_name" ]]; then
                VALID_COUNT=$((VALID_COUNT + 1))
                [[ "$QUIET" == false ]] && echo "[OK] $skill_name"
            else
                INVALID_COUNT=$((INVALID_COUNT + 1))
                echo "[ERROR] $skill_name: Mismatch (Name: $result != Dir: $skill_name)"
            fi
        else
            INVALID_COUNT=$((INVALID_COUNT + 1))
            echo "[ERROR] $skill_name: Invalid SKILL.md (Missing frontmatter or required fields)"
        fi

    done < <(find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d)
fi

[[ "$QUIET" == false ]] && echo ""

if [[ $INVALID_COUNT -eq 0 ]]; then
    [[ "$QUIET" == false ]] && echo "All validations passed!"
    exit 0
else
    [[ "$QUIET" == false ]] && echo "Errors found, please fix."
    exit 1
fi

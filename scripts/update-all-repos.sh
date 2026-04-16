#!/bin/bash

# Golden Chaos - Update All Repositories Script
# Updates all repositories with the latest Golden Chaos configuration

set -e

GOLDEN_CHAOS_DIR="$(dirname "$0")/.."
REPOS_DIR="$(dirname "$GOLDEN_CHAOS_DIR")"

echo "🌟 Updating all repositories with Golden Chaos configuration..."
echo "Source: $GOLDEN_CHAOS_DIR"
echo "Target: $REPOS_DIR"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Production repositories (full skill set)
PRODUCTION_REPOS=(
    "Pacific.Agentic.Api"
    "Pacific.Agentic.Web"
    "Pacific.Pay"
    "Pacific.Leave"
    "Pacific.ForeignSystemConnector"
    "Sampling_Regime"
)

# Application repositories (demo/analysis focused)
APPLICATION_REPOS=(
    "sunpork-feed-predictor"
    "charity-processing-system"
    "government-document-disposal-pipeline"
    "maritime-nz-rules-engine"
    "cyber-agent"
)

# Development repositories (basic skills)
DEVELOPMENT_REPOS=(
    "alliance-processing"
    "Maritime-html-project-resolution"
    "charity-processing-system-v2"
    "pourpoise"
)

update_repo() {
    local repo_name="$1"
    local repo_type="$2"
    local repo_path="$REPOS_DIR/$repo_name"
    
    if [ ! -d "$repo_path" ]; then
        echo "⚠️  Skipping $repo_name (directory not found)"
        return
    fi
    
    echo -e "${BLUE}📁 Updating $repo_name ($repo_type)${NC}"
    
    # Update .cursorrules
    cp "$GOLDEN_CHAOS_DIR/cursorrules/golden-ratio-theory.cursorrules" "$repo_path/.cursorrules"
    echo "  ✅ Updated .cursorrules"
    
    # Update .cursor/rules/
    mkdir -p "$repo_path/.cursor/rules"
    cp "$GOLDEN_CHAOS_DIR/cursor-rules"/*.mdc "$repo_path/.cursor/rules/"
    cp "$GOLDEN_CHAOS_DIR/user-rules/golden-chaos-agent-rules.md" "$repo_path/.cursor/rules/"
    echo "  ✅ Updated .cursor/rules/"
    
    # Update skills based on repo type
    mkdir -p "$repo_path/.cursor/skills"
    
    case "$repo_type" in
        "production")
            # Full skill set for production repos
            cp "$GOLDEN_CHAOS_DIR/agent-skills/systematic-debugging.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/test-driven-development.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/comprehensive-code-review.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/security-by-design.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/performance-optimization.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/decision-architecture.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/observability-engineering.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/regulatory-compliance.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/api-design-patterns.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/configuration-management.md" "$repo_path/.cursor/skills/"
            
            # Pacific-specific architecture for Pacific repos
            if [[ "$repo_name" == Pacific.* ]]; then
                cp "$GOLDEN_CHAOS_DIR/agent-skills/pacific-agentic-architecture.md" "$repo_path/.cursor/skills/"
            fi
            
            echo "  ✅ Added production skill set (11 skills)"
            ;;
            
        "application")
            # Application development skills
            cp "$GOLDEN_CHAOS_DIR/agent-skills/systematic-debugging.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/test-driven-development.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/customer-facing-prototypes.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/research-integration.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/mathematical-modeling.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/data-pipeline-design.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/technical-documentation.md" "$repo_path/.cursor/skills/"
            
            echo "  ✅ Added application skill set (7 skills)"
            ;;
            
        "development")
            # Basic development skills
            cp "$GOLDEN_CHAOS_DIR/agent-skills/systematic-debugging.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/test-driven-development.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/repository-management.md" "$repo_path/.cursor/skills/"
            cp "$GOLDEN_CHAOS_DIR/agent-skills/technical-documentation.md" "$repo_path/.cursor/skills/"
            
            echo "  ✅ Added development skill set (4 skills)"
            ;;
    esac
    
    echo ""
}

# Update production repositories
echo -e "${GREEN}🏭 Updating Production Repositories${NC}"
for repo in "${PRODUCTION_REPOS[@]}"; do
    update_repo "$repo" "production"
done

# Update application repositories  
echo -e "${GREEN}📱 Updating Application Repositories${NC}"
for repo in "${APPLICATION_REPOS[@]}"; do
    update_repo "$repo" "application"
done

# Update development repositories
echo -e "${GREEN}🔨 Updating Development Repositories${NC}"
for repo in "${DEVELOPMENT_REPOS[@]}"; do
    update_repo "$repo" "development"
done

echo -e "${GREEN}✅ All repositories updated with Golden Chaos configuration!${NC}"
echo ""
echo "Summary:"
echo "- Production repos: ${#PRODUCTION_REPOS[@]} (full skill set + Pacific architecture)"
echo "- Application repos: ${#APPLICATION_REPOS[@]} (demo/analysis focused skills)"
echo "- Development repos: ${#DEVELOPMENT_REPOS[@]} (basic development skills)"
echo ""
echo "Each repository now has:"
echo "  📋 Golden Ratio theory (.cursorrules)"
echo "  ⚙️  Cursor rules (.cursor/rules/)"
echo "  🎯 Foundational skills (.cursor/skills/)"
echo ""
echo "Agents working in any repository will now operate at k ≈ 0.618 with"
echo "systematic approaches to debugging, testing, and development!"
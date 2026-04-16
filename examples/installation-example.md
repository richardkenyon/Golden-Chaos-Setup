# Installation Example

## Quick Setup for Global Configuration

```bash
# Navigate to Golden Chaos repository
cd Golden-Chaos

# Install core rules globally
cp cursorrules/golden-ratio-theory.cursorrules ~/.cursorrules

# Install user rules
mkdir -p ~/.cursor/rules
cp user-rules/golden-chaos-agent-rules.md ~/.cursor/rules/

# Install skills
mkdir -p ~/.cursor/skills
cp agent-skills/*.md ~/.cursor/skills/
cp cursor-skills/*.md ~/.cursor/skills/
```

## Project-Specific Setup

```bash
# For a specific project
cd /path/to/your/project

# Copy core theory
cp /path/to/Golden-Chaos/cursorrules/golden-ratio-theory.cursorrules ./.cursorrules

# Copy project rules
mkdir -p .cursor/rules
cp /path/to/Golden-Chaos/cursor-rules/*.mdc .cursor/rules/

# Copy skills
mkdir -p .cursor/skills  
cp /path/to/Golden-Chaos/agent-skills/*.md .cursor/skills/
```

## Verification

After installation, verify agents exhibit Golden Chaos behavior:

1. **Operating Point**: Should target k ≈ 0.618 (62% exploration, 38% structure)
2. **Workflow**: Follows Align → Explore → Converge → Stabilize pattern  
3. **Self-Correction**: Adjusts when k goes outside (0.382, 0.809) range
4. **Loop Prevention**: Never repeats failed approaches
5. **Context Management**: Maintains FIFO working set (Now/Goal/Constraints/Assumptions/Next)

## Expected Agent Behavior Changes

**Before Golden Chaos:**
- May oscillate between over-rigid and chaotic
- Can get stuck in loops or thrash between approaches
- Inconsistent depth of exploration vs execution

**After Golden Chaos:**  
- Stable 62/38 chaos/order balance
- Systematic approach to debugging and development
- Self-correcting when behavior drifts from optimal range
- Consistent quality through TDD and systematic processes
---
name: create-skill
description: Guides users through creating effective Agent Skills for Cursor. Use when you want to create, write, or author a new skill, or asks about skill structure, best practices, or SKILL.md format.
---

# Creating Skills in Cursor

This skill guides you through creating effective Agent Skills for Cursor. Skills are markdown files that teach the agent how to perform specific tasks: reviewing PRs using team standards, generating commit messages in a preferred format, querying database schemas, or any specialized workflow.

## Before You Begin: Gather Requirements

Before creating a skill, gather essential information from the user about:

1. **Purpose and scope**: What specific task or workflow should this skill help with?
2. **Target location**: Should this be a personal skill (~/.cursor/skills/) or project skill (.cursor/skills/)?
3. **Trigger scenarios**: When should the agent automatically apply this skill?
4. **Key domain knowledge**: What specialized information does the agent need that it wouldn't already know?
5. **Output format preferences**: Are there specific templates, formats, or styles required?
6. **Existing patterns**: Are there existing examples or conventions to follow?

## Skill Structure

Every skill is a markdown file with this structure:

```markdown
---
name: skill-name
description: When and why to use this skill (shown in skill picker)
---

# Skill Title

## Overview
Brief description of what this skill does and when to use it.

## When to Use
Clear triggers for when this skill should be applied.

## Process/Steps
Detailed instructions for the agent to follow.

## Examples
Concrete examples showing expected inputs/outputs.

## Quality Standards
Criteria for evaluating successful completion.
```

## Writing Effective Skills

### 1. Clear Trigger Conditions
Be specific about when the skill should be used:

**Good:**
```markdown
Use when the user asks to review a pull request, or when you need to provide code review feedback following team standards.
```

**Avoid:**
```markdown
Use for code review.
```

### 2. Actionable Instructions
Provide step-by-step instructions the agent can follow:

**Good:**
```markdown
1. Read the PR diff and identify all changed files
2. Check each change against the coding standards checklist
3. Generate feedback in the team's standard format
```

**Avoid:**
```markdown
Review the code and provide feedback.
```

### 3. Include Examples
Show concrete examples of inputs and expected outputs:

```markdown
## Example Review Comment

**Issue**: Function lacks error handling
**Code**: `function parseConfig(json) { return JSON.parse(json); }`
**Feedback**: "Add try-catch around JSON.parse() to handle malformed input gracefully."
```

### 4. Quality Standards
Define what success looks like:

```markdown
## Quality Standards
- All security issues identified and explained
- Feedback is constructive and actionable
- Comments reference specific line numbers when applicable
- Suggestions include code examples where helpful
```

## Best Practices

### Domain-Specific Knowledge
Include information the agent wouldn't know:
- Team coding standards
- Company-specific processes
- Domain terminology
- Required formats/templates
- Integration details

### Conversational Tone
Write as if instructing a colleague:
```markdown
Start by scanning the entire diff to understand the scope of changes. Look for patterns that might indicate architectural decisions or potential issues.
```

### Error Prevention
Anticipate common mistakes:
```markdown
**Important**: Don't suggest changes to auto-generated files like package-lock.json or compiled assets.
```

### Tool Integration
Reference specific tools when helpful:
```markdown
Use the Grep tool to search for similar patterns in the codebase before suggesting new approaches.
```

## Skill Categories

### Process Skills
Workflows and procedures (code review, testing, deployment)

### Domain Skills  
Specialized knowledge (database schemas, API patterns, business rules)

### Format Skills
Consistent outputs (commit messages, documentation, reports)

### Analysis Skills
Systematic approaches (debugging, performance analysis, security review)

## Testing Your Skill

After creating a skill:
1. Test with realistic scenarios
2. Check if instructions are clear and actionable
3. Verify examples match expected usage
4. Ensure quality standards are measurable
5. Update based on real usage feedback

Skills should make the agent more effective at domain-specific tasks while maintaining consistency across team members.
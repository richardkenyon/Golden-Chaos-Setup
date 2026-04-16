---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

# Systematic Debugging

## Overview

Random fixes waste time and create new bugs. Quick patches mask underlying issues.

**Core principle:** ALWAYS find root cause before attempting fixes. Symptom fixes are failure.

**Violating the letter of this process is violating the spirit of debugging.**

## The Iron Law

```
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

If you haven't completed Phase 1, you cannot propose fixes.

## When to Use

Use for ANY technical issue:
- Test failures
- Bugs in production
- Unexpected behavior
- Performance problems
- Build failures
- Integration issues

**Use this ESPECIALLY when:**
- Under time pressure (emergencies make guessing tempting)
- "Just one quick fix" seems obvious
- You've already tried multiple fixes
- Previous fix didn't work
- You don't fully understand the issue

**Don't skip when:**
- Issue seems simple (simple bugs have root causes too)
- You're in a hurry (rushing guarantees rework)
- Manager wants it fixed NOW (systematic is faster than thrashing)

## The Four Phases

You MUST complete each phase before proceeding to the next.

### Phase 1: Root Cause Investigation

**Goal:** Understand WHY the issue occurs, not just what happens.

#### 1.1 Map the Symptom Space
- Document ALL symptoms you observe
- Note EXACTLY when/where they occur
- Record what's expected vs actual behavior
- Map symptom timing and conditions

#### 1.2 Collect Technical Evidence
- Error logs (full stack traces, not just error messages)
- System state at failure time
- Configuration that affects the failing component
- Recent changes that might be related
- Environmental context (OS, versions, dependencies)

#### 1.3 Trace the Execution Path
- Follow code flow from entry point to failure
- Identify all systems/components involved
- Map data flow and transformations
- Find the decision points leading to failure

#### 1.4 Identify the Root Cause
- WHY does this specific code path produce the wrong result?
- WHAT assumption is violated?
- WHERE in the system does the invariant break?

**You cannot proceed to Phase 2 without a clear root cause hypothesis.**

### Phase 2: Solution Design

**Goal:** Design a fix that addresses the root cause.

#### 2.1 Solution Strategy
- Target the root cause, not symptoms
- Consider multiple solution approaches
- Evaluate trade-offs and side effects
- Choose the solution that best fits system architecture

#### 2.2 Impact Analysis
- What other code depends on current behavior?
- What tests will need updates?
- Are there downstream systems that expect current behavior?
- What's the blast radius of the change?

#### 2.3 Implementation Plan
- Break fix into testable increments
- Identify verification methods
- Plan rollback strategy if needed

### Phase 3: Implementation

**Goal:** Implement the fix systematically with verification.

#### 3.1 Write Tests First
- Test that reproduces the bug (should fail before fix)
- Tests for edge cases around the root cause
- Tests for any behavior changes

#### 3.2 Implement Fix
- Make minimal change to address root cause
- Preserve existing behavior where possible
- Add defensive programming if warranted

#### 3.3 Verify Fix
- Original reproduction test now passes
- All existing tests still pass
- Manual verification in relevant environments

### Phase 4: Prevention

**Goal:** Prevent similar issues in the future.

#### 4.1 Pattern Analysis
- Is this part of a larger pattern?
- Are there similar bugs waiting to happen?
- What category of issue is this?

#### 4.2 Systemic Improvements
- Add monitoring/alerting for this class of issue
- Improve error handling in this area
- Add documentation or code comments
- Consider architectural changes to prevent similar issues

#### 4.3 Knowledge Capture
- Document the root cause and fix
- Share learnings with team
- Update debugging runbooks if applicable

## Common Anti-Patterns to Avoid

### The Quick Fix Trap
```
❌ "Let me just try changing this and see if it works"
✅ "Let me understand why this is failing, then fix the root cause"
```

### The Symptom Whack-a-Mole
```
❌ Fixing each symptom as it appears
✅ Finding the root cause that produces all symptoms
```

### The Spray and Pray
```
❌ "I'll try these 5 changes and see what works"
✅ "Based on root cause analysis, this specific change should fix it"
```

### The Time Pressure Skip
```
❌ "We don't have time for proper debugging"
✅ "Proper debugging is the fastest way to a lasting fix"
```

## Quality Gates

Before each phase, verify:

**Before Phase 2:** Can you explain the root cause to a colleague?
**Before Phase 3:** Do you have a clear implementation plan?
**Before Phase 4:** Does your fix actually work in all test scenarios?

## Emergency Protocol

Even in emergencies:
1. **Still do Phase 1** - just faster with more focus
2. **Document your root cause hypothesis** - even if brief
3. **Plan for proper fix** - emergency fixes are temporary
4. **Schedule follow-up** - to implement proper solution

**Remember:** In emergencies, wrong fixes make things worse. Systematic debugging is actually faster than thrashing.
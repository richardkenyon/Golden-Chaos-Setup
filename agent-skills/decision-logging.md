---
name: decision-logging
description: Document decisions systematically with options considered, rationale, and implications. Use when making architectural decisions, policy choices, or any decision that needs to be explained, defended, or revisited later.
---

# Decision Logging & Organizational Memory

## Overview

Create systematic records of decisions that preserve the reasoning, alternatives considered, and context. Decision logs become organizational memory that prevents re-litigating settled questions and enables effective decision review.

**Core principle:** Every significant decision should be documented with sufficient context that someone else (or future you) can understand why that choice was made and what alternatives were rejected.

## Decision Log Structure

### 1. Standard Decision Record Format

```markdown
## D[N] — [Decision Title: What was decided]

- **Decision**: [Clear statement of what was chosen]
- **Options considered**:
  - (A) [Option A description]
  - (B) [Option B description] 
  - (C) [Option C description]
- **Decision**: [Restate the chosen option]
- **Rationale**: [Why this option was selected over alternatives]
- **Implications**: [What this decision means for future choices]
- **Revisit trigger**: [What conditions would cause us to reconsider]
- **Date**: [When decision was made]
- **Participants**: [Who was involved in the decision]

### Additional fields for complex decisions:
- **Context**: [Background information and constraints]
- **Stakeholders affected**: [Who is impacted by this decision]
- **Success criteria**: [How we'll know if this was the right choice]
- **Rollback plan**: [How to undo this decision if needed]
- **Dependencies**: [What other decisions this depends on or affects]
```

### 2. Decision Categories & Templates

**Architecture Decision Record (ADR)**
```markdown
## D23 — Database Technology Selection

- **Decision**: Use **PostgreSQL** as primary database for customer data.
- **Options considered**:
  - (A) PostgreSQL (relational, ACID, mature ecosystem)
  - (B) MongoDB (document, flexible schema, horizontal scaling)
  - (C) CockroachDB (distributed, cloud-native, PostgreSQL compatible)
- **Decision**: **PostgreSQL** (Option A)
- **Rationale**: 
  - ACID compliance critical for financial data integrity
  - Team expertise in PostgreSQL reduces implementation risk
  - Mature ecosystem with battle-tested tools and libraries
  - JSONB columns provide document flexibility when needed
- **Context**: Building customer management system handling financial transactions
- **Constraints**: 
  - Must handle 10M+ records within 3 years
  - Financial data requires strict consistency guarantees
  - Development team has PostgreSQL expertise, not NoSQL
- **Success criteria**: 
  - Handle expected load with <100ms query response times
  - Zero data consistency issues in production
  - Development velocity maintained with familiar tools
- **Rollback plan**: Database abstraction layer enables migration if scaling issues emerge
- **Revisit trigger**: If read replicas and partitioning insufficient for scale (>50M records)
- **Date**: 2024-04-16
- **Participants**: Tech Lead, Database Engineer, Product Owner
```

**Business Policy Decision**
```markdown
## D45 — API Rate Limiting Policy

- **Decision**: Implement **tiered rate limiting** with automatic tier upgrade paths.
- **Options considered**:
  - (A) Fixed rate limits for all users (100 req/min)
  - (B) Tiered limits based on subscription level
  - (C) Dynamic limits based on usage patterns
  - (D) No rate limiting (rely on infrastructure scaling)
- **Decision**: **Tiered rate limiting** (Option B)
- **Rationale**:
  - Provides clear upgrade path for growing customers
  - Protects infrastructure from abuse while enabling legitimate high usage
  - Industry standard approach reduces customer confusion
  - Generates revenue through tier upgrades
- **Tiers defined**:
  - Free: 100 requests/hour
  - Basic ($10/month): 10,000 requests/hour  
  - Pro ($50/month): 100,000 requests/hour
  - Enterprise: Custom limits
- **Success criteria**:
  - <1% of legitimate users hit rate limits
  - Infrastructure costs remain predictable
  - Clear upgrade conversion funnel
- **Rollback plan**: Can adjust limits via configuration without code changes
- **Date**: 2024-04-16
- **Stakeholders**: Engineering, Product, Sales, Customer Success
```

**Technical Implementation Decision**
```markdown
## D67 — Error Handling Strategy for Agent Decisions

- **Decision**: Use **Result types with structured errors** rather than exceptions.
- **Options considered**:
  - (A) Exception-based error handling (Java/C# style)
  - (B) Result<T, E> types (Rust/functional style) 
  - (C) Optional/Maybe types with separate error channel
  - (D) Status codes with error context (Go style)
- **Decision**: **Result<T, E> types** (Option B)
- **Rationale**:
  - Forces explicit error handling at call sites
  - Enables composable error handling with map/flatMap
  - Prevents silent failures and forgotten error cases
  - Clear separation between expected errors and unexpected exceptions
- **Implementation**:
  ```python
  @dataclass
  class Result[T, E]:
      success: bool
      value: Optional[T] = None
      error: Optional[E] = None
      
  def process_document(doc_id: str) -> Result[ProcessedDocument, ProcessingError]:
      # Implementation returns Result, never raises for expected failures
  ```
- **Migration plan**: Gradual adoption starting with new agent decision endpoints
- **Success criteria**: Zero unhandled exceptions in agent decision pathways
- **Revisit trigger**: If error handling overhead impacts performance significantly
- **Date**: 2024-04-16
```

### 3. Decision Dependencies & Relationships

**Decision Dependency Tracking**
```markdown
## Decision Dependency Map

### D23 (Database Technology) impacts:
- D67 (Error Handling) - PostgreSQL exceptions influence Result type design
- D78 (Backup Strategy) - PostgreSQL-specific backup tooling
- D82 (Monitoring Setup) - PostgreSQL metrics and alerting

### D45 (Rate Limiting) enables:  
- D71 (Pricing Tiers) - Rate limits define tier boundaries
- D89 (Customer Onboarding) - Upgrade paths drive onboarding flow

### D67 (Error Handling) supports:
- D91 (Agent Reliability) - Structured errors enable better agent debugging
- D95 (Observability) - Result types provide structured error metrics
```

## Decision Log Management

### 1. Decision Lifecycle Management

```python
from dataclasses import dataclass
from typing import List, Optional, Dict, Any
from datetime import datetime
from enum import Enum

class DecisionStatus(Enum):
    PROPOSED = "proposed"
    UNDER_REVIEW = "under_review"
    DECIDED = "decided"
    IMPLEMENTED = "implemented"
    SUPERSEDED = "superseded"
    ROLLED_BACK = "rolled_back"

@dataclass
class DecisionRecord:
    """Structured decision record for systematic tracking."""
    
    decision_id: str  # D23, D45, etc.
    title: str
    decision: str
    options_considered: List[str]
    rationale: str
    status: DecisionStatus
    date_proposed: datetime
    date_decided: Optional[datetime]
    date_implemented: Optional[datetime]
    
    # Context
    context: str
    constraints: List[str]
    stakeholders: List[str]
    participants: List[str]
    
    # Success tracking
    success_criteria: List[str]
    rollback_plan: str
    revisit_triggers: List[str]
    
    # Relationships
    depends_on: List[str]  # Other decision IDs
    enables: List[str]     # Decisions this enables
    supersedes: Optional[str]  # Decision this replaces
    
    # Implementation tracking
    implementation_notes: List[str]
    outcomes_observed: List[str]
    lessons_learned: List[str]

class DecisionLogManager:
    """Manage organizational decision log systematically."""
    
    def __init__(self):
        self.decisions: Dict[str, DecisionRecord] = {}
        self.decision_counter = 0
        
    def propose_decision(self, 
                        title: str,
                        options: List[str],
                        context: str,
                        constraints: List[str] = None,
                        stakeholders: List[str] = None) -> str:
        """Propose a new decision for consideration."""
        
        self.decision_counter += 1
        decision_id = f"D{self.decision_counter:03d}"
        
        record = DecisionRecord(
            decision_id=decision_id,
            title=title,
            decision="",  # To be filled when decided
            options_considered=options,
            rationale="",  # To be filled when decided
            status=DecisionStatus.PROPOSED,
            date_proposed=datetime.now(),
            date_decided=None,
            date_implemented=None,
            context=context,
            constraints=constraints or [],
            stakeholders=stakeholders or [],
            participants=[],
            success_criteria=[],
            rollback_plan="",
            revisit_triggers=[],
            depends_on=[],
            enables=[],
            supersedes=None,
            implementation_notes=[],
            outcomes_observed=[],
            lessons_learned=[]
        )
        
        self.decisions[decision_id] = record
        return decision_id
        
    def make_decision(self,
                     decision_id: str,
                     chosen_option: str,
                     rationale: str,
                     participants: List[str],
                     success_criteria: List[str] = None,
                     rollback_plan: str = "",
                     revisit_triggers: List[str] = None) -> None:
        """Record that a decision has been made."""
        
        if decision_id not in self.decisions:
            raise ValueError(f"Decision {decision_id} not found")
            
        record = self.decisions[decision_id]
        
        record.decision = chosen_option
        record.rationale = rationale
        record.status = DecisionStatus.DECIDED
        record.date_decided = datetime.now()
        record.participants = participants
        record.success_criteria = success_criteria or []
        record.rollback_plan = rollback_plan
        record.revisit_triggers = revisit_triggers or []
        
    def implement_decision(self, decision_id: str, implementation_notes: str) -> None:
        """Mark decision as implemented with notes."""
        
        record = self.decisions[decision_id]
        record.status = DecisionStatus.IMPLEMENTED
        record.date_implemented = datetime.now()
        record.implementation_notes.append(implementation_notes)
        
    def add_outcome(self, decision_id: str, outcome: str) -> None:
        """Record observed outcome from decision."""
        
        record = self.decisions[decision_id]
        record.outcomes_observed.append(f"{datetime.now().date()}: {outcome}")
        
    def add_lesson_learned(self, decision_id: str, lesson: str) -> None:
        """Record lesson learned from decision implementation."""
        
        record = self.decisions[decision_id]
        record.lessons_learned.append(f"{datetime.now().date()}: {lesson}")
        
    def supersede_decision(self, 
                          old_decision_id: str,
                          new_decision_title: str,
                          reason: str) -> str:
        """Create new decision that supersedes an old one."""
        
        # Mark old decision as superseded
        old_record = self.decisions[old_decision_id]
        old_record.status = DecisionStatus.SUPERSEDED
        
        # Create new decision
        new_decision_id = self.propose_decision(
            title=new_decision_title,
            options=["Supersede previous decision", "Keep status quo"],
            context=f"Superseding {old_decision_id}: {reason}"
        )
        
        # Link the decisions
        new_record = self.decisions[new_decision_id]
        new_record.supersedes = old_decision_id
        
        return new_decision_id
        
    def get_decision_timeline(self) -> List[Dict[str, Any]]:
        """Get chronological timeline of all decisions."""
        
        timeline = []
        
        for record in sorted(self.decisions.values(), key=lambda d: d.date_proposed):
            timeline.append({
                'decision_id': record.decision_id,
                'title': record.title,
                'status': record.status.value,
                'date_proposed': record.date_proposed.date(),
                'date_decided': record.date_decided.date() if record.date_decided else None,
                'participants': record.participants,
                'depends_on': record.depends_on,
                'enables': record.enables
            })
            
        return timeline
        
    def get_open_decisions(self) -> List[DecisionRecord]:
        """Get all decisions that need attention."""
        
        return [
            record for record in self.decisions.values()
            if record.status in [DecisionStatus.PROPOSED, DecisionStatus.UNDER_REVIEW]
        ]
        
    def check_revisit_triggers(self) -> List[str]:
        """Check if any decisions should be reconsidered based on triggers."""
        
        decisions_to_revisit = []
        
        for record in self.decisions.values():
            if record.status == DecisionStatus.IMPLEMENTED:
                # In a full implementation, you'd check actual conditions
                # For now, this is a placeholder for trigger evaluation
                for trigger in record.revisit_triggers:
                    # Evaluate trigger condition
                    if self._evaluate_trigger_condition(trigger):
                        decisions_to_revisit.append(record.decision_id)
                        break
                        
        return decisions_to_revisit
        
    def _evaluate_trigger_condition(self, trigger: str) -> bool:
        """Evaluate if a revisit trigger condition is met."""
        # Placeholder - in practice, this would evaluate actual system conditions
        return False
```

### 2. Decision Review & Retrospective

```python
class DecisionReviewProcess:
    """Systematic process for reviewing decision outcomes."""
    
    def __init__(self, decision_log: DecisionLogManager):
        self.decision_log = decision_log
        
    def conduct_decision_retrospective(self, 
                                     decision_id: str,
                                     months_after_implementation: int = 6) -> DecisionRetrospective:
        """Conduct systematic retrospective on decision outcomes."""
        
        record = self.decision_log.decisions[decision_id]
        
        if record.status != DecisionStatus.IMPLEMENTED:
            raise ValueError(f"Cannot retrospective on unimplemented decision {decision_id}")
            
        # Evaluate against original success criteria
        criteria_assessment = []
        
        for criterion in record.success_criteria:
            # In practice, this would evaluate actual metrics
            assessment = self._evaluate_success_criterion(criterion)
            criteria_assessment.append(assessment)
            
        # Check for unexpected outcomes
        unexpected_outcomes = self._identify_unexpected_outcomes(record)
        
        # Assess decision quality
        decision_quality = self._assess_decision_quality(record, criteria_assessment)
        
        return DecisionRetrospective(
            decision_id=decision_id,
            retrospective_date=datetime.now(),
            months_after_implementation=months_after_implementation,
            success_criteria_met=sum(1 for a in criteria_assessment if a.met),
            total_success_criteria=len(criteria_assessment),
            criteria_assessments=criteria_assessment,
            unexpected_outcomes=unexpected_outcomes,
            decision_quality_score=decision_quality,
            lessons_learned=record.lessons_learned,
            would_decide_differently=decision_quality < 0.7,
            recommendations_for_future=self._generate_recommendations(record, decision_quality)
        )
        
    def generate_decision_patterns_analysis(self) -> DecisionPatternsReport:
        """Analyze patterns across all decisions to improve future decisions."""
        
        implemented_decisions = [
            record for record in self.decision_log.decisions.values()
            if record.status == DecisionStatus.IMPLEMENTED
        ]
        
        if len(implemented_decisions) < 10:
            return DecisionPatternsReport(
                message="Insufficient decision history for pattern analysis",
                recommendations=["Continue logging decisions to enable pattern analysis"]
            )
            
        # Analyze decision quality patterns
        high_quality_decisions = [d for d in implemented_decisions if self._assess_decision_quality(d, []) > 0.8]
        low_quality_decisions = [d for d in implemented_decisions if self._assess_decision_quality(d, []) < 0.5]
        
        # Identify common characteristics
        high_quality_patterns = self._identify_decision_patterns(high_quality_decisions)
        low_quality_patterns = self._identify_decision_patterns(low_quality_decisions)
        
        return DecisionPatternsReport(
            total_decisions_analyzed=len(implemented_decisions),
            high_quality_count=len(high_quality_decisions),
            low_quality_count=len(low_quality_decisions),
            high_quality_patterns=high_quality_patterns,
            low_quality_patterns=low_quality_patterns,
            recommendations=self._generate_process_improvements(high_quality_patterns, low_quality_patterns)
        )

@dataclass
class DecisionRetrospective:
    """Results of decision retrospective analysis."""
    
    decision_id: str
    retrospective_date: datetime
    months_after_implementation: int
    success_criteria_met: int
    total_success_criteria: int
    criteria_assessments: List[Any]
    unexpected_outcomes: List[str]
    decision_quality_score: float  # 0.0 to 1.0
    lessons_learned: List[str]
    would_decide_differently: bool
    recommendations_for_future: List[str]
```

### 3. Decision Templates for Common Scenarios

**Technology Choice Template**
```markdown
## D[N] — [Technology/Framework Selection]

**Context**: [What problem are you solving? What are the requirements?]

**Options considered**:
- (A) [Option 1]: [Brief description + key pros/cons]
- (B) [Option 2]: [Brief description + key pros/cons]  
- (C) [Option 3]: [Brief description + key pros/cons]

**Decision**: [Chosen option]

**Rationale**: 
- [Reason 1 with evidence]
- [Reason 2 with evidence]
- [Reason 3 with evidence]

**Success criteria**:
- [ ] [Measurable criterion 1]
- [ ] [Measurable criterion 2]
- [ ] [Measurable criterion 3]

**Implementation plan**: [High-level steps]

**Rollback plan**: [How to undo if this doesn't work]

**Revisit triggers**: 
- If [condition], reconsider this decision
- If [metric] exceeds [threshold], evaluate alternatives

**Timeline**: Implement by [date], evaluate at [date]
```

**Process Change Template**
```markdown
## D[N] — [Process/Workflow Change]

**Current state**: [How things work now]
**Problems with current state**: [What's not working]

**Proposed change**: [What will be different]

**Options considered**:
- (A) Status quo with minor improvements
- (B) [Proposed change]
- (C) [Alternative approach]

**Decision**: [Chosen approach]

**Rationale**: [Why this approach over alternatives]

**Stakeholders affected**: [Who needs to change behavior]

**Training required**: [What people need to learn]

**Success metrics**:
- [Quantitative measure 1]
- [Qualitative measure 2]

**Implementation phases**:
1. [Phase 1]: [Timeline]
2. [Phase 2]: [Timeline] 
3. [Phase 3]: [Timeline]

**Change management plan**: [How to handle adoption challenges]
```

## Quality Standards

**Decision Logging Excellence:**
- [ ] Every significant decision has a structured record
- [ ] Options considered are documented, not just the chosen path
- [ ] Rationale is clear enough for others to understand months later
- [ ] Success criteria are measurable and time-bound
- [ ] Dependencies between decisions are tracked
- [ ] Regular retrospectives evaluate decision outcomes
- [ ] Lessons learned feed back into future decisions

**Organizational Memory Standards:**
- [ ] Decision log is searchable and discoverable
- [ ] New team members can understand past decisions
- [ ] Related decisions are cross-referenced
- [ ] Decision templates are used for consistency
- [ ] Superseded decisions retain historical context
- [ ] Decision patterns are analyzed for process improvement

Remember: Decision logs are organizational memory. They prevent re-litigating settled questions, enable effective onboarding, and create a learning feedback loop that improves decision-making over time.
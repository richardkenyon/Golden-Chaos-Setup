---
name: multi-agent-coordination
description: Coordinate multiple AI agents working together on complex tasks. Use when multiple agents need to collaborate, share context, or work on different aspects of the same problem.
---

# Multi-Agent Coordination & Workflow

## Overview

Orchestrate multiple AI agents to collaborate effectively on complex tasks while maintaining context coherence and avoiding conflicts. Enable agents to specialize while working toward shared objectives.

**Core principle:** Agent coordination follows the same Golden Chaos principle (k ≈ 0.618) - balance autonomy with coordination to prevent both rigid lock-step and chaotic thrashing.

## Agent Coordination Patterns

### 1. Hierarchical Coordination (Manager-Worker)

```python
from dataclasses import dataclass
from typing import List, Dict, Any, Optional
from enum import Enum
import asyncio

class AgentRole(Enum):
    COORDINATOR = "coordinator"
    SPECIALIST = "specialist" 
    REVIEWER = "reviewer"
    EXECUTOR = "executor"

@dataclass
class TaskContext:
    """Shared context across all agents in a workflow."""
    task_id: str
    objective: str
    constraints: List[str]
    shared_state: Dict[str, Any]
    progress: Dict[str, float]  # Agent progress tracking
    
class AgentCoordinator:
    """Central coordinator for multi-agent workflows."""
    
    def __init__(self):
        self.agents: Dict[str, Agent] = {}
        self.active_contexts: Dict[str, TaskContext] = {}
        
    async def orchestrate_task(self, 
                              task: str, 
                              required_specialists: List[str]) -> Dict[str, Any]:
        """
        Coordinate multiple agents on a complex task.
        
        Example: Building a customer-facing prototype requires:
        - Backend specialist (API design)
        - Frontend specialist (UI/UX)
        - Research specialist (grounding in literature) 
        - Review specialist (quality assurance)
        """
        
        # Create shared context
        context = TaskContext(
            task_id=f"task_{uuid.uuid4()}",
            objective=task,
            constraints=[],
            shared_state={},
            progress={}
        )
        
        self.active_contexts[context.task_id] = context
        
        try:
            # Phase 1: Planning (Sequential)
            plan = await self._coordinate_planning_phase(context, required_specialists)
            
            # Phase 2: Parallel Execution  
            results = await self._coordinate_execution_phase(context, plan)
            
            # Phase 3: Integration & Review (Sequential)
            final_result = await self._coordinate_integration_phase(context, results)
            
            return final_result
            
        finally:
            # Cleanup shared context
            del self.active_contexts[context.task_id]
            
    async def _coordinate_planning_phase(self, 
                                       context: TaskContext, 
                                       specialists: List[str]) -> Dict[str, Any]:
        """Sequential planning to avoid conflicting approaches."""
        
        plan = {'phases': [], 'dependencies': {}, 'success_criteria': []}
        
        for specialist_type in specialists:
            specialist = self.agents[specialist_type]
            
            # Each specialist contributes to the plan
            specialist_input = await specialist.contribute_to_plan(
                objective=context.objective,
                existing_plan=plan,
                context=context
            )
            
            # Update shared plan
            plan = self._merge_planning_input(plan, specialist_input)
            
        # Validate plan coherence
        if not self._validate_plan_coherence(plan):
            raise CoordinationError("Agents produced conflicting plans")
            
        return plan
        
    async def _coordinate_execution_phase(self, 
                                        context: TaskContext,
                                        plan: Dict[str, Any]) -> Dict[str, Any]:
        """Parallel execution with progress monitoring."""
        
        # Create execution tasks for each agent
        execution_tasks = []
        
        for phase in plan['phases']:
            if self._dependencies_satisfied(phase, context.progress):
                
                agent = self.agents[phase['assigned_agent']]
                
                task = asyncio.create_task(
                    agent.execute_phase(
                        phase=phase,
                        context=context,
                        progress_callback=self._update_progress
                    )
                )
                
                execution_tasks.append((phase['id'], task))
                
        # Wait for all parallel tasks with progress monitoring
        results = {}
        
        while execution_tasks:
            # Wait for at least one task to complete
            done, pending = await asyncio.wait(
                [task for _, task in execution_tasks],
                return_when=asyncio.FIRST_COMPLETED
            )
            
            # Process completed tasks
            for completed_task in done:
                # Find which phase completed
                for i, (phase_id, task) in enumerate(execution_tasks):
                    if task == completed_task:
                        results[phase_id] = await task
                        execution_tasks.pop(i)
                        break
                        
                # Check if new phases can start
                new_tasks = self._start_ready_phases(plan, context.progress)
                execution_tasks.extend(new_tasks)
                
        return results
        
    def _update_progress(self, agent_id: str, progress: float, details: Dict[str, Any]):
        """Update shared progress state and trigger dependent agents if needed."""
        
        for context in self.active_contexts.values():
            if agent_id in context.progress:
                context.progress[agent_id] = progress
                context.shared_state.update(details)
                
                # Notify waiting agents of progress
                self._notify_dependent_agents(context, agent_id, progress)
```

### 2. Peer-to-Peer Coordination

```python
class PeerCoordinationProtocol:
    """Enable direct agent-to-agent communication and coordination."""
    
    def __init__(self):
        self.message_bus = MessageBus()
        self.consensus_manager = ConsensusManager()
        
    async def coordinate_peer_task(self, 
                                 agents: List[Agent],
                                 task: str) -> Dict[str, Any]:
        """
        Coordinate agents as equals without central authority.
        
        Useful for: Code review (multiple reviewers), research validation 
        (cross-checking sources), creative tasks (multiple perspectives).
        """
        
        # Phase 1: Each agent proposes approach
        proposals = []
        
        for agent in agents:
            proposal = await agent.propose_approach(task)
            proposals.append({
                'agent_id': agent.id,
                'approach': proposal,
                'confidence': proposal.get('confidence', 0.5)
            })
            
        # Phase 2: Consensus building
        consensus = await self.consensus_manager.reach_consensus(
            proposals=proposals,
            agents=agents,
            min_agreement_threshold=0.7
        )
        
        if not consensus:
            # Fallback to coordinator pattern if consensus fails
            return await self._fallback_to_coordinator(agents, task)
            
        # Phase 3: Collaborative execution
        return await self._execute_consensus_plan(agents, consensus)
        
class ConsensusManager:
    """Manage consensus-building between peer agents."""
    
    async def reach_consensus(self, 
                            proposals: List[Dict[str, Any]], 
                            agents: List[Agent],
                            min_agreement_threshold: float = 0.7) -> Optional[Dict[str, Any]]:
        """
        Multi-round consensus building with agent negotiation.
        """
        
        rounds = 0
        max_rounds = 5
        
        while rounds < max_rounds:
            # Calculate agreement scores between proposals
            agreement_matrix = self._calculate_agreement_matrix(proposals)
            
            # Check if we have sufficient consensus
            consensus_level = self._measure_consensus(agreement_matrix)
            
            if consensus_level >= min_agreement_threshold:
                return self._synthesize_consensus_plan(proposals, agreement_matrix)
                
            # Enable agents to revise based on other proposals
            revised_proposals = []
            
            for i, (agent, proposal) in enumerate(zip(agents, proposals)):
                other_proposals = [p for j, p in enumerate(proposals) if j != i]
                
                revision = await agent.revise_proposal(
                    original_proposal=proposal,
                    other_proposals=other_proposals,
                    agreement_scores=agreement_matrix[i]
                )
                
                revised_proposals.append(revision)
                
            proposals = revised_proposals
            rounds += 1
            
        return None  # Consensus failed
```

### 3. Pipeline Coordination

```python
class AgentPipeline:
    """Sequential agent coordination where output of one feeds input of next."""
    
    def __init__(self):
        self.stages: List[PipelineStage] = []
        
    def add_stage(self, agent: Agent, 
                  input_transform: Optional[callable] = None,
                  output_transform: Optional[callable] = None,
                  quality_gate: Optional[callable] = None):
        """Add a stage to the pipeline with optional transformations."""
        
        stage = PipelineStage(
            agent=agent,
            input_transform=input_transform,
            output_transform=output_transform, 
            quality_gate=quality_gate
        )
        
        self.stages.append(stage)
        
    async def execute_pipeline(self, initial_input: Any) -> Any:
        """
        Execute pipeline with quality gates and error recovery.
        
        Example pipeline: Research → Design → Implement → Review → Deploy
        """
        
        current_data = initial_input
        stage_results = []
        
        for i, stage in enumerate(self.stages):
            try:
                # Transform input for this stage
                if stage.input_transform:
                    stage_input = stage.input_transform(current_data)
                else:
                    stage_input = current_data
                    
                # Execute stage
                stage_result = await stage.agent.process(stage_input)
                
                # Apply output transformation
                if stage.output_transform:
                    transformed_result = stage.output_transform(stage_result)
                else:
                    transformed_result = stage_result
                    
                # Quality gate check
                if stage.quality_gate:
                    quality_check = await stage.quality_gate(transformed_result)
                    
                    if not quality_check.passed:
                        # Attempt retry with feedback
                        retry_result = await self._retry_stage_with_feedback(
                            stage, stage_input, quality_check.feedback
                        )
                        
                        if retry_result:
                            transformed_result = retry_result
                        else:
                            raise PipelineError(
                                f"Stage {i} failed quality gate: {quality_check.message}"
                            )
                
                stage_results.append(transformed_result)
                current_data = transformed_result
                
            except Exception as e:
                # Pipeline error recovery
                recovery_result = await self._handle_pipeline_error(
                    stage_index=i,
                    error=e,
                    previous_results=stage_results,
                    current_input=current_data
                )
                
                if recovery_result:
                    current_data = recovery_result
                else:
                    raise PipelineError(f"Pipeline failed at stage {i}: {e}")
                    
        return current_data
```

## Context Sharing & State Management

### 1. Shared Context Protocol

```python
class SharedContextManager:
    """Manage shared state and context across multiple agents."""
    
    def __init__(self):
        self.contexts: Dict[str, SharedContext] = {}
        self.lock = asyncio.Lock()
        
    async def create_shared_context(self, 
                                   context_id: str,
                                   initial_state: Dict[str, Any],
                                   access_permissions: Dict[str, List[str]]) -> SharedContext:
        """Create new shared context with access control."""
        
        async with self.lock:
            context = SharedContext(
                id=context_id,
                state=initial_state.copy(),
                permissions=access_permissions,
                version=0,
                last_modified=datetime.utcnow()
            )
            
            self.contexts[context_id] = context
            return context
            
    async def update_context(self, 
                           context_id: str,
                           agent_id: str, 
                           updates: Dict[str, Any],
                           merge_strategy: str = 'replace') -> bool:
        """Update shared context with conflict resolution."""
        
        async with self.lock:
            if context_id not in self.contexts:
                return False
                
            context = self.contexts[context_id]
            
            # Check permissions
            if not self._has_write_permission(context, agent_id):
                raise PermissionError(f"Agent {agent_id} lacks write permission")
                
            # Apply updates with conflict resolution
            if merge_strategy == 'replace':
                context.state.update(updates)
            elif merge_strategy == 'merge_deep':
                context.state = self._deep_merge(context.state, updates)
            elif merge_strategy == 'conflict_resolve':
                context.state = await self._resolve_conflicts(
                    context.state, updates, agent_id
                )
                
            context.version += 1
            context.last_modified = datetime.utcnow()
            context.modification_log.append({
                'agent_id': agent_id,
                'timestamp': context.last_modified,
                'changes': updates
            })
            
            return True
            
    async def subscribe_to_changes(self, 
                                 context_id: str,
                                 agent_id: str,
                                 callback: callable):
        """Subscribe agent to context changes."""
        
        context = self.contexts.get(context_id)
        if not context or not self._has_read_permission(context, agent_id):
            return False
            
        context.subscribers[agent_id] = callback
        return True
        
    async def _notify_subscribers(self, 
                                context: SharedContext,
                                changes: Dict[str, Any],
                                modified_by: str):
        """Notify subscribed agents of context changes."""
        
        for agent_id, callback in context.subscribers.items():
            if agent_id != modified_by:  # Don't notify the agent who made the change
                try:
                    await callback(context.id, changes, modified_by)
                except Exception as e:
                    # Log notification failure but don't break other notifications
                    logger.warning(f"Failed to notify agent {agent_id}: {e}")
```

## Quality Assurance & Conflict Resolution

### 1. Agent Coordination Validation

```python
class CoordinationValidator:
    """Validate and ensure quality of multi-agent coordination."""
    
    def validate_task_distribution(self, 
                                 agents: List[Agent],
                                 task_assignments: Dict[str, List[str]]) -> ValidationResult:
        """Ensure tasks are appropriately distributed across agents."""
        
        issues = []
        
        # Check for workload balance (avoid one agent doing everything)
        workloads = [len(tasks) for tasks in task_assignments.values()]
        max_workload = max(workloads)
        min_workload = min(workloads)
        
        if max_workload > min_workload * 3:  # 3x imbalance threshold
            issues.append("Significant workload imbalance detected")
            
        # Check for skill-task matching
        for agent_id, tasks in task_assignments.items():
            agent = next(a for a in agents if a.id == agent_id)
            
            for task in tasks:
                if not self._agent_has_required_skills(agent, task):
                    issues.append(f"Agent {agent_id} lacks skills for task: {task}")
                    
        # Check for task dependencies
        if not self._validate_task_dependencies(task_assignments):
            issues.append("Task dependencies create circular references")
            
        return ValidationResult(
            passed=len(issues) == 0,
            issues=issues,
            recommendations=self._generate_recommendations(issues)
        )
        
    def monitor_coordination_health(self, 
                                  coordination_session: CoordinationSession) -> HealthMetrics:
        """Monitor ongoing coordination for problems."""
        
        metrics = HealthMetrics()
        
        # Measure communication efficiency
        message_count = len(coordination_session.message_log)
        unique_information_ratio = self._calculate_information_uniqueness(
            coordination_session.message_log
        )
        
        metrics.communication_efficiency = unique_information_ratio
        
        # Detect coordination anti-patterns
        if self._detect_infinite_loops(coordination_session):
            metrics.issues.append("Agents stuck in coordination loop")
            
        if self._detect_coordination_thrashing(coordination_session):
            metrics.issues.append("Agents repeatedly changing decisions")
            
        # Measure progress rate
        progress_rate = self._calculate_progress_rate(coordination_session)
        if progress_rate < 0.1:  # Less than 10% progress per time unit
            metrics.issues.append("Coordination making insufficient progress")
            
        return metrics
        
class ConflictResolver:
    """Resolve conflicts between agents in coordination scenarios."""
    
    async def resolve_approach_conflict(self, 
                                      conflicting_approaches: List[Dict[str, Any]],
                                      context: TaskContext) -> Dict[str, Any]:
        """Resolve when agents propose conflicting approaches."""
        
        # Strategy 1: Evidence-based resolution
        evidence_scores = []
        
        for approach in conflicting_approaches:
            score = await self._evaluate_approach_evidence(approach, context)
            evidence_scores.append(score)
            
        if max(evidence_scores) - min(evidence_scores) > 0.3:  # Clear winner
            winning_index = evidence_scores.index(max(evidence_scores))
            return conflicting_approaches[winning_index]
            
        # Strategy 2: Synthesis of compatible elements
        synthesis = await self._synthesize_approaches(conflicting_approaches)
        if synthesis and self._validate_synthesis(synthesis):
            return synthesis
            
        # Strategy 3: Escalation to human decision maker
        return await self._escalate_to_human(conflicting_approaches, context)
```

## Agent Specialization Patterns

```python
class AgentSpecializationManager:
    """Manage specialized agent capabilities and routing."""
    
    def __init__(self):
        self.specialists: Dict[str, List[Agent]] = defaultdict(list)
        self.capability_matrix = {}
        
    def register_specialist(self, 
                          agent: Agent,
                          specializations: List[str],
                          capability_scores: Dict[str, float]):
        """Register agent with specific specializations and capabilities."""
        
        for specialization in specializations:
            self.specialists[specialization].append(agent)
            
        self.capability_matrix[agent.id] = capability_scores
        
    def route_task_to_specialist(self, 
                               task_type: str,
                               task_complexity: float,
                               required_capabilities: List[str]) -> Agent:
        """Intelligently route tasks to most appropriate specialist."""
        
        candidates = self.specialists.get(task_type, [])
        
        if not candidates:
            raise NoSpecialistAvailableError(f"No specialists for {task_type}")
            
        # Score candidates based on capability match and availability
        scored_candidates = []
        
        for agent in candidates:
            capability_score = self._calculate_capability_match(
                agent, required_capabilities
            )
            
            availability_score = self._get_availability_score(agent)
            workload_score = self._get_workload_score(agent)
            
            total_score = (
                capability_score * 0.5 +
                availability_score * 0.3 +  
                workload_score * 0.2
            )
            
            scored_candidates.append((agent, total_score))
            
        # Return highest scoring available specialist
        scored_candidates.sort(key=lambda x: x[1], reverse=True)
        return scored_candidates[0][0]
```

Remember: Multi-agent coordination succeeds when agents maintain autonomy while working toward shared goals. Design coordination protocols that prevent both rigid lock-step and chaotic thrashing.
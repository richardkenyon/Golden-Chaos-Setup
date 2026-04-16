---
name: decision-architecture
description: Design systematic decision-making frameworks with audit trails, statistical confidence, and governance controls. Use when building AI agents that make high-stakes decisions requiring transparency and accountability.
---

# Decision Architecture & Governance

## Overview

Design systematic decision-making frameworks that provide statistical confidence, full audit trails, and regulatory compliance. Move beyond simple classification to structured decision processes with measurable quality gates.

**Core principle:** Every decision should be explainable, auditable, and statistically grounded. Decision architecture is infrastructure, not an afterthought.

## Decision Framework Design

### 1. Multi-Gate Decision Structure

```python
from dataclasses import dataclass
from typing import List, Dict, Any, Optional
from enum import Enum
import logging
from datetime import datetime, UTC

class VerdictType(Enum):
    PASS = "PASS"
    FAIL = "FAIL" 
    DEFER = "DEFER"
    ESCALATE = "ESCALATE"

@dataclass(frozen=True)
class DecisionGate:
    """Individual quality gate with specific criteria."""
    
    gate_id: str
    name: str
    threshold: float
    current_value: float
    confidence_level: float
    statistical_method: str
    evidence_count: int
    
    @property
    def verdict(self) -> VerdictType:
        """Calculate verdict based on statistical evidence."""
        if self.evidence_count < self.minimum_sample_size():
            return VerdictType.DEFER
            
        if self.confidence_level >= 0.99 and self.current_value <= self.threshold:
            return VerdictType.PASS
        elif self.confidence_level >= 0.95 and self.current_value > self.threshold:
            return VerdictType.FAIL
        else:
            return VerdictType.DEFER
            
    def minimum_sample_size(self) -> int:
        """Calculate minimum samples needed for statistical significance."""
        # Wilson score interval calculation
        import math
        z_score = 2.576  # 99% confidence
        p = self.threshold
        margin_error = 0.01  # 1% margin
        
        return int((z_score**2 * p * (1-p)) / margin_error**2)

@dataclass(frozen=True)
class DecisionRecord:
    """Immutable record of a decision with full context."""
    
    decision_id: str
    timestamp: datetime
    input_data: Dict[str, Any]
    gate_results: List[DecisionGate]
    overall_verdict: VerdictType
    confidence_score: float
    evidence_basis: Dict[str, Any]
    escalation_reason: Optional[str]
    human_verifier: Optional[str]
    
    # Audit trail fields
    agent_version: str
    policy_version: str
    data_lineage: Dict[str, str]
    
    def to_audit_record(self) -> Dict[str, Any]:
        """Convert to structured audit record for compliance."""
        return {
            'decision_id': self.decision_id,
            'timestamp': self.timestamp.isoformat(),
            'verdict': self.overall_verdict.value,
            'confidence': self.confidence_score,
            'gates_passed': sum(1 for g in self.gate_results if g.verdict == VerdictType.PASS),
            'gates_failed': sum(1 for g in self.gate_results if g.verdict == VerdictType.FAIL),
            'evidence_count': sum(g.evidence_count for g in self.gate_results),
            'agent_version': self.agent_version,
            'policy_version': self.policy_version,
            'human_verified': self.human_verifier is not None
        }

class DecisionEngine:
    """Core decision-making engine with statistical rigor."""
    
    def __init__(self):
        self.decision_policies: Dict[str, DecisionPolicy] = {}
        self.audit_store: AuditStorePort = None
        self.escalation_handlers: Dict[str, callable] = {}
        
    async def make_decision(self, 
                          decision_type: str,
                          input_data: Dict[str, Any],
                          context: DecisionContext) -> DecisionRecord:
        """
        Make a structured decision with full audit trail.
        
        Process:
        1. Load applicable decision policy
        2. Evaluate all quality gates
        3. Calculate overall verdict
        4. Record decision with evidence
        5. Handle escalation if needed
        """
        
        policy = self.decision_policies.get(decision_type)
        if not policy:
            raise ValueError(f"No policy defined for decision type: {decision_type}")
            
        # Evaluate all gates in policy
        gate_results = []
        
        for gate_config in policy.quality_gates:
            gate_result = await self._evaluate_gate(
                gate_config, input_data, context
            )
            gate_results.append(gate_result)
            
        # Calculate overall verdict
        overall_verdict = self._calculate_overall_verdict(gate_results, policy)
        
        # Calculate confidence score
        confidence_score = self._calculate_confidence_score(gate_results)
        
        # Determine escalation
        escalation_reason = None
        if overall_verdict == VerdictType.ESCALATE:
            escalation_reason = self._identify_escalation_reason(gate_results)
            
        # Create immutable decision record
        decision_record = DecisionRecord(
            decision_id=self._generate_decision_id(),
            timestamp=datetime.now(UTC),
            input_data=input_data,
            gate_results=gate_results,
            overall_verdict=overall_verdict,
            confidence_score=confidence_score,
            evidence_basis=self._compile_evidence_basis(gate_results),
            escalation_reason=escalation_reason,
            human_verifier=context.human_verifier,
            agent_version=context.agent_version,
            policy_version=policy.version,
            data_lineage=context.data_lineage
        )
        
        # Store in audit trail
        await self.audit_store.append_decision(decision_record)
        
        # Handle escalation if needed
        if overall_verdict == VerdictType.ESCALATE and escalation_reason:
            await self._handle_escalation(decision_record, escalation_reason)
            
        return decision_record
        
    def _calculate_overall_verdict(self, 
                                 gate_results: List[DecisionGate],
                                 policy: DecisionPolicy) -> VerdictType:
        """
        Calculate overall verdict from individual gate results.
        
        Policy types:
        - ALL_GATES_MUST_PASS: Conservative - any FAIL fails overall
        - MAJORITY_GATES: Democratic - majority vote wins
        - WEIGHTED_GATES: Each gate has weight in final decision
        - CRITICAL_GATES: Some gates are mandatory, others advisory
        """
        
        if policy.verdict_logic == "ALL_GATES_MUST_PASS":
            # Conservative approach - any gate failure fails the decision
            if any(g.verdict == VerdictType.FAIL for g in gate_results):
                return VerdictType.FAIL
            elif any(g.verdict == VerdictType.DEFER for g in gate_results):
                return VerdictType.DEFER
            else:
                return VerdictType.PASS
                
        elif policy.verdict_logic == "MAJORITY_GATES":
            # Democratic approach - majority vote
            pass_count = sum(1 for g in gate_results if g.verdict == VerdictType.PASS)
            fail_count = sum(1 for g in gate_results if g.verdict == VerdictType.FAIL)
            defer_count = sum(1 for g in gate_results if g.verdict == VerdictType.DEFER)
            
            if pass_count > fail_count and pass_count > defer_count:
                return VerdictType.PASS
            elif fail_count > pass_count and fail_count > defer_count:
                return VerdictType.FAIL
            else:
                return VerdictType.DEFER
                
        elif policy.verdict_logic == "CRITICAL_GATES":
            # Some gates are critical, others advisory
            critical_gates = [g for g in gate_results if g.gate_id in policy.critical_gate_ids]
            
            # All critical gates must pass
            if any(g.verdict == VerdictType.FAIL for g in critical_gates):
                return VerdictType.FAIL
            elif any(g.verdict == VerdictType.DEFER for g in critical_gates):
                return VerdictType.DEFER
            else:
                return VerdictType.PASS
                
        else:
            raise ValueError(f"Unknown verdict logic: {policy.verdict_logic}")
```

### 2. Statistical Confidence Framework

```python
import scipy.stats as stats
import numpy as np
from typing import Tuple

class StatisticalDecisionFramework:
    """Statistical methods for decision confidence calculation."""
    
    @staticmethod
    def wilson_confidence_interval(successes: int, 
                                 total: int, 
                                 confidence: float = 0.99) -> Tuple[float, float]:
        """
        Calculate Wilson score confidence interval for binomial proportion.
        
        More robust than normal approximation for small samples.
        """
        if total == 0:
            return (0.0, 1.0)
            
        z = stats.norm.ppf((1 + confidence) / 2)
        p = successes / total
        
        denominator = 1 + z**2 / total
        center = (p + z**2 / (2 * total)) / denominator
        margin = z * np.sqrt(p * (1 - p) / total + z**2 / (4 * total**2)) / denominator
        
        lower = max(0, center - margin)
        upper = min(1, center + margin)
        
        return (lower, upper)
    
    @staticmethod
    def sequential_probability_ratio_test(observations: List[bool],
                                        null_error_rate: float,
                                        alt_error_rate: float,
                                        alpha: float = 0.01,
                                        beta: float = 0.01) -> Tuple[str, float]:
        """
        Sequential testing to reach decision as fast as possible.
        
        Returns:
            - "ACCEPT_NULL": Error rate is acceptable (null_error_rate)
            - "REJECT_NULL": Error rate exceeds threshold (alt_error_rate)
            - "CONTINUE": Need more evidence
        """
        
        if not observations:
            return ("CONTINUE", 0.0)
            
        # Calculate log likelihood ratio
        successes = sum(observations)
        failures = len(observations) - successes
        
        if null_error_rate == 0 or alt_error_rate == 1:
            # Degenerate cases
            return ("CONTINUE", 0.0)
            
        log_lr = (successes * np.log(alt_error_rate / null_error_rate) +
                 failures * np.log((1 - alt_error_rate) / (1 - null_error_rate)))
        
        # Decision thresholds
        upper_threshold = np.log((1 - beta) / alpha)
        lower_threshold = np.log(beta / (1 - alpha))
        
        if log_lr >= upper_threshold:
            return ("REJECT_NULL", np.exp(log_lr))
        elif log_lr <= lower_threshold:
            return ("ACCEPT_NULL", np.exp(log_lr))
        else:
            return ("CONTINUE", np.exp(log_lr))
            
    @staticmethod
    def bayesian_posterior_update(prior_alpha: float,
                                prior_beta: float,
                                new_successes: int,
                                new_trials: int) -> Tuple[float, float]:
        """
        Update Bayesian posterior for error rate estimation.
        
        Uses Beta-Binomial conjugate prior for clean updates.
        """
        posterior_alpha = prior_alpha + new_successes
        posterior_beta = prior_beta + (new_trials - new_successes)
        
        return (posterior_alpha, posterior_beta)
        
    @staticmethod
    def calculate_credible_interval(alpha: float, 
                                  beta: float,
                                  credibility: float = 0.99) -> Tuple[float, float]:
        """Calculate Bayesian credible interval for error rate."""
        
        tail_prob = (1 - credibility) / 2
        
        lower = stats.beta.ppf(tail_prob, alpha, beta)
        upper = stats.beta.ppf(1 - tail_prob, alpha, beta)
        
        return (lower, upper)

class ContinuousMonitoringEngine:
    """Continuous monitoring with automatic escalation."""
    
    def __init__(self):
        self.monitoring_state: Dict[str, MonitoringState] = {}
        self.alert_handlers: List[callable] = []
        
    async def update_monitoring_state(self,
                                    decision_stream_id: str,
                                    new_decision: DecisionRecord) -> MonitoringAlert:
        """
        Update continuous monitoring state with new decision.
        
        Returns alert if escalation needed.
        """
        
        state = self.monitoring_state.get(decision_stream_id, MonitoringState())
        
        # Update evidence accumulation
        state.total_decisions += 1
        
        if new_decision.overall_verdict == VerdictType.FAIL:
            state.failure_count += 1
            
        # Update statistical measures
        state.current_error_rate = state.failure_count / state.total_decisions
        
        # Calculate statistical confidence
        lower_bound, upper_bound = StatisticalDecisionFramework.wilson_confidence_interval(
            state.failure_count, state.total_decisions, confidence=0.99
        )
        
        state.confidence_lower_bound = lower_bound
        state.confidence_upper_bound = upper_bound
        
        # Check for drift using CUSUM
        drift_detected = self._detect_drift_cusum(state, new_decision)
        
        # Determine if alert needed
        alert = None
        
        if upper_bound > state.error_rate_threshold:
            alert = MonitoringAlert(
                alert_type="ERROR_RATE_EXCEEDED",
                message=f"Error rate {state.current_error_rate:.3f} with 99% confidence above threshold {state.error_rate_threshold}",
                severity="HIGH",
                evidence=state.to_dict()
            )
            
        elif drift_detected:
            alert = MonitoringAlert(
                alert_type="BEHAVIORAL_DRIFT",
                message="Behavioral drift detected in decision confidence patterns",
                severity="MEDIUM", 
                evidence=state.to_dict()
            )
            
        # Update state
        self.monitoring_state[decision_stream_id] = state
        
        return alert
        
    def _detect_drift_cusum(self, 
                           state: MonitoringState, 
                           new_decision: DecisionRecord) -> bool:
        """
        Detect behavioral drift using CUSUM algorithm.
        
        Monitors confidence score distribution for changes.
        """
        
        # Add new confidence score to history
        state.confidence_history.append(new_decision.confidence_score)
        
        # Keep only recent window (e.g., last 1000 decisions)
        if len(state.confidence_history) > 1000:
            state.confidence_history = state.confidence_history[-1000:]
            
        # Need sufficient history for drift detection
        if len(state.confidence_history) < 100:
            return False
            
        # Calculate CUSUM statistic
        baseline_mean = np.mean(state.confidence_history[:50])  # First 50 as baseline
        current_window = state.confidence_history[-50:]  # Last 50 for comparison
        
        # Detect shift in mean confidence
        shift_threshold = 0.05  # 5% shift threshold
        cusum_threshold = 5.0   # CUSUM decision threshold
        
        cusum_stat = 0
        for score in current_window:
            cusum_stat = max(0, cusum_stat + (score - baseline_mean) - shift_threshold)
            
        return cusum_stat > cusum_threshold
```

### 3. Audit Trail & Governance

```python
from abc import ABC, abstractmethod

class AuditStorePort(ABC):
    """Port for audit trail storage with compliance requirements."""
    
    @abstractmethod
    async def append_decision(self, decision: DecisionRecord) -> str:
        """Store decision in immutable audit trail."""
        pass
        
    @abstractmethod 
    async def query_decisions(self, 
                            query: DecisionQuery) -> List[DecisionRecord]:
        """Query decisions for audit/compliance purposes."""
        pass
        
    @abstractmethod
    async def generate_compliance_report(self, 
                                       report_config: ComplianceReportConfig) -> ComplianceReport:
        """Generate regulatory compliance report."""
        pass

class GovernanceFramework:
    """Framework for decision governance and policy management."""
    
    def __init__(self):
        self.policy_store: PolicyStorePort = None
        self.audit_store: AuditStorePort = None
        self.notification_service: NotificationService = None
        
    async def evaluate_policy_compliance(self,
                                       decisions: List[DecisionRecord],
                                       policy_id: str) -> PolicyComplianceReport:
        """
        Evaluate set of decisions against governance policy.
        
        Returns comprehensive compliance assessment.
        """
        
        policy = await self.policy_store.get_policy(policy_id)
        
        compliance_results = []
        
        for decision in decisions:
            # Check each governance rule
            rule_results = []
            
            for rule in policy.governance_rules:
                rule_result = await self._evaluate_governance_rule(decision, rule)
                rule_results.append(rule_result)
                
            compliance_results.append(PolicyComplianceResult(
                decision_id=decision.decision_id,
                policy_id=policy_id,
                compliant=all(r.passed for r in rule_results),
                rule_results=rule_results
            ))
            
        # Calculate overall compliance metrics
        total_decisions = len(compliance_results)
        compliant_decisions = sum(1 for r in compliance_results if r.compliant)
        compliance_rate = compliant_decisions / total_decisions if total_decisions > 0 else 0
        
        return PolicyComplianceReport(
            policy_id=policy_id,
            evaluation_period=(min(d.timestamp for d in decisions), 
                             max(d.timestamp for d in decisions)),
            total_decisions=total_decisions,
            compliant_decisions=compliant_decisions,
            compliance_rate=compliance_rate,
            detailed_results=compliance_results,
            violations=[r for r in compliance_results if not r.compliant]
        )
        
    async def _evaluate_governance_rule(self, 
                                      decision: DecisionRecord,
                                      rule: GovernanceRule) -> RuleEvaluationResult:
        """Evaluate single governance rule against decision."""
        
        if rule.rule_type == "HUMAN_VERIFICATION_REQUIRED":
            # Check if high-stakes decisions have human verification
            if decision.confidence_score < rule.confidence_threshold:
                passed = decision.human_verifier is not None
                message = "Human verification required for low-confidence decisions"
                
        elif rule.rule_type == "STATISTICAL_SIGNIFICANCE":
            # Check if decision has sufficient statistical evidence
            min_evidence = rule.minimum_evidence_count
            total_evidence = sum(g.evidence_count for g in decision.gate_results)
            passed = total_evidence >= min_evidence
            message = f"Requires {min_evidence} evidence points, found {total_evidence}"
            
        elif rule.rule_type == "DUAL_VERIFICATION":
            # Check if critical gates have independent verification
            critical_gates = [g for g in decision.gate_results 
                            if g.gate_id in rule.critical_gate_ids]
            passed = all(g.confidence_level >= 0.95 for g in critical_gates)
            message = "Critical gates must have 95%+ confidence"
            
        else:
            passed = False
            message = f"Unknown rule type: {rule.rule_type}"
            
        return RuleEvaluationResult(
            rule_id=rule.rule_id,
            passed=passed,
            message=message,
            evidence={"decision_id": decision.decision_id}
        )

class ComplianceReportGenerator:
    """Generate compliance reports for regulatory requirements."""
    
    async def generate_oia_transparency_report(self, 
                                             agent_id: str,
                                             period: DateRange) -> OIATransparencyReport:
        """
        Generate Official Information Act transparency report.
        
        For New Zealand government agencies requiring OIA compliance.
        """
        
        # Query all decisions in period
        decisions = await self.audit_store.query_decisions(
            DecisionQuery(
                agent_id=agent_id,
                date_range=period,
                include_evidence=True
            )
        )
        
        # Calculate summary statistics
        total_decisions = len(decisions)
        human_verified = sum(1 for d in decisions if d.human_verifier)
        error_rate = sum(1 for d in decisions if d.overall_verdict == VerdictType.FAIL) / total_decisions
        
        # Calculate confidence intervals
        lower_bound, upper_bound = StatisticalDecisionFramework.wilson_confidence_interval(
            sum(1 for d in decisions if d.overall_verdict == VerdictType.FAIL),
            total_decisions,
            confidence=0.99
        )
        
        return OIATransparencyReport(
            agent_id=agent_id,
            reporting_period=period,
            total_decisions=total_decisions,
            human_verified_count=human_verified,
            human_verification_rate=human_verified / total_decisions,
            error_rate=error_rate,
            error_rate_confidence_interval=(lower_bound, upper_bound),
            statistical_summary=self._generate_statistical_summary(decisions),
            audit_trail_available=True,
            compliance_attestation="All decisions recorded with full audit trail. Statistical proof of quality maintained.",
            next_review_date=period.end_date + timedelta(days=30)
        )
        
    def _generate_statistical_summary(self, 
                                    decisions: List[DecisionRecord]) -> Dict[str, Any]:
        """Generate statistical summary for compliance reporting."""
        
        confidence_scores = [d.confidence_score for d in decisions]
        evidence_counts = [sum(g.evidence_count for g in d.gate_results) for d in decisions]
        
        return {
            "confidence_distribution": {
                "mean": np.mean(confidence_scores),
                "std": np.std(confidence_scores),
                "min": min(confidence_scores),
                "max": max(confidence_scores),
                "percentiles": {
                    "p25": np.percentile(confidence_scores, 25),
                    "p50": np.percentile(confidence_scores, 50),
                    "p75": np.percentile(confidence_scores, 75),
                    "p95": np.percentile(confidence_scores, 95)
                }
            },
            "evidence_distribution": {
                "mean": np.mean(evidence_counts),
                "min": min(evidence_counts),
                "max": max(evidence_counts),
                "total": sum(evidence_counts)
            },
            "verdict_distribution": {
                "PASS": sum(1 for d in decisions if d.overall_verdict == VerdictType.PASS),
                "FAIL": sum(1 for d in decisions if d.overall_verdict == VerdictType.FAIL), 
                "DEFER": sum(1 for d in decisions if d.overall_verdict == VerdictType.DEFER),
                "ESCALATE": sum(1 for d in decisions if d.overall_verdict == VerdictType.ESCALATE)
            }
        }
```

## Quality Standards

**Decision Architecture Excellence:**
- [ ] Every decision has statistical confidence bounds
- [ ] Full audit trail from input to verdict with evidence
- [ ] Multiple quality gates with clear pass/fail criteria
- [ ] Escalation procedures for edge cases and conflicts
- [ ] Continuous monitoring with drift detection
- [ ] Compliance reporting for regulatory requirements

**Statistical Rigor Standards:**
- [ ] Wilson score intervals for robust confidence calculation  
- [ ] Sequential testing for fastest decision-making
- [ ] Bayesian updating for incorporating new evidence
- [ ] CUSUM drift detection for behavioral monitoring
- [ ] Multiple hypothesis testing corrections where applicable

Remember: Decision architecture is infrastructure that enables trustworthy AI at scale. Design it for transparency, accountability, and regulatory compliance from day one.
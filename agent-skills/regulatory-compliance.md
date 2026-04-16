---
name: regulatory-compliance
description: Design systems that meet regulatory requirements with audit trails, data governance, and compliance frameworks. Use when building systems for regulated industries or government agencies requiring transparency and accountability.
---

# Regulatory Compliance Architecture

## Overview

Build systems that meet regulatory requirements through systematic compliance design, not retrofitted controls. Focus on creating audit trails, data governance, and transparency mechanisms that regulatory bodies require.

**Core principle:** Compliance is architecture, not a checklist. Design systems to be inherently compliant rather than adding compliance as an afterthought.

## Compliance Framework Design

### 1. Regulatory Mapping & Requirements Analysis

```python
from dataclasses import dataclass
from typing import List, Dict, Any, Optional
from enum import Enum
from datetime import datetime, timedelta

class RegulatoryFramework(Enum):
    GDPR = "GDPR"                    # EU General Data Protection Regulation
    CCPA = "CCPA"                    # California Consumer Privacy Act
    HIPAA = "HIPAA"                  # Health Insurance Portability and Accountability Act
    SOX = "SOX"                      # Sarbanes-Oxley Act
    PCI_DSS = "PCI_DSS"              # Payment Card Industry Data Security Standard
    FCA = "FCA"                      # Financial Conduct Authority (UK)
    NIST = "NIST"                    # National Institute of Standards and Technology
    OIA = "OIA"                      # Official Information Act (NZ)
    PRIVACY_ACT_NZ = "PRIVACY_ACT_NZ" # Privacy Act 2020 (New Zealand)

@dataclass
class ComplianceRequirement:
    """Individual regulatory compliance requirement."""
    
    requirement_id: str
    framework: RegulatoryFramework
    category: str  # "data_protection", "audit_trail", "access_control", etc.
    title: str
    description: str
    mandatory: bool
    risk_level: str  # "HIGH", "MEDIUM", "LOW"
    technical_controls: List[str]
    verification_method: str
    evidence_required: List[str]
    
class ComplianceFrameworkMapper:
    """Map system components to regulatory requirements."""
    
    def __init__(self):
        self.requirements_db: Dict[RegulatoryFramework, List[ComplianceRequirement]] = {}
        self._load_regulatory_frameworks()
        
    def _load_regulatory_frameworks(self):
        """Load regulatory framework definitions."""
        
        # GDPR Requirements
        self.requirements_db[RegulatoryFramework.GDPR] = [
            ComplianceRequirement(
                requirement_id="GDPR-ART-17",
                framework=RegulatoryFramework.GDPR,
                category="data_protection",
                title="Right to Erasure (Right to be Forgotten)",
                description="Individuals have the right to have personal data erased without undue delay",
                mandatory=True,
                risk_level="HIGH",
                technical_controls=["data_deletion", "anonymization", "audit_logging"],
                verification_method="technical_audit",
                evidence_required=["deletion_logs", "anonymization_reports", "response_time_metrics"]
            ),
            ComplianceRequirement(
                requirement_id="GDPR-ART-30",
                framework=RegulatoryFramework.GDPR,
                category="audit_trail",
                title="Records of Processing Activities",
                description="Controllers must maintain records of all processing activities",
                mandatory=True,
                risk_level="HIGH",
                technical_controls=["processing_logs", "data_lineage", "purpose_tracking"],
                verification_method="documentation_review",
                evidence_required=["processing_records", "data_flow_diagrams", "purpose_documentation"]
            )
        ]
        
        # Official Information Act (New Zealand)
        self.requirements_db[RegulatoryFramework.OIA] = [
            ComplianceRequirement(
                requirement_id="OIA-SEC-2",
                framework=RegulatoryFramework.OIA,
                category="transparency",
                title="Information Held by Agency",
                description="All information held by agency subject to disclosure unless exempted",
                mandatory=True,
                risk_level="HIGH",
                technical_controls=["structured_logging", "decision_audit_trail", "statistical_reporting"],
                verification_method="audit_trail_review",
                evidence_required=["decision_logs", "statistical_summaries", "retention_policies"]
            ),
            ComplianceRequirement(
                requirement_id="OIA-SEC-18F",
                framework=RegulatoryFramework.OIA,
                category="operational_efficiency", 
                title="Substantial Collation Exception",
                description="May refuse requests requiring substantial collation or research",
                mandatory=False,
                risk_level="MEDIUM",
                technical_controls=["structured_data_storage", "queryable_indices", "automated_reporting"],
                verification_method="operational_review",
                evidence_required=["query_response_times", "structured_data_models", "automation_metrics"]
            )
        ]
        
        # HIPAA Requirements (Healthcare)
        self.requirements_db[RegulatoryFramework.HIPAA] = [
            ComplianceRequirement(
                requirement_id="HIPAA-164-308", 
                framework=RegulatoryFramework.HIPAA,
                category="access_control",
                title="Administrative Safeguards",
                description="Implement administrative safeguards for PHI access",
                mandatory=True,
                risk_level="HIGH",
                technical_controls=["role_based_access", "authentication", "authorization_logging"],
                verification_method="access_audit",
                evidence_required=["access_logs", "role_definitions", "authorization_records"]
            )
        ]
        
    def get_applicable_requirements(self, 
                                  system_components: List[str],
                                  frameworks: List[RegulatoryFramework],
                                  data_types: List[str]) -> List[ComplianceRequirement]:
        """Get compliance requirements applicable to system."""
        
        applicable_requirements = []
        
        for framework in frameworks:
            framework_requirements = self.requirements_db.get(framework, [])
            
            for requirement in framework_requirements:
                # Filter based on system components and data types
                if self._is_requirement_applicable(requirement, system_components, data_types):
                    applicable_requirements.append(requirement)
                    
        return applicable_requirements
        
    def _is_requirement_applicable(self, 
                                 requirement: ComplianceRequirement,
                                 system_components: List[str],
                                 data_types: List[str]) -> bool:
        """Determine if requirement applies to system configuration."""
        
        # Data protection requirements apply if handling personal data
        if requirement.category == "data_protection" and "personal_data" in data_types:
            return True
            
        # Audit trail requirements apply to decision-making systems
        if requirement.category == "audit_trail" and "decision_engine" in system_components:
            return True
            
        # Access control requirements apply to systems with user data
        if requirement.category == "access_control" and any(dt in data_types for dt in ["personal_data", "health_data", "financial_data"]):
            return True
            
        # Transparency requirements apply to government systems
        if requirement.category == "transparency" and "government_agency" in system_components:
            return True
            
        return False

class ComplianceControlImplementation:
    """Implementation patterns for common compliance controls."""
    
    @staticmethod
    def implement_audit_trail(system_name: str) -> Dict[str, Any]:
        """Implement comprehensive audit trail for regulatory compliance."""
        
        return {
            "audit_store": {
                "type": "immutable_log",
                "retention_period": "7_years",  # Common regulatory requirement
                "encryption": "AES-256",
                "integrity_protection": "digital_signatures"
            },
            "logged_events": [
                "user_authentication",
                "data_access",
                "data_modification", 
                "decision_made",
                "policy_change",
                "system_configuration_change"
            ],
            "audit_fields": {
                "timestamp": "ISO8601_UTC",
                "user_id": "authenticated_user_identifier",
                "action": "structured_action_type",
                "resource": "affected_resource_identifier",
                "outcome": "success_or_failure_indicator",
                "ip_address": "source_ip_for_network_events",
                "session_id": "session_tracking_identifier"
            },
            "compliance_reporting": {
                "automated_reports": True,
                "report_frequency": "monthly",
                "retention_verification": "quarterly"
            }
        }
        
    @staticmethod
    def implement_data_protection_controls() -> Dict[str, Any]:
        """Implement GDPR/privacy law data protection controls."""
        
        return {
            "data_classification": {
                "personal_data_tagging": True,
                "sensitivity_levels": ["public", "internal", "confidential", "restricted"],
                "automated_detection": "PII_scanning_algorithms"
            },
            "consent_management": {
                "consent_capture": "explicit_opt_in",
                "consent_storage": "cryptographically_signed_records",
                "consent_withdrawal": "immediate_processing_halt",
                "consent_audit": "full_consent_lifecycle_tracking"
            },
            "data_subject_rights": {
                "right_of_access": "automated_data_export",
                "right_to_rectification": "data_correction_workflows",
                "right_to_erasure": "secure_deletion_with_verification",
                "data_portability": "structured_data_export_formats"
            },
            "privacy_by_design": {
                "data_minimization": "collect_only_necessary_data",
                "purpose_limitation": "use_data_only_for_stated_purpose",
                "storage_limitation": "automated_retention_and_deletion",
                "pseudonymization": "reversible_data_anonymization"
            }
        }
        
    @staticmethod
    def implement_financial_compliance_controls() -> Dict[str, Any]:
        """Implement SOX/financial regulatory compliance controls."""
        
        return {
            "segregation_of_duties": {
                "approval_workflows": "multi_person_approval_for_critical_transactions",
                "role_separation": "no_single_person_complete_control",
                "oversight_controls": "independent_review_processes"
            },
            "financial_reporting": {
                "automated_controls": "system_enforced_business_rules",
                "manual_controls": "human_review_checkpoints", 
                "control_testing": "regular_control_effectiveness_testing",
                "exception_reporting": "automated_anomaly_detection"
            },
            "change_management": {
                "change_approval": "formal_change_request_process",
                "change_testing": "comprehensive_testing_before_production",
                "change_documentation": "complete_change_audit_trail",
                "rollback_procedures": "tested_rollback_capabilities"
            }
        }
```

### 2. Compliance Monitoring & Reporting

```python
import asyncio
from typing import AsyncIterator
from dataclasses import asdict

class ComplianceMonitor:
    """Real-time compliance monitoring and alerting."""
    
    def __init__(self):
        self.compliance_rules: List[ComplianceRule] = []
        self.violation_handlers: List[callable] = []
        self.audit_store: AuditStorePort = None
        
    async def monitor_compliance_continuously(self, 
                                           data_stream: AsyncIterator[SystemEvent]) -> None:
        """
        Continuously monitor system events for compliance violations.
        """
        
        async for event in data_stream:
            # Check event against all compliance rules
            violations = await self._check_compliance_rules(event)
            
            if violations:
                await self._handle_compliance_violations(event, violations)
                
            # Update compliance metrics
            await self._update_compliance_metrics(event, violations)
            
    async def _check_compliance_rules(self, 
                                    event: SystemEvent) -> List[ComplianceViolation]:
        """Check event against all active compliance rules."""
        
        violations = []
        
        for rule in self.compliance_rules:
            if rule.applies_to_event(event):
                violation = await rule.evaluate(event)
                
                if violation:
                    violations.append(violation)
                    
        return violations
        
    async def _handle_compliance_violations(self, 
                                          event: SystemEvent,
                                          violations: List[ComplianceViolation]) -> None:
        """Handle detected compliance violations."""
        
        for violation in violations:
            # Log violation for audit trail
            await self.audit_store.log_compliance_event({
                "event_type": "compliance_violation",
                "violation_id": violation.violation_id,
                "rule_id": violation.rule_id,
                "severity": violation.severity,
                "event_id": event.event_id,
                "timestamp": datetime.now(UTC).isoformat(),
                "details": violation.details
            })
            
            # Trigger violation handlers based on severity
            if violation.severity == "CRITICAL":
                # Immediate escalation for critical violations
                await self._escalate_critical_violation(violation)
                
            elif violation.severity == "HIGH":
                # Alert compliance team
                await self._alert_compliance_team(violation)
                
            # Apply automatic remediation if configured
            if violation.auto_remediation:
                await self._apply_auto_remediation(violation, event)

class ComplianceRule:
    """Individual compliance rule for real-time monitoring."""
    
    def __init__(self, 
                 rule_id: str,
                 framework: RegulatoryFramework,
                 description: str,
                 evaluation_logic: callable):
        self.rule_id = rule_id
        self.framework = framework
        self.description = description
        self.evaluation_logic = evaluation_logic
        
    def applies_to_event(self, event: SystemEvent) -> bool:
        """Determine if rule applies to given event."""
        return True  # Base implementation - override in subclasses
        
    async def evaluate(self, event: SystemEvent) -> Optional[ComplianceViolation]:
        """Evaluate event against compliance rule."""
        return await self.evaluation_logic(event)

# Specific compliance rules
class GDPRDataRetentionRule(ComplianceRule):
    """GDPR data retention compliance rule."""
    
    def __init__(self):
        super().__init__(
            rule_id="GDPR_RETENTION_CHECK",
            framework=RegulatoryFramework.GDPR,
            description="Ensure personal data is not retained beyond legal basis",
            evaluation_logic=self._check_retention_compliance
        )
        self.max_retention_days = 2555  # 7 years default
        
    def applies_to_event(self, event: SystemEvent) -> bool:
        """Apply to events involving personal data storage."""
        return (event.event_type == "data_stored" and 
                event.data_classification == "personal_data")
                
    async def _check_retention_compliance(self, event: SystemEvent) -> Optional[ComplianceViolation]:
        """Check if data retention violates GDPR requirements."""
        
        # Check if data has exceeded retention period
        if hasattr(event, 'data_created_date'):
            retention_days = (datetime.now(UTC) - event.data_created_date).days
            
            if retention_days > self.max_retention_days:
                return ComplianceViolation(
                    violation_id=f"GDPR_RETENTION_{event.event_id}",
                    rule_id=self.rule_id,
                    severity="HIGH",
                    message=f"Personal data retained for {retention_days} days, exceeds {self.max_retention_days} day limit",
                    details={
                        "data_id": event.data_id,
                        "retention_days": retention_days,
                        "max_allowed_days": self.max_retention_days
                    },
                    auto_remediation="schedule_data_deletion"
                )
                
        return None

class OIATransparencyRule(ComplianceRule):
    """Official Information Act transparency compliance rule."""
    
    def __init__(self):
        super().__init__(
            rule_id="OIA_TRANSPARENCY_CHECK",
            framework=RegulatoryFramework.OIA,
            description="Ensure government decisions have adequate audit trail",
            evaluation_logic=self._check_transparency_compliance
        )
        
    def applies_to_event(self, event: SystemEvent) -> bool:
        """Apply to government decision events."""
        return (event.event_type == "decision_made" and
                event.context.get('agency_type') == 'government')
                
    async def _check_transparency_compliance(self, event: SystemEvent) -> Optional[ComplianceViolation]:
        """Check if decision has adequate transparency."""
        
        required_fields = ['decision_basis', 'evidence_count', 'human_verifier', 'statistical_confidence']
        missing_fields = []
        
        for field in required_fields:
            if field not in event.details:
                missing_fields.append(field)
                
        if missing_fields:
            return ComplianceViolation(
                violation_id=f"OIA_TRANSPARENCY_{event.event_id}",
                rule_id=self.rule_id,
                severity="MEDIUM",
                message=f"Government decision missing required transparency fields: {missing_fields}",
                details={
                    "decision_id": event.details.get('decision_id'),
                    "missing_fields": missing_fields,
                    "oia_compliance": False
                },
                auto_remediation="enhance_decision_logging"
            )
            
        return None

class ComplianceReportGenerator:
    """Generate regulatory compliance reports."""
    
    def __init__(self, audit_store: AuditStorePort):
        self.audit_store = audit_store
        
    async def generate_gdpr_compliance_report(self, 
                                            organization_id: str,
                                            reporting_period: DateRange) -> GDPRComplianceReport:
        """Generate GDPR compliance report for regulatory submission."""
        
        # Query all data processing activities
        processing_activities = await self.audit_store.query_events({
            "event_type": "data_processing",
            "date_range": reporting_period,
            "organization_id": organization_id
        })
        
        # Analyze data subject requests
        data_subject_requests = await self.audit_store.query_events({
            "event_type": "data_subject_request",
            "date_range": reporting_period,
            "organization_id": organization_id
        })
        
        # Calculate compliance metrics
        total_requests = len(data_subject_requests)
        fulfilled_within_30_days = sum(
            1 for req in data_subject_requests
            if req.response_time_days <= 30
        )
        
        compliance_rate = fulfilled_within_30_days / total_requests if total_requests > 0 else 1.0
        
        # Check for violations
        violations = await self.audit_store.query_events({
            "event_type": "compliance_violation",
            "violation_framework": "GDPR",
            "date_range": reporting_period,
            "organization_id": organization_id
        })
        
        return GDPRComplianceReport(
            organization_id=organization_id,
            reporting_period=reporting_period,
            processing_activities_count=len(processing_activities),
            data_subject_requests_count=total_requests,
            requests_fulfilled_on_time=fulfilled_within_30_days,
            compliance_rate=compliance_rate,
            violations_count=len(violations),
            violations_resolved=sum(1 for v in violations if v.status == "resolved"),
            data_breaches_reported=0,  # Would query breach events
            privacy_impact_assessments=await self._count_privacy_assessments(organization_id, reporting_period),
            recommendation="COMPLIANT" if compliance_rate >= 0.95 and len(violations) == 0 else "NEEDS_ATTENTION"
        )
        
    async def generate_oia_transparency_report(self,
                                             agency_id: str,
                                             reporting_period: DateRange) -> OIATransparencyReport:
        """Generate OIA transparency report for government agency."""
        
        # Query all AI agent decisions
        agent_decisions = await self.audit_store.query_events({
            "event_type": "agent_decision",
            "date_range": reporting_period,
            "agency_id": agency_id
        })
        
        # Analyze transparency completeness
        decisions_with_audit_trail = sum(
            1 for decision in agent_decisions
            if all(field in decision.details for field in ['evidence_count', 'statistical_confidence', 'human_verifier'])
        )
        
        transparency_rate = decisions_with_audit_trail / len(agent_decisions) if agent_decisions else 1.0
        
        # Query OIA requests received
        oia_requests = await self.audit_store.query_events({
            "event_type": "oia_request",
            "date_range": reporting_period,
            "agency_id": agency_id
        })
        
        # Calculate response metrics
        responses_within_20_days = sum(
            1 for req in oia_requests
            if req.response_time_days <= 20  # OIA requirement
        )
        
        substantial_collation_exemptions = sum(
            1 for req in oia_requests
            if "substantial_collation" in req.exemption_reasons
        )
        
        return OIATransparencyReport(
            agency_id=agency_id,
            reporting_period=reporting_period,
            total_agent_decisions=len(agent_decisions),
            decisions_with_audit_trail=decisions_with_audit_trail,
            transparency_rate=transparency_rate,
            oia_requests_received=len(oia_requests),
            responses_within_timeframe=responses_within_20_days,
            substantial_collation_exemptions=substantial_collation_exemptions,
            structured_data_percentage=self._calculate_structured_data_percentage(agent_decisions),
            statistical_summaries_available=True,
            recommendation="OIA_COMPLIANT" if transparency_rate >= 0.95 else "IMPROVE_AUDIT_TRAILS"
        )

class RegulatoryAuditPreparation:
    """Prepare for regulatory audits and inspections."""
    
    def __init__(self):
        self.evidence_collector = EvidenceCollector()
        self.compliance_assessor = ComplianceAssessor()
        
    async def prepare_audit_package(self, 
                                  framework: RegulatoryFramework,
                                  scope: AuditScope) -> AuditPreparationPackage:
        """Prepare comprehensive audit package for regulators."""
        
        # Collect all relevant evidence
        evidence_package = await self.evidence_collector.collect_regulatory_evidence(
            framework, scope
        )
        
        # Assess current compliance posture
        compliance_assessment = await self.compliance_assessor.assess_compliance(
            framework, scope
        )
        
        # Generate executive summary
        executive_summary = self._generate_executive_summary(
            framework, compliance_assessment
        )
        
        # Prepare technical documentation
        technical_docs = await self._prepare_technical_documentation(
            framework, evidence_package
        )
        
        # Identify potential gaps or concerns
        risk_assessment = await self._conduct_pre_audit_risk_assessment(
            framework, compliance_assessment
        )
        
        return AuditPreparationPackage(
            framework=framework,
            scope=scope,
            executive_summary=executive_summary,
            compliance_assessment=compliance_assessment,
            evidence_package=evidence_package,
            technical_documentation=technical_docs,
            risk_assessment=risk_assessment,
            preparation_date=datetime.now(UTC),
            validity_period=timedelta(days=90)  # Refresh quarterly
        )
        
    def _generate_executive_summary(self, 
                                  framework: RegulatoryFramework,
                                  assessment: ComplianceAssessment) -> str:
        """Generate executive summary for regulatory audit."""
        
        return f"""
        REGULATORY COMPLIANCE EXECUTIVE SUMMARY
        Framework: {framework.value}
        
        COMPLIANCE POSTURE:
        - Overall Compliance Rate: {assessment.overall_compliance_rate:.1%}
        - Critical Requirements Met: {assessment.critical_requirements_met}/{assessment.total_critical_requirements}
        - Outstanding Violations: {assessment.outstanding_violations}
        - Last Assessment Date: {assessment.assessment_date.strftime('%Y-%m-%d')}
        
        KEY STRENGTHS:
        - Comprehensive audit trail implementation
        - Automated compliance monitoring
        - Statistical evidence for decision quality
        - Proactive violation detection and remediation
        
        AREAS FOR ATTENTION:
        {chr(10).join(f"- {item}" for item in assessment.improvement_areas)}
        
        REGULATORY READINESS: {'AUDIT_READY' if assessment.overall_compliance_rate >= 0.95 else 'NEEDS_IMPROVEMENT'}
        """
```

### 3. Privacy Engineering & Data Governance

```python
class PrivacyEngineeringFramework:
    """Privacy-by-design implementation framework."""
    
    def __init__(self):
        self.data_catalog = DataCatalog()
        self.privacy_controls = PrivacyControlRegistry()
        
    def implement_privacy_by_design(self, 
                                  system_spec: SystemSpecification) -> PrivacyImplementationPlan:
        """Generate privacy-by-design implementation plan."""
        
        # Analyze data flows for privacy implications
        data_flow_analysis = self._analyze_data_flows(system_spec)
        
        # Apply privacy principles
        privacy_controls = []
        
        # 1. Data Minimization
        if data_flow_analysis.collects_personal_data:
            privacy_controls.append(
                PrivacyControl(
                    control_type="DATA_MINIMIZATION",
                    implementation="collect_only_necessary_fields",
                    technical_measures=[
                        "field_level_consent",
                        "purpose_limitation_enforcement",
                        "automated_data_retention"
                    ]
                )
            )
            
        # 2. Purpose Limitation
        privacy_controls.append(
            PrivacyControl(
                control_type="PURPOSE_LIMITATION", 
                implementation="use_data_only_for_stated_purpose",
                technical_measures=[
                    "purpose_tagging",
                    "usage_monitoring",
                    "purpose_violation_detection"
                ]
            )
        )
        
        # 3. Transparency
        privacy_controls.append(
            PrivacyControl(
                control_type="TRANSPARENCY",
                implementation="provide_clear_privacy_information",
                technical_measures=[
                    "privacy_notice_automation",
                    "data_processing_logs",
                    "subject_access_automation"
                ]
            )
        )
        
        # 4. Security 
        privacy_controls.append(
            PrivacyControl(
                control_type="SECURITY",
                implementation="protect_data_throughout_lifecycle",
                technical_measures=[
                    "encryption_at_rest",
                    "encryption_in_transit",
                    "access_logging",
                    "secure_deletion"
                ]
            )
        )
        
        return PrivacyImplementationPlan(
            system_id=system_spec.system_id,
            privacy_controls=privacy_controls,
            data_protection_impact_assessment=self._conduct_dpia(system_spec),
            privacy_notice_requirements=self._generate_privacy_notice_requirements(system_spec),
            subject_rights_implementation=self._design_subject_rights_implementation(system_spec)
        )

# Data governance for regulatory compliance
class DataGovernanceFramework:
    """Comprehensive data governance for regulatory compliance."""
    
    def __init__(self):
        self.data_lineage_tracker = DataLineageTracker()
        self.classification_engine = DataClassificationEngine()
        
    async def implement_data_governance(self, 
                                      organization_config: OrganizationConfig) -> DataGovernancePlan:
        """Implement comprehensive data governance program."""
        
        # 1. Data Discovery and Classification
        data_inventory = await self._discover_and_classify_data(organization_config)
        
        # 2. Data Lineage Mapping
        lineage_map = await self._map_data_lineage(data_inventory)
        
        # 3. Policy Implementation
        governance_policies = self._design_governance_policies(organization_config.regulatory_requirements)
        
        # 4. Access Control Framework
        access_framework = self._design_access_control_framework(data_inventory)
        
        # 5. Monitoring and Compliance
        monitoring_framework = self._design_monitoring_framework(governance_policies)
        
        return DataGovernancePlan(
            data_inventory=data_inventory,
            lineage_mapping=lineage_map,
            governance_policies=governance_policies,
            access_control=access_framework,
            monitoring_framework=monitoring_framework,
            compliance_reporting=self._design_compliance_reporting(organization_config.regulatory_requirements)
        )
```

## Quality Standards

**Regulatory Excellence:**
- [ ] Complete mapping of applicable regulatory requirements
- [ ] Automated compliance monitoring with real-time alerting
- [ ] Comprehensive audit trails for all regulated activities
- [ ] Privacy-by-design implementation in all data processing
- [ ] Regular compliance assessments and gap analysis
- [ ] Audit-ready documentation and evidence packages

**Compliance Architecture:**
- [ ] Immutable audit logs with cryptographic integrity
- [ ] Role-based access controls with principle of least privilege
- [ ] Data classification and handling procedures
- [ ] Incident response procedures for compliance violations
- [ ] Regular compliance training and awareness programs
- [ ] Third-party vendor compliance verification

Remember: Regulatory compliance is about building trust through systematic transparency and accountability. Design compliance into the architecture from day one rather than retrofitting controls.
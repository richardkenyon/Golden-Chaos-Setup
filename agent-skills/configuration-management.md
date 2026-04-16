---
name: configuration-management
description: Manage agent configurations, behavior rules, and system settings across environments. Use when setting up agent behavior, standardizing team configurations, or deploying agent systems.
---

# Configuration Management for Agent Systems

## Overview

Systematically manage agent configurations, behavior rules, and deployment settings to ensure consistent behavior across environments while enabling customization for specific contexts.

**Core principle:** Configuration is code - version it, test it, and deploy it systematically. Agent behavior should be predictable and reproducible across environments.

## Configuration Architecture

### 1. Hierarchical Configuration System

```python
import os
import yaml
import json
from pathlib import Path
from typing import Dict, Any, Optional, List
from dataclasses import dataclass, asdict
from abc import ABC, abstractmethod

@dataclass
class AgentConfiguration:
    """Core agent configuration structure."""
    
    # Identity and behavior
    agent_id: str
    agent_type: str
    golden_chaos_k: float = 0.618  # Operating point
    safe_zone_bounds: tuple = (0.382, 0.809)
    
    # Operational settings
    max_iterations: int = 100
    timeout_seconds: int = 300
    retry_attempts: int = 3
    
    # Skills and capabilities
    enabled_skills: List[str] = None
    skill_priority: Dict[str, int] = None
    
    # Integration settings
    api_endpoints: Dict[str, str] = None
    authentication: Dict[str, str] = None
    rate_limits: Dict[str, int] = None
    
    # Quality gates
    quality_thresholds: Dict[str, float] = None
    validation_rules: List[str] = None
    
    def __post_init__(self):
        """Initialize default values."""
        if self.enabled_skills is None:
            self.enabled_skills = []
        if self.skill_priority is None:
            self.skill_priority = {}
        if self.api_endpoints is None:
            self.api_endpoints = {}
        if self.authentication is None:
            self.authentication = {}
        if self.rate_limits is None:
            self.rate_limits = {"requests_per_minute": 60}
        if self.quality_thresholds is None:
            self.quality_thresholds = {
                "min_test_coverage": 0.8,
                "max_complexity": 10,
                "max_response_time": 2.0
            }
        if self.validation_rules is None:
            self.validation_rules = []

class ConfigurationManager:
    """Hierarchical configuration management with environment overrides."""
    
    def __init__(self, config_root: Path):
        self.config_root = Path(config_root)
        self.cache: Dict[str, AgentConfiguration] = {}
        
    def load_configuration(self, 
                         agent_id: str,
                         environment: str = "development",
                         overrides: Optional[Dict[str, Any]] = None) -> AgentConfiguration:
        """
        Load configuration with hierarchy: defaults → environment → agent-specific → overrides
        """
        
        cache_key = f"{agent_id}:{environment}"
        if cache_key in self.cache and not overrides:
            return self.cache[cache_key]
            
        # Load configuration layers in order
        config_data = {}
        
        # 1. Default configuration
        default_config = self._load_config_file("default.yml")
        if default_config:
            config_data.update(default_config)
            
        # 2. Environment-specific configuration
        env_config = self._load_config_file(f"environments/{environment}.yml")
        if env_config:
            config_data = self._deep_merge(config_data, env_config)
            
        # 3. Agent-specific configuration
        agent_config = self._load_config_file(f"agents/{agent_id}.yml")
        if agent_config:
            config_data = self._deep_merge(config_data, agent_config)
            
        # 4. Runtime overrides
        if overrides:
            config_data = self._deep_merge(config_data, overrides)
            
        # 5. Environment variable overrides
        env_overrides = self._extract_env_overrides()
        if env_overrides:
            config_data = self._deep_merge(config_data, env_overrides)
            
        # Convert to typed configuration object
        try:
            configuration = AgentConfiguration(**config_data)
            self._validate_configuration(configuration)
            
            self.cache[cache_key] = configuration
            return configuration
            
        except Exception as e:
            raise ConfigurationError(f"Invalid configuration for {agent_id}: {e}")
            
    def _load_config_file(self, relative_path: str) -> Optional[Dict[str, Any]]:
        """Load YAML or JSON configuration file."""
        
        config_path = self.config_root / relative_path
        
        if not config_path.exists():
            return None
            
        try:
            with open(config_path, 'r') as f:
                if config_path.suffix.lower() in ['.yml', '.yaml']:
                    return yaml.safe_load(f)
                elif config_path.suffix.lower() == '.json':
                    return json.load(f)
                else:
                    raise ConfigurationError(f"Unsupported config format: {config_path.suffix}")
                    
        except Exception as e:
            raise ConfigurationError(f"Failed to load {config_path}: {e}")
            
    def _extract_env_overrides(self) -> Dict[str, Any]:
        """Extract configuration from environment variables."""
        
        overrides = {}
        prefix = "AGENT_CONFIG_"
        
        for key, value in os.environ.items():
            if key.startswith(prefix):
                # Convert AGENT_CONFIG_GOLDEN_CHAOS_K to golden_chaos_k
                config_key = key[len(prefix):].lower()
                
                # Handle nested keys (AGENT_CONFIG_RATE_LIMITS__REQUESTS_PER_MINUTE)
                if '__' in config_key:
                    nested_keys = config_key.split('__')
                    nested_dict = overrides
                    
                    for nested_key in nested_keys[:-1]:
                        if nested_key not in nested_dict:
                            nested_dict[nested_key] = {}
                        nested_dict = nested_dict[nested_key]
                        
                    nested_dict[nested_keys[-1]] = self._parse_env_value(value)
                else:
                    overrides[config_key] = self._parse_env_value(value)
                    
        return overrides
        
    def _parse_env_value(self, value: str) -> Any:
        """Parse environment variable value to appropriate type."""
        
        # Boolean values
        if value.lower() in ['true', 'false']:
            return value.lower() == 'true'
            
        # Numeric values
        try:
            if '.' in value:
                return float(value)
            else:
                return int(value)
        except ValueError:
            pass
            
        # JSON values
        if value.startswith('{') or value.startswith('['):
            try:
                return json.loads(value)
            except json.JSONDecodeError:
                pass
                
        # String value
        return value
```

### 2. Configuration Templates & Validation

```yaml
# config/templates/agent-template.yml - Base template for agent configuration
agent_id: "${AGENT_ID}"
agent_type: "${AGENT_TYPE:-general-purpose}"

# Golden Chaos operating parameters
golden_chaos_k: 0.618
safe_zone_bounds: [0.382, 0.809]

# Operational limits
max_iterations: 100
timeout_seconds: 300
retry_attempts: 3

# Skills configuration
enabled_skills:
  - systematic-debugging
  - test-driven-development
  - technical-documentation
  
skill_priority:
  systematic-debugging: 1
  test-driven-development: 2
  technical-documentation: 3

# Quality gates
quality_thresholds:
  min_test_coverage: 0.8
  max_complexity: 10
  max_response_time: 2.0
  
validation_rules:
  - "golden_chaos_k >= 0.382 and golden_chaos_k <= 0.809"
  - "max_iterations > 0"
  - "timeout_seconds > 0"
  - "len(enabled_skills) > 0"

# Integration settings
api_endpoints:
  primary: "${API_BASE_URL}/api/v1"
  fallback: "${FALLBACK_API_URL}/api/v1"
  
authentication:
  type: "${AUTH_TYPE:-bearer}"
  token: "${API_TOKEN}"
  
rate_limits:
  requests_per_minute: 60
  concurrent_requests: 10
```

```python
class ConfigurationValidator:
    """Validate agent configurations against rules and constraints."""
    
    def __init__(self):
        self.validation_rules = []
        
    def validate_configuration(self, config: AgentConfiguration) -> ValidationResult:
        """Comprehensive configuration validation."""
        
        errors = []
        warnings = []
        
        # Validate Golden Chaos parameters
        if not (config.safe_zone_bounds[0] <= config.golden_chaos_k <= config.safe_zone_bounds[1]):
            errors.append(
                f"golden_chaos_k ({config.golden_chaos_k}) outside safe zone "
                f"{config.safe_zone_bounds}"
            )
            
        # Validate operational limits
        if config.max_iterations <= 0:
            errors.append("max_iterations must be positive")
            
        if config.timeout_seconds <= 0:
            errors.append("timeout_seconds must be positive")
            
        # Validate skills configuration
        if not config.enabled_skills:
            warnings.append("No skills enabled - agent may have limited capabilities")
            
        # Validate skill priorities
        for skill in config.enabled_skills:
            if skill not in config.skill_priority:
                warnings.append(f"Skill '{skill}' has no priority assigned")
                
        # Validate quality thresholds
        coverage_threshold = config.quality_thresholds.get('min_test_coverage', 0)
        if coverage_threshold < 0 or coverage_threshold > 1:
            errors.append("min_test_coverage must be between 0 and 1")
            
        # Validate API configuration
        if not config.api_endpoints:
            warnings.append("No API endpoints configured")
        else:
            for name, url in config.api_endpoints.items():
                if not self._is_valid_url(url):
                    errors.append(f"Invalid API endpoint URL: {name} = {url}")
                    
        # Run custom validation rules
        for rule in config.validation_rules:
            try:
                if not self._evaluate_validation_rule(rule, config):
                    errors.append(f"Validation rule failed: {rule}")
            except Exception as e:
                errors.append(f"Invalid validation rule '{rule}': {e}")
                
        return ValidationResult(
            is_valid=len(errors) == 0,
            errors=errors,
            warnings=warnings
        )
        
    def _evaluate_validation_rule(self, rule: str, config: AgentConfiguration) -> bool:
        """Safely evaluate validation rule expression."""
        
        # Create safe evaluation context with config values
        context = {
            'golden_chaos_k': config.golden_chaos_k,
            'max_iterations': config.max_iterations,
            'timeout_seconds': config.timeout_seconds,
            'enabled_skills': config.enabled_skills,
            'len': len,
            'min': min,
            'max': max
        }
        
        # Only allow safe operations
        allowed_names = set(context.keys())
        
        try:
            # Parse and validate AST for safety
            ast_tree = ast.parse(rule, mode='eval')
            
            for node in ast.walk(ast_tree):
                if isinstance(node, ast.Name) and node.id not in allowed_names:
                    raise ValueError(f"Unsafe name in validation rule: {node.id}")
                elif isinstance(node, (ast.Import, ast.ImportFrom, ast.Call)):
                    if not isinstance(node, ast.Call) or (
                        isinstance(node.func, ast.Name) and 
                        node.func.id not in ['len', 'min', 'max']
                    ):
                        raise ValueError("Imports and unsafe calls not allowed")
                        
            # Evaluate safely
            return eval(compile(ast_tree, '<validation_rule>', 'eval'), {"__builtins__": {}}, context)
            
        except Exception as e:
            raise ValueError(f"Validation rule evaluation failed: {e}")
```

### 3. Environment-Specific Configuration

```yaml
# config/environments/development.yml
golden_chaos_k: 0.65  # Slightly more exploratory in development

# More verbose logging and debugging
quality_thresholds:
  min_test_coverage: 0.7  # Lower threshold for development
  max_complexity: 15      # Allow higher complexity during development
  max_response_time: 5.0  # Longer timeout for debugging

# Development API settings
api_endpoints:
  primary: "http://localhost:8000/api/v1"
  
rate_limits:
  requests_per_minute: 120  # Higher limits for development

# Additional development skills
enabled_skills:
  - systematic-debugging
  - test-driven-development  
  - technical-documentation
  - performance-optimization  # Extra skills for development

---
# config/environments/production.yml
golden_chaos_k: 0.615  # Slightly more conservative in production

# Strict production quality gates
quality_thresholds:
  min_test_coverage: 0.85
  max_complexity: 8
  max_response_time: 1.5

# Production API settings
api_endpoints:
  primary: "${PROD_API_URL}/api/v1"
  fallback: "${PROD_FALLBACK_URL}/api/v1"
  
authentication:
  type: "bearer"
  token: "${PROD_API_TOKEN}"
  
rate_limits:
  requests_per_minute: 30   # Conservative production limits
  concurrent_requests: 5

# Core production skills only
enabled_skills:
  - systematic-debugging
  - test-driven-development
  - security-by-design      # Security focus in production

# Additional production validation
validation_rules:
  - "golden_chaos_k <= 0.62"  # Stricter bounds for production
  - "quality_thresholds['min_test_coverage'] >= 0.8"
```

### 4. Dynamic Configuration Updates

```python
class DynamicConfigurationManager:
    """Handle runtime configuration updates and hot-reloading."""
    
    def __init__(self, config_manager: ConfigurationManager):
        self.config_manager = config_manager
        self.active_agents: Dict[str, Agent] = {}
        self.update_callbacks: Dict[str, List[callable]] = defaultdict(list)
        
    async def update_agent_configuration(self,
                                       agent_id: str,
                                       updates: Dict[str, Any],
                                       validate_first: bool = True) -> bool:
        """
        Dynamically update agent configuration at runtime.
        """
        
        try:
            # Get current configuration
            current_config = self.config_manager.load_configuration(agent_id)
            
            # Create updated configuration
            updated_data = asdict(current_config)
            updated_data = self._deep_merge(updated_data, updates)
            
            # Validate if requested
            if validate_first:
                validator = ConfigurationValidator()
                validation_result = validator.validate_configuration(
                    AgentConfiguration(**updated_data)
                )
                
                if not validation_result.is_valid:
                    raise ConfigurationError(
                        f"Invalid configuration update: {validation_result.errors}"
                    )
                    
            # Apply update to active agent
            if agent_id in self.active_agents:
                agent = self.active_agents[agent_id]
                await self._apply_configuration_update(agent, updates)
                
            # Update cached configuration
            updated_config = AgentConfiguration(**updated_data)
            cache_key = f"{agent_id}:runtime"
            self.config_manager.cache[cache_key] = updated_config
            
            # Notify callbacks
            await self._notify_update_callbacks(agent_id, updates)
            
            return True
            
        except Exception as e:
            logger.error(f"Failed to update configuration for {agent_id}: {e}")
            return False
            
    async def _apply_configuration_update(self, 
                                        agent: Agent, 
                                        updates: Dict[str, Any]):
        """Apply configuration changes to running agent."""
        
        # Handle different types of configuration updates
        
        if 'golden_chaos_k' in updates:
            # Update Golden Chaos operating point
            new_k = updates['golden_chaos_k']
            await agent.update_operating_point(new_k)
            
        if 'enabled_skills' in updates:
            # Update skill set
            new_skills = updates['enabled_skills']
            await agent.update_skills(new_skills)
            
        if 'quality_thresholds' in updates:
            # Update quality gates
            new_thresholds = updates['quality_thresholds']
            await agent.update_quality_thresholds(new_thresholds)
            
        if 'rate_limits' in updates:
            # Update rate limiting
            new_limits = updates['rate_limits']
            await agent.update_rate_limits(new_limits)
            
    def subscribe_to_configuration_updates(self,
                                         agent_id: str,
                                         callback: callable):
        """Subscribe to configuration update notifications."""
        self.update_callbacks[agent_id].append(callback)
        
    async def _notify_update_callbacks(self, 
                                     agent_id: str, 
                                     updates: Dict[str, Any]):
        """Notify subscribers of configuration updates."""
        
        callbacks = self.update_callbacks.get(agent_id, [])
        
        for callback in callbacks:
            try:
                await callback(agent_id, updates)
            except Exception as e:
                logger.warning(f"Configuration update callback failed: {e}")
```

## Configuration Deployment & Versioning

### 1. Configuration as Code

```python
class ConfigurationDeployment:
    """Deploy and version agent configurations like code."""
    
    def __init__(self, git_repo_path: Path):
        self.repo_path = git_repo_path
        self.deployment_history: List[DeploymentRecord] = []
        
    def deploy_configuration(self,
                           target_environment: str,
                           config_version: str,
                           agents: List[str],
                           rollback_on_failure: bool = True) -> DeploymentResult:
        """
        Deploy configuration version to target environment.
        """
        
        deployment_id = f"deploy_{uuid.uuid4()}"
        
        try:
            # Validate configuration version exists
            if not self._validate_config_version(config_version):
                raise DeploymentError(f"Configuration version {config_version} not found")
                
            # Pre-deployment validation
            validation_results = self._validate_deployment(
                target_environment, config_version, agents
            )
            
            if not all(r.is_valid for r in validation_results):
                failed_agents = [r.agent_id for r in validation_results if not r.is_valid]
                raise DeploymentError(f"Validation failed for agents: {failed_agents}")
                
            # Create deployment backup
            backup_id = self._create_deployment_backup(target_environment, agents)
            
            # Deploy to each agent
            deployment_results = []
            
            for agent_id in agents:
                try:
                    result = self._deploy_to_agent(
                        agent_id, target_environment, config_version
                    )
                    deployment_results.append(result)
                    
                except Exception as e:
                    if rollback_on_failure:
                        # Rollback all successful deployments
                        await self._rollback_deployment(deployment_results, backup_id)
                        
                    raise DeploymentError(f"Deployment failed for {agent_id}: {e}")
                    
            # Record successful deployment
            deployment_record = DeploymentRecord(
                deployment_id=deployment_id,
                config_version=config_version,
                environment=target_environment,
                agents=agents,
                timestamp=datetime.utcnow(),
                status='success'
            )
            
            self.deployment_history.append(deployment_record)
            
            return DeploymentResult(
                success=True,
                deployment_id=deployment_id,
                deployed_agents=agents
            )
            
        except Exception as e:
            # Record failed deployment
            deployment_record = DeploymentRecord(
                deployment_id=deployment_id,
                config_version=config_version,
                environment=target_environment,
                agents=agents,
                timestamp=datetime.utcnow(),
                status='failed',
                error_message=str(e)
            )
            
            self.deployment_history.append(deployment_record)
            
            return DeploymentResult(
                success=False,
                deployment_id=deployment_id,
                error=str(e)
            )
            
    def rollback_deployment(self, deployment_id: str) -> bool:
        """Rollback a previous deployment."""
        
        deployment = next(
            (d for d in self.deployment_history if d.deployment_id == deployment_id),
            None
        )
        
        if not deployment:
            return False
            
        try:
            # Find previous successful deployment for same agents/environment
            previous_deployment = self._find_previous_deployment(
                deployment.environment, 
                deployment.agents
            )
            
            if previous_deployment:
                # Deploy previous configuration
                return self.deploy_configuration(
                    deployment.environment,
                    previous_deployment.config_version,
                    deployment.agents,
                    rollback_on_failure=False
                ).success
            else:
                # No previous deployment - deploy default configuration
                return self._deploy_default_configuration(
                    deployment.environment,
                    deployment.agents
                )
                
        except Exception as e:
            logger.error(f"Rollback failed for deployment {deployment_id}: {e}")
            return False

# Configuration deployment pipeline
def create_deployment_pipeline() -> DeploymentPipeline:
    """Create GitOps-style deployment pipeline for configurations."""
    
    pipeline = DeploymentPipeline()
    
    # Stage 1: Validation
    pipeline.add_stage(
        name="validate",
        action=validate_all_configurations,
        failure_policy="stop"
    )
    
    # Stage 2: Development deployment
    pipeline.add_stage(
        name="deploy_dev",
        action=lambda: deploy_to_environment("development"),
        failure_policy="stop"
    )
    
    # Stage 3: Integration testing
    pipeline.add_stage(
        name="integration_test",
        action=run_configuration_integration_tests,
        failure_policy="rollback"
    )
    
    # Stage 4: Staging deployment
    pipeline.add_stage(
        name="deploy_staging",
        action=lambda: deploy_to_environment("staging"),
        failure_policy="rollback"
    )
    
    # Stage 5: Production approval gate (manual)
    pipeline.add_stage(
        name="production_approval",
        action=wait_for_manual_approval,
        failure_policy="stop"
    )
    
    # Stage 6: Production deployment
    pipeline.add_stage(
        name="deploy_production",
        action=lambda: deploy_to_environment("production"),
        failure_policy="rollback"
    )
    
    return pipeline
```

## Quality Gates & Monitoring

```python
class ConfigurationMonitoring:
    """Monitor configuration effectiveness and agent behavior."""
    
    def monitor_configuration_effectiveness(self, 
                                         agent_id: str,
                                         time_window: timedelta = timedelta(hours=24)) -> EffectivenessReport:
        """Monitor how well current configuration is working."""
        
        # Collect metrics
        metrics = self._collect_agent_metrics(agent_id, time_window)
        
        # Analyze Golden Chaos adherence
        k_adherence = self._analyze_k_adherence(metrics)
        
        # Check quality threshold compliance
        quality_compliance = self._check_quality_compliance(metrics)
        
        # Measure performance impact
        performance_metrics = self._analyze_performance_metrics(metrics)
        
        # Generate recommendations
        recommendations = self._generate_recommendations(
            k_adherence, quality_compliance, performance_metrics
        )
        
        return EffectivenessReport(
            agent_id=agent_id,
            time_window=time_window,
            k_adherence_score=k_adherence.score,
            quality_compliance_score=quality_compliance.score,
            performance_score=performance_metrics.score,
            recommendations=recommendations
        )
```

Remember: Configuration management enables consistent, predictable agent behavior while allowing for environment-specific customization and safe runtime updates.
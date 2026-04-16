---
name: observability-engineering
description: Build comprehensive observability into systems with structured logging, metrics, tracing, and real-time monitoring. Use when designing systems that need to be debuggable, monitorable, and maintainable in production.
---

# Observability Engineering for Production Systems

## Overview

Build systems that tell you what's happening, why it's happening, and what to do about it. Observability goes beyond monitoring - it's about understanding system behavior through data.

**Core principle:** Systems should be transparent about their internal state and behavior. You can't fix what you can't see, and you can't optimize what you can't measure.

## Observability Framework

### 1. Structured Logging Architecture

```python
import json
import logging
import os
import sys
from datetime import datetime, UTC
from typing import Any, Dict, Optional
from contextvars import ContextVar
from dataclasses import dataclass, asdict

# Context variables for distributed tracing
request_id_context: ContextVar[str] = ContextVar('request_id', default='')
trace_id_context: ContextVar[str] = ContextVar('trace_id', default='')
user_id_context: ContextVar[str] = ContextVar('user_id', default='')

@dataclass
class LogContext:
    """Structured context for all log entries."""
    
    request_id: str = ""
    trace_id: str = ""
    user_id: str = ""
    operation: str = ""
    component: str = ""
    
    def to_dict(self) -> Dict[str, str]:
        """Convert to dictionary for log inclusion."""
        return {k: v for k, v in asdict(self).items() if v}

class StructuredLogger:
    """Production-grade structured logging with context."""
    
    def __init__(self, name: str):
        self.logger = logging.getLogger(name)
        
    def _log_with_context(self, 
                         level: int,
                         message: str,
                         **kwargs: Any) -> None:
        """Log with automatic context injection."""
        
        # Build structured log entry
        log_entry = {
            'timestamp': datetime.now(UTC).isoformat(),
            'level': logging.getLevelName(level),
            'logger': self.logger.name,
            'message': message,
        }
        
        # Add context variables
        log_entry['request_id'] = request_id_context.get('')
        log_entry['trace_id'] = trace_id_context.get('')
        log_entry['user_id'] = user_id_context.get('')
        
        # Add custom fields
        for key, value in kwargs.items():
            if key.startswith('_'):
                continue  # Skip private fields
            log_entry[key] = value
            
        # Log as JSON for aggregation
        self.logger.log(level, json.dumps(log_entry, default=str))
        
    def info(self, message: str, **kwargs: Any) -> None:
        """Log info level with context."""
        self._log_with_context(logging.INFO, message, **kwargs)
        
    def warning(self, message: str, **kwargs: Any) -> None:
        """Log warning level with context."""
        self._log_with_context(logging.WARNING, message, **kwargs)
        
    def error(self, message: str, exception: Optional[Exception] = None, **kwargs: Any) -> None:
        """Log error level with exception details."""
        
        if exception:
            kwargs['exception'] = {
                'type': type(exception).__name__,
                'message': str(exception),
                'module': getattr(exception, '__module__', 'unknown')
            }
            
        self._log_with_context(logging.ERROR, message, **kwargs)
        
    def audit(self, action: str, resource: str, **kwargs: Any) -> None:
        """Special audit log for compliance tracking."""
        
        audit_entry = {
            'audit_action': action,
            'resource': resource,
            'timestamp': datetime.now(UTC).isoformat(),
            'user_id': user_id_context.get(''),
            'request_id': request_id_context.get(''),
        }
        
        audit_entry.update(kwargs)
        
        # Use separate audit logger for different retention/handling
        audit_logger = logging.getLogger('audit')
        audit_logger.info(json.dumps(audit_entry, default=str))

# Usage example with context management
class BusinessLogicService:
    """Example service with comprehensive logging."""
    
    def __init__(self):
        self.logger = StructuredLogger(__name__)
        
    async def process_document(self, document_id: str, user_id: str) -> ProcessingResult:
        """Process document with full observability."""
        
        # Set context for all subsequent log entries
        request_id_context.set(f"proc_{document_id[:8]}")
        user_id_context.set(user_id)
        
        self.logger.info(
            "Starting document processing",
            document_id=document_id,
            operation="document_processing"
        )
        
        try:
            # Step 1: Validation
            self.logger.info("Validating document format", step="validation")
            
            validation_result = await self._validate_document(document_id)
            
            if not validation_result.valid:
                self.logger.warning(
                    "Document validation failed",
                    validation_errors=validation_result.errors,
                    step="validation"
                )
                return ProcessingResult(success=False, errors=validation_result.errors)
                
            # Step 2: Processing
            self.logger.info("Processing document content", step="processing")
            
            processing_start = datetime.now(UTC)
            result = await self._process_content(document_id)
            processing_duration = (datetime.now(UTC) - processing_start).total_seconds()
            
            self.logger.info(
                "Document processing completed",
                processing_duration_seconds=processing_duration,
                content_length=len(result.content),
                step="processing"
            )
            
            # Audit log for compliance
            self.logger.audit(
                action="document_processed",
                resource=f"document:{document_id}",
                result="success",
                processing_time=processing_duration
            )
            
            return ProcessingResult(success=True, result=result)
            
        except ValidationError as e:
            self.logger.error(
                "Document validation error",
                exception=e,
                document_id=document_id,
                step="validation"
            )
            raise
            
        except ProcessingError as e:
            self.logger.error(
                "Document processing error", 
                exception=e,
                document_id=document_id,
                step="processing"
            )
            raise
            
        except Exception as e:
            self.logger.error(
                "Unexpected error in document processing",
                exception=e,
                document_id=document_id,
                step="unknown"
            )
            raise
```

### 2. Metrics Collection & Analysis

```python
from typing import Dict, List, Callable
import time
import threading
from collections import defaultdict, deque
from dataclasses import dataclass
from enum import Enum

class MetricType(Enum):
    COUNTER = "counter"
    GAUGE = "gauge" 
    HISTOGRAM = "histogram"
    SUMMARY = "summary"

@dataclass
class MetricPoint:
    """Individual metric measurement."""
    
    name: str
    value: float
    labels: Dict[str, str]
    timestamp: float
    metric_type: MetricType

class MetricsCollector:
    """Thread-safe metrics collection for production systems."""
    
    def __init__(self):
        self._metrics: Dict[str, List[MetricPoint]] = defaultdict(list)
        self._counters: Dict[str, float] = defaultdict(float)
        self._gauges: Dict[str, float] = {}
        self._histograms: Dict[str, deque] = defaultdict(lambda: deque(maxlen=10000))
        self._lock = threading.Lock()
        
    def increment_counter(self, name: str, value: float = 1.0, labels: Dict[str, str] = None) -> None:
        """Increment a counter metric."""
        
        labels = labels or {}
        key = self._metric_key(name, labels)
        
        with self._lock:
            self._counters[key] += value
            
        self._record_metric_point(name, self._counters[key], labels, MetricType.COUNTER)
        
    def set_gauge(self, name: str, value: float, labels: Dict[str, str] = None) -> None:
        """Set a gauge value."""
        
        labels = labels or {}
        key = self._metric_key(name, labels)
        
        with self._lock:
            self._gauges[key] = value
            
        self._record_metric_point(name, value, labels, MetricType.GAUGE)
        
    def observe_histogram(self, name: str, value: float, labels: Dict[str, str] = None) -> None:
        """Add observation to histogram."""
        
        labels = labels or {}
        key = self._metric_key(name, labels)
        
        with self._lock:
            self._histograms[key].append(value)
            
        self._record_metric_point(name, value, labels, MetricType.HISTOGRAM)
        
    def timer(self, name: str, labels: Dict[str, str] = None):
        """Context manager for timing operations."""
        
        class Timer:
            def __init__(self, collector: MetricsCollector, metric_name: str, metric_labels: Dict[str, str]):
                self.collector = collector
                self.name = metric_name
                self.labels = metric_labels or {}
                self.start_time = None
                
            def __enter__(self):
                self.start_time = time.perf_counter()
                return self
                
            def __exit__(self, exc_type, exc_val, exc_tb):
                duration = time.perf_counter() - self.start_time
                self.collector.observe_histogram(self.name, duration, self.labels)
                
        return Timer(self, name, labels)
        
    def _metric_key(self, name: str, labels: Dict[str, str]) -> str:
        """Generate unique key for metric with labels."""
        label_str = ','.join(f"{k}={v}" for k, v in sorted(labels.items()))
        return f"{name}:{label_str}" if label_str else name
        
    def _record_metric_point(self, name: str, value: float, labels: Dict[str, str], metric_type: MetricType) -> None:
        """Record individual metric point for analysis."""
        
        point = MetricPoint(
            name=name,
            value=value, 
            labels=labels or {},
            timestamp=time.time(),
            metric_type=metric_type
        )
        
        with self._lock:
            self._metrics[name].append(point)
            
            # Keep only recent metrics to prevent memory growth
            if len(self._metrics[name]) > 100000:
                self._metrics[name] = self._metrics[name][-50000:]
                
    def get_metric_summary(self, name: str, time_window_seconds: int = 3600) -> Dict[str, Any]:
        """Get summary statistics for a metric over time window."""
        
        cutoff_time = time.time() - time_window_seconds
        
        with self._lock:
            recent_points = [
                p for p in self._metrics.get(name, []) 
                if p.timestamp >= cutoff_time
            ]
            
        if not recent_points:
            return {}
            
        values = [p.value for p in recent_points]
        
        return {
            'count': len(values),
            'min': min(values),
            'max': max(values),
            'mean': sum(values) / len(values),
            'p50': self._percentile(values, 0.5),
            'p95': self._percentile(values, 0.95),
            'p99': self._percentile(values, 0.99),
            'total': sum(values) if recent_points[0].metric_type == MetricType.COUNTER else None
        }
        
    def _percentile(self, values: List[float], percentile: float) -> float:
        """Calculate percentile of values."""
        if not values:
            return 0.0
            
        sorted_values = sorted(values)
        index = int(percentile * (len(sorted_values) - 1))
        return sorted_values[index]

# Decorator for automatic metrics collection
def monitor_performance(metric_name: str, labels: Dict[str, str] = None):
    """Decorator to automatically collect performance metrics."""
    
    def decorator(func: Callable):
        def wrapper(*args, **kwargs):
            metrics = MetricsCollector()  # Get instance from dependency injection
            
            # Time the function execution
            with metrics.timer(f"{metric_name}_duration", labels):
                try:
                    result = func(*args, **kwargs)
                    
                    # Success counter
                    metrics.increment_counter(
                        f"{metric_name}_total",
                        labels={**(labels or {}), 'status': 'success'}
                    )
                    
                    return result
                    
                except Exception as e:
                    # Error counter
                    metrics.increment_counter(
                        f"{metric_name}_total", 
                        labels={**(labels or {}), 'status': 'error', 'error_type': type(e).__name__}
                    )
                    raise
                    
        return wrapper
    return decorator

# Usage example
class DocumentProcessor:
    """Example service with comprehensive metrics."""
    
    def __init__(self, metrics: MetricsCollector):
        self.metrics = metrics
        
    @monitor_performance("document_processing", {"service": "processor"})
    async def process_document(self, document_id: str) -> ProcessingResult:
        """Process document with automatic metrics collection."""
        
        # Business metrics
        self.metrics.increment_counter(
            "documents_received_total",
            labels={"document_type": "pdf"}
        )
        
        # Processing steps with individual timing
        with self.metrics.timer("document_validation_duration"):
            validation_result = await self._validate_document(document_id)
            
        if not validation_result.valid:
            self.metrics.increment_counter(
                "document_validation_failures_total",
                labels={"failure_type": "format_error"}
            )
            
        # Track document size distribution
        document_size = await self._get_document_size(document_id)
        self.metrics.observe_histogram(
            "document_size_bytes",
            document_size,
            labels={"document_type": "pdf"}
        )
        
        # Track processing queue depth
        queue_depth = await self._get_queue_depth()
        self.metrics.set_gauge("processing_queue_depth", queue_depth)
        
        return ProcessingResult(success=True)
```

### 3. Distributed Tracing

```python
import uuid
from typing import Optional, Dict, Any, List
from contextvars import ContextVar
from dataclasses import dataclass, field
from datetime import datetime, UTC

# Context variables for distributed tracing
current_span_context: ContextVar[Optional['SpanContext']] = ContextVar('current_span', default=None)

@dataclass
class SpanContext:
    """Context for distributed tracing spans."""
    
    trace_id: str
    span_id: str
    parent_span_id: Optional[str] = None
    operation_name: str = ""
    start_time: datetime = field(default_factory=lambda: datetime.now(UTC))
    end_time: Optional[datetime] = None
    tags: Dict[str, Any] = field(default_factory=dict)
    logs: List[Dict[str, Any]] = field(default_factory=list)
    status: str = "OK"  # OK, ERROR, TIMEOUT
    
    def finish(self, status: str = "OK") -> None:
        """Mark span as finished."""
        self.end_time = datetime.now(UTC)
        self.status = status
        
    def add_tag(self, key: str, value: Any) -> None:
        """Add tag to span."""
        self.tags[key] = value
        
    def add_log(self, message: str, level: str = "INFO", **kwargs: Any) -> None:
        """Add log entry to span."""
        self.logs.append({
            'timestamp': datetime.now(UTC).isoformat(),
            'level': level,
            'message': message,
            **kwargs
        })
        
    def duration_ms(self) -> Optional[float]:
        """Calculate span duration in milliseconds."""
        if not self.end_time:
            return None
        return (self.end_time - self.start_time).total_seconds() * 1000

class TracingService:
    """Distributed tracing implementation."""
    
    def __init__(self):
        self.completed_traces: List[SpanContext] = []
        
    def start_span(self, operation_name: str, parent_context: Optional[SpanContext] = None) -> SpanContext:
        """Start a new tracing span."""
        
        # Get parent context if not provided
        if parent_context is None:
            parent_context = current_span_context.get()
            
        # Generate IDs
        if parent_context:
            trace_id = parent_context.trace_id
            parent_span_id = parent_context.span_id
        else:
            trace_id = str(uuid.uuid4())
            parent_span_id = None
            
        span_id = str(uuid.uuid4())[:8]  # Short span ID
        
        # Create span context
        span_context = SpanContext(
            trace_id=trace_id,
            span_id=span_id,
            parent_span_id=parent_span_id,
            operation_name=operation_name
        )
        
        # Set as current span
        current_span_context.set(span_context)
        
        return span_context
        
    def finish_span(self, span_context: SpanContext, status: str = "OK") -> None:
        """Finish a span and record it."""
        
        span_context.finish(status)
        self.completed_traces.append(span_context)
        
        # Reset current span to parent
        if span_context.parent_span_id:
            # In a full implementation, you'd restore the parent span
            pass
        else:
            current_span_context.set(None)
            
    def trace(self, operation_name: str):
        """Context manager for tracing operations."""
        
        class TraceContext:
            def __init__(self, tracer: TracingService, name: str):
                self.tracer = tracer
                self.name = name
                self.span = None
                
            def __enter__(self) -> SpanContext:
                self.span = self.tracer.start_span(self.name)
                return self.span
                
            def __exit__(self, exc_type, exc_val, exc_tb):
                if exc_type:
                    self.span.add_tag("error", True)
                    self.span.add_tag("error.type", exc_type.__name__)
                    self.span.add_tag("error.message", str(exc_val))
                    self.tracer.finish_span(self.span, "ERROR")
                else:
                    self.tracer.finish_span(self.span, "OK")
                    
        return TraceContext(self, operation_name)
        
    def get_trace_timeline(self, trace_id: str) -> List[Dict[str, Any]]:
        """Get chronological timeline for a trace."""
        
        trace_spans = [span for span in self.completed_traces if span.trace_id == trace_id]
        
        timeline = []
        for span in sorted(trace_spans, key=lambda s: s.start_time):
            timeline.append({
                'span_id': span.span_id,
                'parent_span_id': span.parent_span_id,
                'operation': span.operation_name,
                'start_time': span.start_time.isoformat(),
                'duration_ms': span.duration_ms(),
                'status': span.status,
                'tags': span.tags
            })
            
        return timeline

# Usage example with comprehensive tracing
class PaymentProcessingService:
    """Example service with distributed tracing."""
    
    def __init__(self, tracer: TracingService):
        self.tracer = tracer
        self.logger = StructuredLogger(__name__)
        
    async def process_payment(self, payment_request: PaymentRequest) -> PaymentResult:
        """Process payment with full tracing."""
        
        with self.tracer.trace("payment_processing") as span:
            # Add request context to span
            span.add_tag("payment.amount", payment_request.amount)
            span.add_tag("payment.currency", payment_request.currency)
            span.add_tag("payment.method", payment_request.method)
            
            try:
                # Step 1: Validation
                with self.tracer.trace("payment_validation") as validation_span:
                    validation_span.add_tag("validation.rules", ["amount_check", "fraud_check"])
                    
                    validation_result = await self._validate_payment(payment_request)
                    
                    if not validation_result.valid:
                        validation_span.add_tag("validation.result", "failed")
                        validation_span.add_tag("validation.errors", validation_result.errors)
                        raise ValidationError("Payment validation failed")
                        
                    validation_span.add_tag("validation.result", "passed")
                    
                # Step 2: Authorization
                with self.tracer.trace("payment_authorization") as auth_span:
                    auth_span.add_tag("auth.provider", "stripe")
                    
                    auth_result = await self._authorize_payment(payment_request)
                    
                    auth_span.add_tag("auth.transaction_id", auth_result.transaction_id)
                    auth_span.add_tag("auth.result", "success" if auth_result.success else "failed")
                    
                    if not auth_result.success:
                        raise AuthorizationError("Payment authorization failed")
                        
                # Step 3: Settlement
                with self.tracer.trace("payment_settlement") as settlement_span:
                    settlement_result = await self._settle_payment(auth_result.transaction_id)
                    
                    settlement_span.add_tag("settlement.batch_id", settlement_result.batch_id)
                    settlement_span.add_tag("settlement.status", settlement_result.status)
                    
                # Success
                span.add_tag("payment.result", "success")
                span.add_tag("payment.transaction_id", auth_result.transaction_id)
                
                return PaymentResult(
                    success=True,
                    transaction_id=auth_result.transaction_id,
                    trace_id=span.trace_id
                )
                
            except Exception as e:
                span.add_tag("error", True)
                span.add_log(f"Payment processing failed: {e}", level="ERROR")
                
                self.logger.error(
                    "Payment processing error",
                    exception=e,
                    trace_id=span.trace_id,
                    span_id=span.span_id
                )
                
                raise
```

### 4. Health Checks & SLI/SLO Monitoring

```python
from typing import List, Callable, Awaitable
from dataclasses import dataclass
from enum import Enum
import asyncio
import time

class HealthStatus(Enum):
    HEALTHY = "healthy"
    DEGRADED = "degraded"  
    UNHEALTHY = "unhealthy"

@dataclass
class HealthCheckResult:
    """Result of a health check."""
    
    component: str
    status: HealthStatus
    message: str
    response_time_ms: float
    details: Dict[str, Any] = field(default_factory=dict)

class HealthChecker:
    """Comprehensive health checking for production systems."""
    
    def __init__(self):
        self.health_checks: Dict[str, Callable[[], Awaitable[HealthCheckResult]]] = {}
        
    def register_health_check(self, name: str, check_func: Callable[[], Awaitable[HealthCheckResult]]) -> None:
        """Register a health check function."""
        self.health_checks[name] = check_func
        
    async def run_all_checks(self) -> Dict[str, HealthCheckResult]:
        """Run all registered health checks."""
        
        results = {}
        
        # Run checks in parallel with timeout
        tasks = []
        for name, check_func in self.health_checks.items():
            task = asyncio.create_task(self._run_check_with_timeout(name, check_func))
            tasks.append((name, task))
            
        # Wait for all checks to complete
        for name, task in tasks:
            try:
                result = await task
                results[name] = result
            except Exception as e:
                results[name] = HealthCheckResult(
                    component=name,
                    status=HealthStatus.UNHEALTHY,
                    message=f"Health check failed: {e}",
                    response_time_ms=0,
                    details={'error': str(e)}
                )
                
        return results
        
    async def _run_check_with_timeout(self, name: str, check_func: Callable, timeout_seconds: float = 10.0) -> HealthCheckResult:
        """Run health check with timeout."""
        
        start_time = time.perf_counter()
        
        try:
            result = await asyncio.wait_for(check_func(), timeout=timeout_seconds)
            duration_ms = (time.perf_counter() - start_time) * 1000
            result.response_time_ms = duration_ms
            return result
            
        except asyncio.TimeoutError:
            duration_ms = timeout_seconds * 1000
            return HealthCheckResult(
                component=name,
                status=HealthStatus.UNHEALTHY,
                message=f"Health check timed out after {timeout_seconds}s",
                response_time_ms=duration_ms
            )
            
    def overall_status(self, results: Dict[str, HealthCheckResult]) -> HealthStatus:
        """Calculate overall system health from component results."""
        
        if not results:
            return HealthStatus.UNHEALTHY
            
        statuses = [result.status for result in results.values()]
        
        if all(status == HealthStatus.HEALTHY for status in statuses):
            return HealthStatus.HEALTHY
        elif any(status == HealthStatus.UNHEALTHY for status in statuses):
            return HealthStatus.UNHEALTHY
        else:
            return HealthStatus.DEGRADED

# Service Level Indicators (SLI) and Objectives (SLO) monitoring
class SLIMonitor:
    """Monitor Service Level Indicators and track SLO compliance."""
    
    def __init__(self):
        self.sli_data: Dict[str, List[float]] = defaultdict(list)
        self.slo_definitions: Dict[str, SLODefinition] = {}
        
    def record_sli(self, sli_name: str, value: float) -> None:
        """Record SLI measurement."""
        
        timestamp = time.time()
        self.sli_data[sli_name].append((timestamp, value))
        
        # Keep only recent data (e.g., last 7 days)
        cutoff_time = timestamp - (7 * 24 * 3600)
        self.sli_data[sli_name] = [
            (ts, val) for ts, val in self.sli_data[sli_name] 
            if ts >= cutoff_time
        ]
        
    def define_slo(self, sli_name: str, slo_definition: 'SLODefinition') -> None:
        """Define SLO for an SLI."""
        self.slo_definitions[sli_name] = slo_definition
        
    def calculate_slo_compliance(self, sli_name: str, time_window_hours: int = 24) -> SLOComplianceResult:
        """Calculate SLO compliance for given time window."""
        
        if sli_name not in self.slo_definitions:
            raise ValueError(f"No SLO defined for SLI: {sli_name}")
            
        slo = self.slo_definitions[sli_name]
        
        # Get measurements in time window
        cutoff_time = time.time() - (time_window_hours * 3600)
        measurements = [
            value for timestamp, value in self.sli_data.get(sli_name, [])
            if timestamp >= cutoff_time
        ]
        
        if not measurements:
            return SLOComplianceResult(
                sli_name=sli_name,
                compliant=False,
                compliance_percentage=0.0,
                measurements_count=0,
                message="No measurements in time window"
            )
            
        # Calculate compliance based on SLO type
        if slo.type == "availability":
            # Availability: percentage of successful requests
            successful = sum(1 for value in measurements if value == 1.0)  # 1.0 = success, 0.0 = failure
            compliance_percentage = (successful / len(measurements)) * 100
            
        elif slo.type == "latency":
            # Latency: percentage of requests under threshold
            under_threshold = sum(1 for value in measurements if value <= slo.threshold)
            compliance_percentage = (under_threshold / len(measurements)) * 100
            
        elif slo.type == "error_rate":
            # Error rate: percentage of requests without errors
            non_errors = sum(1 for value in measurements if value == 0.0)  # 0.0 = no error
            compliance_percentage = (non_errors / len(measurements)) * 100
            
        else:
            raise ValueError(f"Unknown SLO type: {slo.type}")
            
        compliant = compliance_percentage >= slo.target_percentage
        
        return SLOComplianceResult(
            sli_name=sli_name,
            compliant=compliant,
            compliance_percentage=compliance_percentage,
            measurements_count=len(measurements),
            target_percentage=slo.target_percentage,
            message=f"{'COMPLIANT' if compliant else 'NON-COMPLIANT'}: {compliance_percentage:.2f}% vs {slo.target_percentage:.2f}% target"
        )

@dataclass  
class SLODefinition:
    """Definition of a Service Level Objective."""
    
    type: str  # "availability", "latency", "error_rate"
    target_percentage: float  # e.g., 99.9 for 99.9%
    threshold: Optional[float] = None  # For latency SLOs (e.g., 200ms)
    time_window_hours: int = 24

@dataclass
class SLOComplianceResult:
    """Result of SLO compliance calculation."""
    
    sli_name: str
    compliant: bool
    compliance_percentage: float
    measurements_count: int
    target_percentage: Optional[float] = None
    message: str = ""

# Example health checks
async def database_health_check() -> HealthCheckResult:
    """Check database connectivity and performance."""
    
    try:
        start_time = time.perf_counter()
        
        # Attempt simple query
        result = await database.execute("SELECT 1")
        
        duration_ms = (time.perf_counter() - start_time) * 1000
        
        if duration_ms > 1000:  # 1 second threshold
            return HealthCheckResult(
                component="database",
                status=HealthStatus.DEGRADED,
                message=f"Database responding slowly: {duration_ms:.1f}ms",
                response_time_ms=duration_ms
            )
        else:
            return HealthCheckResult(
                component="database",
                status=HealthStatus.HEALTHY,
                message="Database connectivity normal",
                response_time_ms=duration_ms
            )
            
    except Exception as e:
        return HealthCheckResult(
            component="database",
            status=HealthStatus.UNHEALTHY,
            message=f"Database connection failed: {e}",
            response_time_ms=0,
            details={'error': str(e)}
        )

async def external_api_health_check() -> HealthCheckResult:
    """Check external API dependency."""
    
    try:
        start_time = time.perf_counter()
        
        # Check API endpoint
        response = await http_client.get("/health")
        
        duration_ms = (time.perf_counter() - start_time) * 1000
        
        if response.status_code == 200:
            return HealthCheckResult(
                component="external_api",
                status=HealthStatus.HEALTHY,
                message="External API healthy", 
                response_time_ms=duration_ms,
                details={'status_code': response.status_code}
            )
        else:
            return HealthCheckResult(
                component="external_api",
                status=HealthStatus.DEGRADED,
                message=f"External API returned {response.status_code}",
                response_time_ms=duration_ms,
                details={'status_code': response.status_code}
            )
            
    except Exception as e:
        return HealthCheckResult(
            component="external_api",
            status=HealthStatus.UNHEALTHY,
            message=f"External API unreachable: {e}",
            response_time_ms=0,
            details={'error': str(e)}
        )
```

## Quality Standards

**Observability Excellence:**
- [ ] Structured logging with consistent format across all services
- [ ] Comprehensive metrics collection (RED/USE methodology)
- [ ] Distributed tracing for complex request flows
- [ ] Health checks for all critical dependencies
- [ ] SLI/SLO monitoring with alerting
- [ ] Real-time dashboards with actionable insights

**Production Readiness:**
- [ ] Log aggregation and retention policies configured
- [ ] Metrics exported to monitoring system (Prometheus/Datadog)
- [ ] Traces exported to tracing system (Jaeger/Zipkin)  
- [ ] Alerting rules defined for critical thresholds
- [ ] Runbooks linked to common alerts
- [ ] Performance baselines established

Remember: Observability is about building systems that explain themselves. Invest in comprehensive instrumentation from day one - it pays dividends when things go wrong in production.
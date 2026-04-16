---
name: data-pipeline-design
description: Design robust, scalable data processing pipelines with proper error handling, monitoring, and data quality validation. Use when building ETL/ELT systems, data integration, or analytics workflows.
---

# Data Pipeline Design & Architecture

## Overview

Build resilient data pipelines that handle scale, failures, and evolving requirements. Focus on data quality, observability, and maintainable architecture patterns.

**Core principle:** Data pipelines should be predictable, recoverable, and observable. Design for failure and plan for data evolution.

## Pipeline Architecture Patterns

### 1. Batch Processing Pipeline

```python
from abc import ABC, abstractmethod
from dataclasses import dataclass
from typing import List, Dict, Any, Optional, Iterator
from enum import Enum
import logging
from datetime import datetime, timedelta

class PipelineStage(ABC):
    """Base class for pipeline processing stages."""
    
    @abstractmethod
    async def process(self, data: Any) -> Any:
        """Process data through this stage."""
        pass
        
    @abstractmethod  
    def validate_input(self, data: Any) -> bool:
        """Validate input data format and quality."""
        pass
        
    @abstractmethod
    def get_metrics(self) -> Dict[str, float]:
        """Return processing metrics for monitoring."""
        pass

class DataExtractionStage(PipelineStage):
    """Extract data from various sources with retry and error handling."""
    
    def __init__(self, source_config: Dict[str, Any]):
        self.source_config = source_config
        self.retry_attempts = 3
        self.batch_size = 1000
        
    async def process(self, extraction_params: Dict[str, Any]) -> Iterator[Dict[str, Any]]:
        """
        Extract data in batches with error recovery.
        
        Handles:
        - Database connection failures
        - API rate limiting
        - Network timeouts
        - Partial data corruption
        """
        
        for attempt in range(self.retry_attempts):
            try:
                # Connect to data source
                connector = await self._get_data_connector()
                
                # Extract in batches to control memory usage
                batch_count = 0
                
                async for batch in connector.extract_batches(
                    params=extraction_params,
                    batch_size=self.batch_size
                ):
                    # Validate each batch before yielding
                    if self.validate_input(batch):
                        yield batch
                        batch_count += 1
                        
                        # Log progress for long-running extractions
                        if batch_count % 100 == 0:
                            logging.info(f"Processed {batch_count} batches")
                    else:
                        # Handle corrupted batch
                        await self._handle_corrupted_batch(batch, batch_count)
                        
                break  # Success - exit retry loop
                
            except (ConnectionError, TimeoutError) as e:
                if attempt < self.retry_attempts - 1:
                    wait_time = 2 ** attempt  # Exponential backoff
                    logging.warning(f"Extraction attempt {attempt + 1} failed: {e}. Retrying in {wait_time}s")
                    await asyncio.sleep(wait_time)
                else:
                    raise DataExtractionError(f"Failed to extract after {self.retry_attempts} attempts: {e}")
                    
    def validate_input(self, batch: List[Dict[str, Any]]) -> bool:
        """Validate batch data quality and format."""
        
        if not batch or len(batch) == 0:
            return False
            
        # Check required fields
        required_fields = self.source_config.get('required_fields', [])
        
        for record in batch:
            for field in required_fields:
                if field not in record or record[field] is None:
                    logging.warning(f"Missing required field '{field}' in record")
                    return False
                    
        # Check data types
        field_types = self.source_config.get('field_types', {})
        
        for record in batch:
            for field, expected_type in field_types.items():
                if field in record:
                    if not isinstance(record[field], expected_type):
                        logging.warning(f"Invalid type for field '{field}': expected {expected_type}, got {type(record[field])}")
                        return False
                        
        return True

class DataTransformationStage(PipelineStage):
    """Transform and clean data with comprehensive error handling."""
    
    def __init__(self, transformation_rules: List[Dict[str, Any]]):
        self.transformation_rules = transformation_rules
        self.error_threshold = 0.05  # 5% error tolerance
        
    async def process(self, input_batch: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
        """
        Apply transformations with error tracking and data quality validation.
        """
        
        transformed_records = []
        error_count = 0
        
        for record in input_batch:
            try:
                transformed_record = await self._apply_transformations(record)
                
                if self._validate_transformed_record(transformed_record):
                    transformed_records.append(transformed_record)
                else:
                    error_count += 1
                    await self._log_transformation_error(record, "validation_failed")
                    
            except Exception as e:
                error_count += 1
                await self._log_transformation_error(record, str(e))
                
        # Check error rate
        error_rate = error_count / len(input_batch) if input_batch else 0
        
        if error_rate > self.error_threshold:
            raise DataQualityError(f"Transformation error rate {error_rate:.2%} exceeds threshold {self.error_threshold:.2%}")
            
        return transformed_records
        
    async def _apply_transformations(self, record: Dict[str, Any]) -> Dict[str, Any]:
        """Apply all transformation rules to a single record."""
        
        transformed = record.copy()
        
        for rule in self.transformation_rules:
            rule_type = rule['type']
            
            if rule_type == 'field_mapping':
                # Rename fields
                old_field = rule['from_field']
                new_field = rule['to_field']
                if old_field in transformed:
                    transformed[new_field] = transformed.pop(old_field)
                    
            elif rule_type == 'data_type_conversion':
                # Convert data types
                field = rule['field']
                target_type = rule['target_type']
                if field in transformed:
                    transformed[field] = self._convert_data_type(
                        transformed[field], target_type
                    )
                    
            elif rule_type == 'calculated_field':
                # Add calculated fields
                field = rule['field']
                expression = rule['expression']
                transformed[field] = self._evaluate_expression(expression, transformed)
                
            elif rule_type == 'data_cleaning':
                # Clean data (remove nulls, trim strings, etc.)
                field = rule['field']
                cleaning_type = rule['cleaning_type']
                if field in transformed:
                    transformed[field] = self._clean_field_data(
                        transformed[field], cleaning_type
                    )
                    
        return transformed

class DataLoadingStage(PipelineStage):
    """Load data to destination with consistency and rollback capabilities."""
    
    def __init__(self, destination_config: Dict[str, Any]):
        self.destination_config = destination_config
        self.batch_size = 500
        
    async def process(self, transformed_data: List[Dict[str, Any]]) -> Dict[str, Any]:
        """
        Load data with transaction management and rollback capability.
        """
        
        connector = await self._get_destination_connector()
        load_summary = {
            'total_records': len(transformed_data),
            'successful_loads': 0,
            'failed_loads': 0,
            'load_duration': 0
        }
        
        start_time = datetime.utcnow()
        
        try:
            # Begin transaction for consistency
            await connector.begin_transaction()
            
            # Load in batches to avoid memory issues
            for i in range(0, len(transformed_data), self.batch_size):
                batch = transformed_data[i:i + self.batch_size]
                
                try:
                    await connector.load_batch(batch)
                    load_summary['successful_loads'] += len(batch)
                    
                except Exception as e:
                    # Attempt individual record loading for partial recovery
                    successful, failed = await self._load_individual_records(
                        connector, batch
                    )
                    
                    load_summary['successful_loads'] += successful
                    load_summary['failed_loads'] += failed
                    
                    logging.warning(f"Batch load failed, recovered {successful}/{len(batch)} records")
                    
            # Commit transaction
            await connector.commit_transaction()
            
        except Exception as e:
            # Rollback on critical failure
            await connector.rollback_transaction()
            raise DataLoadingError(f"Data loading failed and was rolled back: {e}")
            
        finally:
            load_summary['load_duration'] = (datetime.utcnow() - start_time).total_seconds()
            
        return load_summary
```

### 2. Stream Processing Pipeline

```python
import asyncio
from asyncio import Queue
from typing import AsyncIterator

class StreamProcessor:
    """Real-time data stream processing with backpressure handling."""
    
    def __init__(self, 
                 buffer_size: int = 10000,
                 processing_timeout: float = 30.0):
        self.buffer_size = buffer_size
        self.processing_timeout = processing_timeout
        self.input_queue = Queue(maxsize=buffer_size)
        self.processing_stages: List[StreamProcessingStage] = []
        self.metrics = StreamMetrics()
        
    async def add_processing_stage(self, stage: StreamProcessingStage):
        """Add a processing stage to the stream pipeline."""
        self.processing_stages.append(stage)
        
    async def process_stream(self, 
                           input_stream: AsyncIterator[Dict[str, Any]],
                           output_handler: callable) -> None:
        """
        Process continuous data stream with backpressure management.
        """
        
        # Start processing workers
        workers = []
        
        for i in range(3):  # 3 worker threads for parallel processing
            worker = asyncio.create_task(
                self._stream_worker(f"worker_{i}", output_handler)
            )
            workers.append(worker)
            
        try:
            # Feed input stream to processing queue
            async for data_item in input_stream:
                # Handle backpressure
                if self.input_queue.qsize() >= self.buffer_size * 0.9:
                    self.metrics.backpressure_events += 1
                    
                    # Apply backpressure strategies
                    await self._handle_backpressure()
                    
                await self.input_queue.put(data_item)
                self.metrics.items_received += 1
                
        except Exception as e:
            logging.error(f"Stream input failed: {e}")
            
        finally:
            # Signal workers to stop
            for _ in workers:
                await self.input_queue.put(None)  # Poison pill
                
            # Wait for workers to finish
            await asyncio.gather(*workers, return_exceptions=True)
            
    async def _stream_worker(self, worker_id: str, output_handler: callable):
        """Worker process for handling stream items."""
        
        while True:
            try:
                # Get item from queue with timeout
                item = await asyncio.wait_for(
                    self.input_queue.get(),
                    timeout=self.processing_timeout
                )
                
                # Check for stop signal
                if item is None:
                    break
                    
                # Process item through all stages
                processed_item = item
                
                for stage in self.processing_stages:
                    processed_item = await stage.process_item(processed_item)
                    
                    if processed_item is None:
                        # Item filtered out by stage
                        self.metrics.items_filtered += 1
                        break
                        
                if processed_item is not None:
                    # Send to output handler
                    await output_handler(processed_item)
                    self.metrics.items_processed += 1
                    
            except asyncio.TimeoutError:
                logging.warning(f"Worker {worker_id} timeout waiting for items")
                continue
                
            except Exception as e:
                logging.error(f"Worker {worker_id} processing error: {e}")
                self.metrics.processing_errors += 1
                
    async def _handle_backpressure(self):
        """Handle backpressure situations."""
        
        # Strategy 1: Temporary throttling
        await asyncio.sleep(0.1)
        
        # Strategy 2: Drop oldest items (if configured)
        if self.input_queue.qsize() >= self.buffer_size:
            try:
                dropped_item = self.input_queue.get_nowait()
                self.metrics.items_dropped += 1
                logging.warning("Dropped item due to backpressure")
            except asyncio.QueueEmpty:
                pass

class StreamProcessingStage:
    """Individual stage in stream processing pipeline."""
    
    async def process_item(self, item: Dict[str, Any]) -> Optional[Dict[str, Any]]:
        """Process single stream item. Return None to filter out."""
        
        # Implement specific processing logic
        return item
```

### 3. Data Quality & Validation

```python
from pydantic import BaseModel, validator
from typing import Union
import pandas as pd
import numpy as np

class DataQualityValidator:
    """Comprehensive data quality validation and profiling."""
    
    def __init__(self):
        self.quality_rules = []
        self.validation_results = []
        
    def validate_dataset(self, 
                        data: Union[pd.DataFrame, List[Dict[str, Any]]],
                        schema: Optional[BaseModel] = None) -> DataQualityReport:
        """
        Comprehensive data quality validation.
        
        Checks:
        - Schema compliance
        - Data completeness
        - Data consistency
        - Statistical anomalies
        - Business rule violations
        """
        
        if isinstance(data, list):
            df = pd.DataFrame(data)
        else:
            df = data
            
        report = DataQualityReport(
            total_records=len(df),
            total_fields=len(df.columns)
        )
        
        # 1. Schema validation
        if schema:
            schema_results = self._validate_schema_compliance(df, schema)
            report.schema_compliance = schema_results
            
        # 2. Completeness analysis
        completeness_results = self._analyze_completeness(df)
        report.completeness_analysis = completeness_results
        
        # 3. Consistency checks
        consistency_results = self._check_data_consistency(df)
        report.consistency_analysis = consistency_results
        
        # 4. Statistical anomaly detection
        anomaly_results = self._detect_statistical_anomalies(df)
        report.anomaly_analysis = anomaly_results
        
        # 5. Custom business rules
        business_rule_results = self._validate_business_rules(df)
        report.business_rule_compliance = business_rule_results
        
        # Calculate overall quality score
        report.overall_quality_score = self._calculate_quality_score(report)
        
        return report
        
    def _analyze_completeness(self, df: pd.DataFrame) -> Dict[str, Any]:
        """Analyze data completeness and missing value patterns."""
        
        completeness = {}
        
        for column in df.columns:
            null_count = df[column].isnull().sum()
            null_percentage = (null_count / len(df)) * 100
            
            completeness[column] = {
                'null_count': null_count,
                'null_percentage': null_percentage,
                'completeness_score': 100 - null_percentage
            }
            
        # Detect missing value patterns
        missing_patterns = self._analyze_missing_patterns(df)
        
        return {
            'field_completeness': completeness,
            'missing_patterns': missing_patterns,
            'overall_completeness': df.notna().all(axis=1).mean() * 100
        }
        
    def _detect_statistical_anomalies(self, df: pd.DataFrame) -> Dict[str, Any]:
        """Detect statistical outliers and anomalies in data."""
        
        anomalies = {}
        
        for column in df.select_dtypes(include=[np.number]).columns:
            series = df[column].dropna()
            
            if len(series) == 0:
                continue
                
            # Statistical measures
            q1 = series.quantile(0.25)
            q3 = series.quantile(0.75)
            iqr = q3 - q1
            
            # Outlier detection using IQR method
            lower_bound = q1 - 1.5 * iqr
            upper_bound = q3 + 1.5 * iqr
            
            outliers = series[(series < lower_bound) | (series > upper_bound)]
            
            anomalies[column] = {
                'outlier_count': len(outliers),
                'outlier_percentage': (len(outliers) / len(series)) * 100,
                'outlier_values': outliers.tolist()[:10],  # First 10 outliers
                'statistical_summary': {
                    'mean': series.mean(),
                    'std': series.std(),
                    'min': series.min(),
                    'max': series.max(),
                    'q1': q1,
                    'median': series.median(),
                    'q3': q3
                }
            }
            
        return anomalies
        
    def _validate_business_rules(self, df: pd.DataFrame) -> Dict[str, Any]:
        """Validate custom business rules against the dataset."""
        
        rule_results = {}
        
        for rule in self.quality_rules:
            try:
                violations = rule.validate(df)
                
                rule_results[rule.name] = {
                    'violations_count': len(violations),
                    'violation_percentage': (len(violations) / len(df)) * 100,
                    'sample_violations': violations[:5],  # First 5 violations
                    'rule_description': rule.description
                }
                
            except Exception as e:
                rule_results[rule.name] = {
                    'error': str(e),
                    'rule_description': rule.description
                }
                
        return rule_results

class BusinessRule:
    """Define custom business rules for data validation."""
    
    def __init__(self, name: str, description: str, validation_function: callable):
        self.name = name
        self.description = description
        self.validation_function = validation_function
        
    def validate(self, df: pd.DataFrame) -> List[int]:
        """
        Validate rule against dataframe.
        
        Returns:
            List of row indices that violate the rule
        """
        return self.validation_function(df)

# Example business rules
def create_farm_data_validation_rules() -> List[BusinessRule]:
    """Create business rules specific to farm data validation."""
    
    rules = []
    
    # Rule: Pig weight should be positive and reasonable
    def validate_pig_weight(df):
        violations = []
        if 'pig_weight_kg' in df.columns:
            invalid_weights = df[
                (df['pig_weight_kg'] <= 0) | 
                (df['pig_weight_kg'] > 500)  # 500kg is unrealistic for pigs
            ].index.tolist()
            violations.extend(invalid_weights)
        return violations
        
    rules.append(BusinessRule(
        "pig_weight_validation",
        "Pig weight must be positive and under 500kg",
        validate_pig_weight
    ))
    
    # Rule: Feed conversion ratio should be realistic
    def validate_fcr(df):
        violations = []
        if 'feed_conversion_ratio' in df.columns:
            invalid_fcr = df[
                (df['feed_conversion_ratio'] <= 0) |
                (df['feed_conversion_ratio'] > 10)  # FCR > 10 is very poor
            ].index.tolist()
            violations.extend(invalid_fcr)
        return violations
        
    rules.append(BusinessRule(
        "fcr_validation", 
        "Feed conversion ratio must be positive and under 10",
        validate_fcr
    ))
    
    return rules
```

## Pipeline Monitoring & Observability

```python
class PipelineMonitor:
    """Monitor pipeline health, performance, and data quality."""
    
    def __init__(self):
        self.metrics_collector = MetricsCollector()
        self.alerting_system = AlertingSystem()
        
    async def monitor_pipeline_execution(self, 
                                       pipeline: DataPipeline,
                                       monitoring_interval: int = 60) -> None:
        """
        Continuous monitoring of pipeline execution.
        """
        
        while pipeline.is_running:
            try:
                # Collect performance metrics
                performance_metrics = await self._collect_performance_metrics(pipeline)
                
                # Collect data quality metrics
                quality_metrics = await self._collect_quality_metrics(pipeline)
                
                # Check for anomalies and issues
                issues = await self._detect_pipeline_issues(
                    performance_metrics, quality_metrics
                )
                
                # Send alerts if needed
                if issues:
                    await self._handle_pipeline_issues(pipeline, issues)
                    
                # Update monitoring dashboard
                await self._update_monitoring_dashboard(
                    performance_metrics, quality_metrics
                )
                
                await asyncio.sleep(monitoring_interval)
                
            except Exception as e:
                logging.error(f"Pipeline monitoring error: {e}")
                await asyncio.sleep(monitoring_interval)
                
    def _detect_pipeline_issues(self, 
                               performance_metrics: Dict[str, float],
                               quality_metrics: Dict[str, float]) -> List[PipelineIssue]:
        """Detect potential issues based on metrics."""
        
        issues = []
        
        # Performance issue detection
        if performance_metrics.get('throughput', 0) < 100:  # records/second
            issues.append(PipelineIssue(
                type="performance",
                severity="warning", 
                message=f"Low throughput: {performance_metrics['throughput']:.2f} records/second"
            ))
            
        if performance_metrics.get('error_rate', 0) > 0.05:  # 5% error rate
            issues.append(PipelineIssue(
                type="reliability",
                severity="critical",
                message=f"High error rate: {performance_metrics['error_rate']:.2%}"
            ))
            
        # Data quality issue detection  
        if quality_metrics.get('completeness_score', 100) < 95:  # 95% completeness
            issues.append(PipelineIssue(
                type="data_quality",
                severity="warning",
                message=f"Low data completeness: {quality_metrics['completeness_score']:.1f}%"
            ))
            
        return issues
```

Remember: Data pipelines are the nervous system of data-driven organizations. Design them to be resilient, observable, and maintainable at scale.
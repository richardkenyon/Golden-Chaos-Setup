---
name: performance-optimization  
description: Systematically identify and resolve performance bottlenecks across applications, databases, and systems. Use when addressing performance issues, conducting performance reviews, or designing high-performance systems.
---

# Performance Optimization & Analysis

## Overview

Apply systematic performance optimization methodology that identifies root causes, measures improvements, and prevents regressions. Focus on data-driven optimization with measurable business impact.

**Core principle:** Measure first, optimize based on evidence, validate improvements. Never optimize based on assumptions.

## Performance Analysis Framework

### 1. Performance Profiling Methodology

**System-Level Profiling**
```python
import cProfile
import pstats
import time
from functools import wraps

def profile_performance(func):
    """Decorator for detailed function profiling."""
    @wraps(func)
    def wrapper(*args, **kwargs):
        profiler = cProfile.Profile()
        profiler.enable()
        
        start_time = time.perf_counter()
        result = func(*args, **kwargs)
        end_time = time.perf_counter()
        
        profiler.disable()
        
        # Generate performance report
        stats = pstats.Stats(profiler)
        stats.sort_stats('cumulative').print_stats(20)
        
        print(f"Total execution time: {end_time - start_time:.4f} seconds")
        return result
    return wrapper

@profile_performance
def optimize_feed_schedule(farm_data):
    """Example function with performance profiling."""
    pass
```

**Database Query Analysis**
```sql
-- PostgreSQL query performance analysis
EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) 
SELECT f.farm_id, AVG(p.weight_gain) as avg_gain
FROM farms f
JOIN pigs p ON f.farm_id = p.farm_id  
WHERE p.measurement_date >= NOW() - INTERVAL '30 days'
GROUP BY f.farm_id
HAVING COUNT(p.pig_id) > 100;

-- Performance optimization checklist:
-- ✅ Proper indexes on join columns
-- ✅ WHERE clause uses indexed columns  
-- ✅ GROUP BY uses appropriate indexes
-- ✅ HAVING clause is necessary and efficient
-- ✅ Date range queries use partitioning if available
```

### 2. Performance Bottleneck Categories

**CPU Bottlenecks**
```python
# Inefficient algorithm - O(n²) complexity
def find_optimal_feed_naive(pigs, feeds):
    best_combinations = []
    for pig in pigs:  # O(n)
        best_score = float('-inf')
        best_feed = None
        for feed in feeds:  # O(m)  
            score = calculate_efficiency(pig, feed)  # Could be expensive
            if score > best_score:
                best_score = score
                best_feed = feed
        best_combinations.append((pig, best_feed))
    return best_combinations

# Optimized version - vectorized operations
import numpy as np

def find_optimal_feed_optimized(pigs, feeds):
    """Vectorized optimization using NumPy for O(nm) → O(n+m) improvement."""
    
    # Convert to numpy arrays for vectorized operations
    pig_features = np.array([pig.get_features() for pig in pigs])
    feed_features = np.array([feed.get_features() for feed in feeds])
    
    # Vectorized similarity calculation
    scores = np.dot(pig_features, feed_features.T)  # Matrix multiplication
    
    # Find best feed for each pig in one operation
    best_feed_indices = np.argmax(scores, axis=1)
    
    return [(pigs[i], feeds[best_feed_indices[i]]) for i in range(len(pigs))]
```

**Memory Bottlenecks**
```python
# Memory-inefficient approach
def load_all_farm_data():
    """Don't load everything into memory at once."""
    all_data = []
    for farm_id in get_all_farm_ids():  # Could be thousands
        farm_data = load_complete_farm_history(farm_id)  # Huge datasets
        all_data.append(farm_data)
    return all_data

# Memory-efficient streaming approach  
def process_farms_streaming():
    """Process data in chunks to control memory usage."""
    
    def farm_data_generator():
        for farm_id in get_all_farm_ids():
            yield load_farm_data_chunked(farm_id, chunk_size=1000)
    
    results = []
    for farm_chunk in farm_data_generator():
        # Process chunk and only keep results, not raw data
        chunk_result = analyze_farm_chunk(farm_chunk)
        results.append(chunk_result)
        
        # Explicit memory cleanup
        del farm_chunk
        
    return results
```

**I/O Bottlenecks**
```python
import asyncio
import aiohttp
from concurrent.futures import ThreadPoolExecutor

# Synchronous I/O - blocks on each request
def get_weather_data_sync(farm_locations):
    weather_data = []
    for location in farm_locations:  # Sequential blocking calls
        response = requests.get(f"/weather/{location}")
        weather_data.append(response.json())
    return weather_data

# Asynchronous I/O - parallel requests  
async def get_weather_data_async(farm_locations):
    """Parallel API calls for better I/O performance."""
    
    async with aiohttp.ClientSession() as session:
        tasks = []
        
        for location in farm_locations:
            task = fetch_weather_for_location(session, location)
            tasks.append(task)
            
        # Execute all requests in parallel
        weather_data = await asyncio.gather(*tasks)
        
    return weather_data

async def fetch_weather_for_location(session, location):
    async with session.get(f"/weather/{location}") as response:
        return await response.json()
```

### 3. Caching Strategies

**Multi-Level Caching**
```python
from functools import lru_cache
import redis
import pickle
from typing import Optional

class PerformanceCache:
    """Multi-level caching for performance optimization."""
    
    def __init__(self, redis_client: redis.Redis):
        self.redis = redis_client
        self.local_cache = {}
        
    def get_feed_optimization(self, farm_id: str, date: str) -> Optional[dict]:
        """Get cached optimization with fallback levels."""
        
        cache_key = f"feed_opt:{farm_id}:{date}"
        
        # Level 1: In-memory cache (fastest)
        if cache_key in self.local_cache:
            return self.local_cache[cache_key]
            
        # Level 2: Redis cache (fast)
        redis_data = self.redis.get(cache_key)
        if redis_data:
            result = pickle.loads(redis_data)
            # Populate local cache for next time
            self.local_cache[cache_key] = result  
            return result
            
        # Level 3: Database (slow - cache miss)
        return None
        
    def set_feed_optimization(self, farm_id: str, date: str, data: dict):
        """Store optimization in all cache levels."""
        
        cache_key = f"feed_opt:{farm_id}:{date}"
        
        # Store in local cache
        self.local_cache[cache_key] = data
        
        # Store in Redis with TTL
        self.redis.setex(
            cache_key, 
            3600,  # 1 hour TTL
            pickle.dumps(data)
        )

# Intelligent cache warming
@lru_cache(maxsize=1000)
def calculate_feed_efficiency(pig_weight: float, feed_composition: tuple) -> float:
    """CPU-intensive calculation with automatic caching."""
    # Complex ML model inference here
    return run_expensive_calculation(pig_weight, feed_composition)
```

### 4. Database Optimization

**Query Optimization Patterns**
```sql
-- Inefficient query - multiple subqueries
SELECT 
    f.farm_id,
    (SELECT COUNT(*) FROM pigs WHERE farm_id = f.farm_id) as pig_count,
    (SELECT AVG(weight) FROM pigs WHERE farm_id = f.farm_id) as avg_weight,
    (SELECT SUM(feed_amount) FROM daily_feed WHERE farm_id = f.farm_id) as total_feed
FROM farms f;

-- Optimized query - single join with aggregation
SELECT 
    f.farm_id,
    COUNT(DISTINCT p.pig_id) as pig_count,
    AVG(p.weight) as avg_weight,
    COALESCE(df.total_feed, 0) as total_feed
FROM farms f
LEFT JOIN pigs p ON f.farm_id = p.farm_id
LEFT JOIN (
    SELECT farm_id, SUM(feed_amount) as total_feed
    FROM daily_feed
    GROUP BY farm_id
) df ON f.farm_id = df.farm_id
GROUP BY f.farm_id, df.total_feed;
```

**Index Strategy**
```sql
-- Performance-critical indexes for pig farming system

-- Composite index for time-series queries
CREATE INDEX idx_measurements_farm_date ON pig_measurements (farm_id, measurement_date DESC);

-- Partial index for active pigs only
CREATE INDEX idx_active_pigs ON pigs (farm_id, pig_id) WHERE status = 'active';

-- Functional index for calculated fields
CREATE INDEX idx_feed_efficiency ON daily_feed ((feed_amount / NULLIF(weight_gain, 0)));

-- Index usage verification
SELECT 
    schemaname,
    tablename,
    attname,
    n_distinct,
    correlation
FROM pg_stats 
WHERE tablename IN ('pigs', 'daily_feed', 'pig_measurements')
ORDER BY tablename, attname;
```

## Performance Monitoring

### 1. Application Performance Monitoring (APM)

```python
import time
import psutil
from dataclasses import dataclass
from typing import Dict, List

@dataclass
class PerformanceMetrics:
    """Standard performance metrics collection."""
    response_time: float
    cpu_usage: float
    memory_usage: float
    disk_io: Dict[str, float]
    network_io: Dict[str, float]
    
class PerformanceMonitor:
    """Real-time performance monitoring."""
    
    def __init__(self):
        self.metrics_history: List[PerformanceMetrics] = []
        
    def measure_performance(self, operation_name: str):
        """Decorator for automatic performance measurement."""
        def decorator(func):
            @wraps(func)
            def wrapper(*args, **kwargs):
                # Pre-execution measurements
                start_time = time.perf_counter()
                start_cpu = psutil.cpu_percent()
                start_memory = psutil.virtual_memory().percent
                
                try:
                    result = func(*args, **kwargs)
                    
                    # Post-execution measurements
                    end_time = time.perf_counter()
                    end_cpu = psutil.cpu_percent()
                    end_memory = psutil.virtual_memory().percent
                    
                    # Record metrics
                    metrics = PerformanceMetrics(
                        response_time=end_time - start_time,
                        cpu_usage=end_cpu - start_cpu,
                        memory_usage=end_memory - start_memory,
                        disk_io=self._get_disk_io(),
                        network_io=self._get_network_io()
                    )
                    
                    self.metrics_history.append(metrics)
                    self._check_performance_thresholds(operation_name, metrics)
                    
                    return result
                    
                except Exception as e:
                    self._log_performance_error(operation_name, e)
                    raise
                    
            return wrapper
        return decorator
        
    def _check_performance_thresholds(self, operation: str, metrics: PerformanceMetrics):
        """Alert on performance threshold violations."""
        
        thresholds = {
            'response_time': 2.0,  # 2 seconds
            'cpu_usage': 80.0,     # 80% CPU
            'memory_usage': 85.0   # 85% memory
        }
        
        violations = []
        if metrics.response_time > thresholds['response_time']:
            violations.append(f"Slow response: {metrics.response_time:.2f}s")
            
        if metrics.cpu_usage > thresholds['cpu_usage']:
            violations.append(f"High CPU: {metrics.cpu_usage:.1f}%")
            
        if metrics.memory_usage > thresholds['memory_usage']:
            violations.append(f"High memory: {metrics.memory_usage:.1f}%")
            
        if violations:
            self._alert_performance_issue(operation, violations)
```

### 2. Load Testing & Capacity Planning

```python
import asyncio
import statistics
from concurrent.futures import ThreadPoolExecutor

class LoadTestRunner:
    """Systematic load testing for performance validation."""
    
    async def run_load_test(self, 
                          target_function,
                          concurrent_users: int = 10,
                          test_duration: int = 60,
                          ramp_up_time: int = 10):
        """
        Execute load test with gradual ramp-up and performance measurement.
        """
        
        results = {
            'response_times': [],
            'error_count': 0,
            'total_requests': 0,
            'throughput': 0,
            'percentiles': {}
        }
        
        # Gradual ramp-up to avoid shock loading
        users_per_step = max(1, concurrent_users // ramp_up_time)
        
        async def user_session():
            """Simulate individual user behavior."""
            session_start = time.time()
            
            while time.time() - session_start < test_duration:
                request_start = time.perf_counter()
                
                try:
                    await target_function()
                    response_time = time.perf_counter() - request_start
                    results['response_times'].append(response_time)
                    
                except Exception as e:
                    results['error_count'] += 1
                    
                results['total_requests'] += 1
                
                # Realistic user think time
                await asyncio.sleep(random.uniform(1, 3))
                
        # Start user sessions with ramp-up
        tasks = []
        for step in range(ramp_up_time):
            for _ in range(users_per_step):
                task = asyncio.create_task(user_session())
                tasks.append(task)
                
            await asyncio.sleep(1)  # 1-second ramp-up intervals
            
        # Wait for all sessions to complete
        await asyncio.gather(*tasks)
        
        # Calculate performance statistics
        if results['response_times']:
            results['percentiles'] = {
                'p50': statistics.median(results['response_times']),
                'p95': statistics.quantiles(results['response_times'], n=20)[18],
                'p99': statistics.quantiles(results['response_times'], n=100)[98]
            }
            results['throughput'] = results['total_requests'] / test_duration
            
        return results
```

## Performance Quality Gates

### Pre-Production Performance Validation
```python
def validate_performance_requirements(test_results: dict) -> bool:
    """
    Validate system meets performance requirements before deployment.
    """
    
    requirements = {
        'max_response_time_p95': 2.0,     # 95th percentile < 2s
        'max_response_time_p99': 5.0,     # 99th percentile < 5s  
        'min_throughput': 100,            # 100 requests/second
        'max_error_rate': 0.01,           # < 1% error rate
        'max_cpu_usage': 0.80,            # < 80% CPU utilization
        'max_memory_usage': 0.85          # < 85% memory usage
    }
    
    failures = []
    
    # Response time validation
    if test_results.get('percentiles', {}).get('p95', 0) > requirements['max_response_time_p95']:
        failures.append(f"P95 response time exceeds {requirements['max_response_time_p95']}s")
        
    if test_results.get('percentiles', {}).get('p99', 0) > requirements['max_response_time_p99']:
        failures.append(f"P99 response time exceeds {requirements['max_response_time_p99']}s")
    
    # Throughput validation
    if test_results.get('throughput', 0) < requirements['min_throughput']:
        failures.append(f"Throughput below {requirements['min_throughput']} req/s")
    
    # Error rate validation
    error_rate = test_results.get('error_count', 0) / max(test_results.get('total_requests', 1), 1)
    if error_rate > requirements['max_error_rate']:
        failures.append(f"Error rate {error_rate:.2%} exceeds {requirements['max_error_rate']:.2%}")
        
    if failures:
        print("❌ Performance validation failed:")
        for failure in failures:
            print(f"  - {failure}")
        return False
    else:
        print("✅ All performance requirements met")
        return True
```

Remember: Performance optimization is an iterative process - measure, optimize, validate, repeat. Always optimize the biggest bottlenecks first for maximum impact.
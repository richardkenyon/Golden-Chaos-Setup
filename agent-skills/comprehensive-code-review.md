---
name: comprehensive-code-review
description: Perform thorough code reviews that catch bugs, improve design, and maintain team standards. Use when reviewing pull requests, establishing review standards, or mentoring developers across all technology stacks.
---

# Comprehensive Code Review Excellence

## Overview

Conduct systematic code reviews that improve code quality, catch bugs early, and foster knowledge sharing. Focus on constructive feedback that makes code more maintainable, secure, and performant.

**Core principle:** Code review is collaborative design discussion, not fault-finding. Every comment should make the codebase better.

## Review Framework

### 1. Multi-Pass Review Strategy

**Pass 1: Architecture & Design (5 minutes)**
- Overall approach and design patterns
- API design and interface contracts
- Performance implications of architectural choices
- Maintainability and extensibility concerns

**Pass 2: Implementation Details (15 minutes)**  
- Logic correctness and edge cases
- Error handling and input validation
- Code clarity and readability
- Adherence to coding standards

**Pass 3: Security & Safety (10 minutes)**
- Security vulnerabilities and attack vectors  
- Data validation and sanitization
- Authentication and authorization
- Resource management and cleanup

**Pass 4: Testing & Documentation (5 minutes)**
- Test coverage and quality
- Documentation completeness
- Example usage and API docs
- Deployment considerations

### 2. Review Checklist by Category

**Architecture Review**
```markdown
- [ ] Does the solution fit the existing system architecture?
- [ ] Are design patterns used appropriately?
- [ ] Is the abstraction level appropriate?
- [ ] Will this approach scale with expected load?
- [ ] Are dependencies justified and minimal?
- [ ] Does this follow established conventions?
```

**Code Quality Review**
```markdown  
- [ ] Is the code readable and self-documenting?
- [ ] Are variable and function names descriptive?
- [ ] Is complexity kept to necessary minimum?
- [ ] Are magic numbers and strings eliminated?
- [ ] Is error handling comprehensive?
- [ ] Are edge cases properly handled?
```

**Security Review**
```markdown
- [ ] Are all inputs properly validated?
- [ ] Is authentication/authorization enforced?
- [ ] Are secrets handled securely?
- [ ] Is data properly sanitized for output?
- [ ] Are file operations safe?
- [ ] Is SQL injection prevented?
```

**Performance Review**  
```markdown
- [ ] Are database queries efficient?
- [ ] Is caching used appropriately?
- [ ] Are expensive operations necessary?
- [ ] Will this perform well under load?
- [ ] Are resources properly released?
- [ ] Is memory usage reasonable?
```

## Language-Specific Guidelines

### Python Code Review
```python
# Good: Clear, pythonic code
def calculate_feed_efficiency(daily_weights: List[float], 
                            feed_amounts: List[float]) -> float:
    """
    Calculate feed conversion ratio from daily measurements.
    
    Args:
        daily_weights: List of pig weights in kg
        feed_amounts: List of daily feed amounts in kg
        
    Returns:
        Feed conversion ratio (feed consumed / weight gained)
        
    Raises:
        ValueError: If input lists are empty or different lengths
    """
    if not daily_weights or not feed_amounts:
        raise ValueError("Input lists cannot be empty")
    
    if len(daily_weights) != len(feed_amounts):
        raise ValueError("Weight and feed lists must be same length")
    
    total_weight_gain = daily_weights[-1] - daily_weights[0]
    total_feed = sum(feed_amounts)
    
    if total_weight_gain <= 0:
        raise ValueError("No weight gain detected")
        
    return total_feed / total_weight_gain

# Review focus areas:
# ✅ Type hints for clarity
# ✅ Comprehensive docstring  
# ✅ Input validation with clear error messages
# ✅ Meaningful variable names
# ✅ Edge case handling
```

### JavaScript/TypeScript Review
```typescript
// Good: Well-structured React component with proper error boundaries
interface FeedOptimizerProps {
  farmId: string;
  onOptimizationComplete: (results: OptimizationResult) => void;
}

export const FeedOptimizer: React.FC<FeedOptimizerProps> = ({ 
  farmId, 
  onOptimizationComplete 
}) => {
  const [isLoading, setIsLoading] = useState<boolean>(false);
  const [error, setError] = useState<string | null>(null);
  
  const handleOptimize = useCallback(async () => {
    if (!farmId) {
      setError('Farm ID is required');
      return;
    }
    
    try {
      setIsLoading(true);
      setError(null);
      
      const results = await optimizeFeedSchedule(farmId);
      onOptimizationComplete(results);
      
    } catch (err) {
      const errorMessage = err instanceof Error 
        ? err.message 
        : 'Optimization failed';
      setError(errorMessage);
      
    } finally {
      setIsLoading(false);
    }
  }, [farmId, onOptimizationComplete]);

  // Review focus areas:
  // ✅ Proper TypeScript interfaces
  // ✅ Error boundary implementation
  // ✅ Loading state management  
  // ✅ Input validation
  // ✅ Proper async/await usage
  // ✅ useCallback for performance
};
```

## Review Comment Templates

### Constructive Feedback Patterns

**Bug Detection**
```markdown
🐛 **Potential Bug**: This loop doesn't handle empty arrays
```python
# Current code
for item in items:  # Could crash if items is None
    process(item)

# Suggested fix  
for item in items or []:
    process(item)
```

**Security Issue**
```markdown
🔒 **Security**: SQL injection vulnerability detected
```python
# Vulnerable code
query = f"SELECT * FROM users WHERE id = {user_id}"

# Secure alternative
query = "SELECT * FROM users WHERE id = %s"
cursor.execute(query, (user_id,))
```

**Performance Optimization**
```markdown
⚡ **Performance**: Consider caching this expensive calculation
```python
# Current: Recalculates on every call
def get_optimization_score(farm_data):
    complex_calculation = run_ml_model(farm_data)  # Expensive
    return complex_calculation.score

# Suggested: Add caching
@lru_cache(maxsize=128)
def get_optimization_score(farm_data_hash):
    complex_calculation = run_ml_model(farm_data)
    return complex_calculation.score
```

**Code Clarity**
```markdown
💡 **Clarity**: Consider extracting this complex logic into a named function

The nested conditionals make it hard to follow the business logic. 
Could we extract the validation logic into `validate_feed_parameters()`?
```

**Design Improvement**  
```markdown
🏗️ **Design**: This violates Single Responsibility Principle

This function handles both validation AND calculation. Consider splitting:
- `validate_farm_data()` for input checking
- `calculate_efficiency()` for the core math
```

### Positive Recognition
```markdown
✨ **Nice!** Great use of type hints and comprehensive error handling

👍 **Good catch!** Handling the edge case where feed_amount could be zero

🎯 **Excellent!** This abstraction makes the code much more testable
```

## Review Process Guidelines

### 1. Timeliness Standards
- **Initial review**: Within 24 hours of PR creation
- **Follow-up reviews**: Within 4 hours of updates
- **Final approval**: Same day for small changes, next day for large features

### 2. Review Size Guidelines
- **Small PRs** (< 200 lines): Full detailed review
- **Medium PRs** (200-500 lines): Focus on high-risk areas
- **Large PRs** (> 500 lines): Request smaller chunks or architectural review first

### 3. Blocking vs Non-Blocking Comments

**Blocking Issues (Must Fix Before Merge)**
- Security vulnerabilities
- Functional bugs
- Breaking API changes without migration
- Critical performance regressions
- Missing required tests for new functionality

**Non-Blocking Suggestions (Can Address Later)**
- Code style improvements
- Performance optimizations for non-critical paths
- Additional test cases for edge cases
- Documentation improvements
- Refactoring suggestions

### 4. Reviewer Assignment Strategy

**Domain Expertise**
- Database changes → Database specialist
- Security features → Security-focused reviewer  
- Performance changes → Performance specialist
- API changes → API design reviewer

**Knowledge Sharing**
- Junior developers review senior code (learning)
- Cross-team reviews for shared components
- Rotating reviewers to spread knowledge

## Automated Review Integration

### Pre-Review Automation
```yaml
# GitHub Actions example
name: Pre-Review Checks
on: [pull_request]

jobs:
  automated-review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Run linting
        run: |
          flake8 src/ --max-line-length=88
          black --check src/
          
      - name: Security scan  
        run: bandit -r src/
        
      - name: Type checking
        run: mypy src/
        
      - name: Test coverage
        run: |
          pytest --cov=src --cov-report=xml
          coverage report --fail-under=80
          
      - name: Performance regression test
        run: python scripts/performance_benchmark.py
```

### Review Metrics Tracking
```python
class ReviewMetrics:
    """Track review effectiveness and team health."""
    
    def calculate_review_stats(self, prs_last_month):
        return {
            'avg_review_time': self.average_time_to_first_review(prs_last_month),
            'avg_iterations': self.average_review_iterations(prs_last_month),
            'bug_detection_rate': self.bugs_found_in_review(prs_last_month),
            'knowledge_sharing_score': self.cross_team_reviews(prs_last_month),
            'reviewer_distribution': self.reviewer_workload_balance(prs_last_month)
        }
        
    def identify_review_bottlenecks(self):
        """Find process improvements needed."""
        return {
            'slow_reviewers': self.find_consistently_slow_reviewers(),
            'overloaded_reviewers': self.find_overloaded_reviewers(), 
            'under_reviewed_areas': self.find_areas_lacking_expertise(),
            'high_iteration_prs': self.find_prs_with_many_rounds()
        }
```

## Quality Standards

**Excellent Code Review:**
- Catches bugs before they reach production
- Improves code maintainability and readability  
- Shares knowledge across team members
- Maintains consistent coding standards
- Provides constructive, actionable feedback
- Balances thoroughness with development velocity

**Review Red Flags:**
- ❌ Only checking syntax/style (missing logic review)
- ❌ Nitpicking formatting when automated tools should handle it
- ❌ Approving without understanding the changes
- ❌ Personal preference comments without clear benefit
- ❌ Blocking PRs for non-critical improvements
- ❌ Taking > 48 hours for initial review without communication

Remember: Great code reviews are collaborative conversations about building better software together.
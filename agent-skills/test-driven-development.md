---
name: test-driven-development  
description: Use when implementing any feature or bugfix, before writing implementation code
---

# Test-Driven Development (TDD)

## Overview

Write the test first. Watch it fail. Write minimal code to pass.

**Core principle:** If you didn't watch the test fail, you don't know if it tests the right thing.

**Violating the letter of the rules is violating the spirit of the rules.**

## When to Use

**Always:**
- New features
- Bug fixes
- Refactoring
- Behavior changes

**Exceptions (ask your human partner):**
- Throwaway prototypes
- Generated code
- Configuration files

Thinking "skip TDD just this once"? Stop. That's rationalization.

## The Red-Green-Refactor Cycle

### Red Phase: Write a Failing Test

1. **Write the simplest test that describes the next behavior**
2. **Run it and watch it fail** (this is critical)
3. **Verify the failure reason** (should fail for expected reasons)

```python
# Example: Red phase
def test_calculate_discount_applies_10_percent_to_premium_customers():
    customer = Customer(type="premium")
    order = Order(total=100)
    
    discount = calculate_discount(customer, order)
    
    assert discount == 10.0
```

### Green Phase: Make the Test Pass

1. **Write the minimal code to make the test pass**
2. **Don't worry about perfect design yet**
3. **Only implement what the test requires**

```python
# Example: Green phase (minimal implementation)
def calculate_discount(customer, order):
    if customer.type == "premium":
        return order.total * 0.1
    return 0
```

### Refactor Phase: Improve the Code

1. **Improve design without changing behavior**
2. **All tests must still pass**
3. **Look for duplication, naming, structure**

```python
# Example: Refactor phase
class DiscountCalculator:
    PREMIUM_RATE = 0.1
    
    def calculate(self, customer, order):
        if customer.is_premium():
            return order.total * self.PREMIUM_RATE
        return 0
```

## Key Principles

### 1. One Test, One Behavior
Each test should verify exactly one behavior or business rule.

```python
# Good - tests one thing
def test_premium_customers_get_discount():
    # ...

# Bad - tests multiple things
def test_discount_calculation_and_validation():
    # ...
```

### 2. Start with the Simplest Case
Don't jump to complex scenarios. Build up gradually.

```python
# Start with this:
def test_no_discount_for_regular_customers():
    # ...

# Before this:
def test_complex_multi_tier_discount_with_special_cases():
    # ...
```

### 3. Test Names Should Be Specifications
Test names should describe the behavior in business terms.

```python
# Good
def test_premium_customers_receive_10_percent_discount():

# Bad  
def test_calculate_discount():
```

### 4. Always See Red First
If you write code without seeing a test fail, you don't know if the test works.

## Common Patterns

### Testing Exceptions
```python
def test_throws_error_for_negative_amounts():
    with pytest.raises(ValueError, match="Amount cannot be negative"):
        process_payment(-100)
```

### Testing Side Effects
```python
def test_sends_confirmation_email():
    email_service = Mock()
    process_order(order, email_service)
    
    email_service.send.assert_called_once_with(
        to=order.customer.email,
        subject="Order Confirmation"
    )
```

### Testing State Changes
```python
def test_marks_order_as_processed():
    order = Order(status="pending")
    
    process_order(order)
    
    assert order.status == "processed"
```

## Anti-Patterns to Avoid

### Writing Tests After Implementation
❌ **Wrong:** Write code, then add tests to match what you built
✅ **Right:** Write test first, then implement to make it pass

### Testing Implementation Details
❌ **Wrong:** Testing how something works internally
✅ **Right:** Testing what the public interface produces

### One Giant Test Method
❌ **Wrong:** One test that verifies everything
✅ **Right:** Many small focused tests

### Skipping the Red Phase
❌ **Wrong:** Writing a test that passes immediately
✅ **Right:** Watch every test fail before making it pass

## Quality Gates

Before moving forward, verify:

**After Red Phase:**
- [ ] Test runs and fails
- [ ] Test fails for the expected reason
- [ ] Test name clearly describes the behavior

**After Green Phase:**
- [ ] Test now passes
- [ ] Only wrote code needed to pass the test
- [ ] All existing tests still pass

**After Refactor Phase:**
- [ ] Code is cleaner/better structured
- [ ] All tests still pass
- [ ] No new functionality was added

## Emergency Protocol

Even when rushed:
1. **Write a minimal test** - even one assertion
2. **Watch it fail** - don't skip this
3. **Make it pass** - implement the behavior
4. **Clean up later** - schedule refactoring if needed

**Remember:** TDD isn't slower. It prevents the debug-fix-retest cycle that actually wastes time.
---
name: mathematical-modeling
description: Design systems with rigorous mathematical foundations, optimization principles, and quantitative validation. Use when building systems that require mathematical precision, optimization problems, or algorithmic approaches with theoretical grounding.
---

# Mathematical Foundation Design

## Overview

Build systems grounded in mathematical principles rather than heuristics. Apply optimization theory, statistical methods, and algorithmic approaches with rigorous validation and clear theoretical foundations.

**Core principle:** Mathematical models provide predictable, debuggable, and optimizable system behavior. Every algorithm should have theoretical justification and empirical validation.

## When to Use

**Always:**
- Optimization problems (resource allocation, scheduling, routing)
- Machine learning and AI systems
- Financial calculations and risk models
- Performance analysis and capacity planning
- Algorithm design and analysis

**Especially when:**
- System behavior must be predictable and explainable
- Performance guarantees are required
- Optimization is critical to business value
- Regulatory compliance demands mathematical rigor
- Scaling behavior needs theoretical understanding

## Mathematical Modeling Framework

### 1. Problem Formulation

**Define the Mathematical Structure**
```python
"""
Problem: Feed Cost Optimization
Mathematical Formulation:

Minimize: C = Σ(i=1 to n) c_i * x_i
Subject to:
- Nutritional constraints: Σ(i=1 to n) n_ij * x_i ≥ N_j for all nutrients j
- Budget constraint: Σ(i=1 to n) c_i * x_i ≤ B
- Non-negativity: x_i ≥ 0 for all ingredients i

Where:
- x_i = amount of ingredient i to include
- c_i = cost per unit of ingredient i  
- n_ij = amount of nutrient j in ingredient i
- N_j = minimum required amount of nutrient j
- B = total budget available
"""

class FeedOptimizationModel:
    def __init__(self, ingredients, nutrients, requirements, budget):
        self.ingredients = ingredients  # List of available ingredients
        self.nutrients = nutrients      # Nutritional content matrix
        self.requirements = requirements # Minimum nutritional requirements
        self.budget = budget           # Budget constraint
        
    def formulate_linear_program(self):
        """Convert to standard LP form for solver."""
        pass
```

### 2. Theoretical Foundation

**Algorithm Complexity Analysis**
```python
def analyze_complexity(problem_size):
    """
    Complexity Analysis for Feed Optimization:
    
    Problem: Linear Programming with n variables, m constraints
    - Simplex Algorithm: O(2^n) worst case, O(n^3) average case
    - Interior Point: O(n^3 * log(1/ε)) where ε is precision
    
    For our application:
    - n ≈ 50 ingredients
    - m ≈ 20 nutritional constraints  
    - Expected runtime: O(50^3) = 125,000 operations
    - With modern CPU: < 1ms solution time
    """
    variables = problem_size['variables']
    constraints = problem_size['constraints']
    
    # Theoretical bounds
    simplex_worst = 2 ** variables
    simplex_average = variables ** 3
    interior_point = (variables ** 3) * math.log(1/1e-6)
    
    return {
        'simplex_worst_case': simplex_worst,
        'simplex_average': simplex_average,
        'interior_point': interior_point
    }
```

**Convergence Guarantees**
```python
class GradientDescentOptimizer:
    """
    Theoretical Foundation:
    
    For convex functions with L-Lipschitz continuous gradients:
    - Convergence rate: O(1/k) where k is iteration count
    - With strong convexity μ: O((L/μ)^k) exponential convergence
    
    Practical implications:
    - Need condition number L/μ for convergence speed
    - Step size α ≤ 2/(L+μ) for guaranteed convergence
    """
    
    def __init__(self, L_lipschitz, mu_strong_convex=None):
        self.L = L_lipschitz
        self.mu = mu_strong_convex
        self.step_size = self._compute_optimal_step_size()
        
    def _compute_optimal_step_size(self):
        if self.mu:
            return 2 / (self.L + self.mu)  # Strongly convex case
        else:
            return 1 / self.L              # Convex case
```

### 3. Statistical Validation

**Model Validation Framework**
```python
class ModelValidator:
    def __init__(self, model, validation_data):
        self.model = model
        self.data = validation_data
        
    def validate_assumptions(self):
        """
        Statistical tests for model assumptions:
        1. Linearity assumption (for linear models)
        2. Independence of residuals  
        3. Homoscedasticity (constant variance)
        4. Normality of residuals
        """
        results = {}
        
        # Linearity test
        results['linearity'] = self._test_linearity()
        
        # Independence test (Durbin-Watson)
        results['independence'] = self._durbin_watson_test()
        
        # Homoscedasticity (Breusch-Pagan)  
        results['homoscedasticity'] = self._breusch_pagan_test()
        
        # Normality (Shapiro-Wilk)
        results['normality'] = self._shapiro_wilk_test()
        
        return results
        
    def cross_validation(self, k_folds=5):
        """
        K-fold cross-validation with confidence intervals.
        
        Returns:
        - Mean performance and confidence interval
        - Performance stability metrics
        - Overfitting detection
        """
        fold_results = []
        
        for train_idx, val_idx in self._generate_folds(k_folds):
            train_data = self.data.iloc[train_idx]
            val_data = self.data.iloc[val_idx]
            
            # Train model on fold
            fold_model = self.model.fit(train_data)
            
            # Validate on holdout
            performance = fold_model.evaluate(val_data)
            fold_results.append(performance)
            
        # Statistical analysis of results
        mean_performance = np.mean(fold_results)
        std_performance = np.std(fold_results)
        confidence_interval = self._compute_confidence_interval(fold_results)
        
        return {
            'mean_performance': mean_performance,
            'std_performance': std_performance,
            'confidence_interval': confidence_interval,
            'stability_score': 1 - (std_performance / mean_performance)
        }
```

## Core Mathematical Patterns

### 1. Optimization Problems

**Linear Programming Template**
```python
from scipy.optimize import linprog

def solve_resource_allocation(costs, constraints_matrix, constraints_bounds, bounds=None):
    """
    Generic linear programming solver for resource allocation.
    
    Minimize: c^T * x
    Subject to: A * x ≤ b, bounds on x
    
    Args:
        costs: Objective function coefficients
        constraints_matrix: Constraint coefficient matrix A
        constraints_bounds: Right-hand side vector b  
        bounds: Variable bounds [(min, max), ...]
    
    Returns:
        Optimal solution with sensitivity analysis
    """
    result = linprog(
        c=costs,
        A_ub=constraints_matrix,
        b_ub=constraints_bounds,
        bounds=bounds,
        method='highs'  # Modern efficient solver
    )
    
    if result.success:
        return {
            'optimal_solution': result.x,
            'optimal_value': result.fun,
            'shadow_prices': result.slack,  # Sensitivity to constraint changes
            'reduced_costs': result.reduced_costs  # Sensitivity to cost changes
        }
    else:
        raise OptimizationError(f"Optimization failed: {result.message}")
```

**Nonlinear Optimization**
```python
from scipy.optimize import minimize

def solve_nonlinear_optimization(objective, constraints, initial_guess, method='SLSQP'):
    """
    Nonlinear optimization with constraint handling.
    
    For problems where linear assumptions don't hold.
    """
    
    def objective_wrapper(x):
        """Add numerical stability and gradient checking."""
        try:
            value = objective(x)
            if not np.isfinite(value):
                return 1e10  # Penalty for invalid solutions
            return value
        except:
            return 1e10
            
    # Multiple starting points for global optimization
    best_result = None
    best_value = float('inf')
    
    starting_points = generate_diverse_starts(initial_guess, n_starts=10)
    
    for start in starting_points:
        try:
            result = minimize(
                objective_wrapper,
                start,
                method=method,
                constraints=constraints,
                options={'disp': False}
            )
            
            if result.success and result.fun < best_value:
                best_result = result
                best_value = result.fun
                
        except Exception as e:
            continue  # Try next starting point
            
    return best_result
```

### 2. Stochastic Models

**Monte Carlo Simulation**
```python
class MonteCarloSimulator:
    """
    Framework for uncertainty quantification and risk analysis.
    """
    
    def __init__(self, model, parameter_distributions):
        self.model = model
        self.distributions = parameter_distributions
        
    def run_simulation(self, n_samples=10000, confidence_levels=[0.95, 0.99]):
        """
        Run Monte Carlo simulation with statistical analysis.
        
        Returns confidence intervals, risk metrics, and sensitivity analysis.
        """
        results = []
        
        # Generate parameter samples
        parameter_samples = self._sample_parameters(n_samples)
        
        # Run model for each sample
        for params in parameter_samples:
            try:
                result = self.model.run(params)
                results.append(result)
            except Exception as e:
                # Handle model failures gracefully
                results.append(np.nan)
                
        results = np.array(results)
        valid_results = results[~np.isnan(results)]
        
        # Statistical analysis
        analysis = {}
        analysis['mean'] = np.mean(valid_results)
        analysis['std'] = np.std(valid_results)
        analysis['success_rate'] = len(valid_results) / len(results)
        
        # Confidence intervals
        for level in confidence_levels:
            alpha = 1 - level
            lower = np.percentile(valid_results, 100 * alpha/2)
            upper = np.percentile(valid_results, 100 * (1 - alpha/2))
            analysis[f'ci_{level}'] = (lower, upper)
            
        # Risk metrics
        analysis['var_95'] = np.percentile(valid_results, 5)  # Value at Risk
        analysis['expected_shortfall'] = np.mean(valid_results[valid_results <= analysis['var_95']])
        
        return analysis
        
    def sensitivity_analysis(self):
        """
        Compute sensitivity of outputs to input parameters using Sobol indices.
        """
        from SALib.sample import saltelli
        from SALib.analyze import sobol
        
        # Define parameter space
        problem = {
            'num_vars': len(self.distributions),
            'names': list(self.distributions.keys()),
            'bounds': [dist.bounds for dist in self.distributions.values()]
        }
        
        # Generate samples for Sobol analysis
        param_values = saltelli.sample(problem, N=1024)
        
        # Evaluate model
        Y = np.array([self.model.run(params) for params in param_values])
        
        # Compute Sobol indices
        Si = sobol.analyze(problem, Y)
        
        return Si
```

### 3. Time Series and Dynamical Systems

**State Space Models**
```python
class StateSpaceModel:
    """
    General framework for time series modeling with mathematical rigor.
    
    State equation: x_{t+1} = F*x_t + G*u_t + w_t
    Observation equation: y_t = H*x_t + v_t
    
    Where w_t ~ N(0,Q), v_t ~ N(0,R)
    """
    
    def __init__(self, F, G, H, Q, R, initial_state):
        self.F = F  # State transition matrix
        self.G = G  # Control matrix  
        self.H = H  # Observation matrix
        self.Q = Q  # Process noise covariance
        self.R = R  # Observation noise covariance
        self.x = initial_state
        self.P = np.eye(len(initial_state))  # Initial covariance
        
    def predict(self, u=None):
        """
        Predict next state using Kalman filter equations.
        
        Mathematical foundation:
        - Prediction: x_{t|t-1} = F*x_{t-1|t-1} + G*u_t
        - Covariance: P_{t|t-1} = F*P_{t-1|t-1}*F^T + Q
        """
        if u is None:
            u = np.zeros(self.G.shape[1])
            
        # State prediction
        x_pred = self.F @ self.x + self.G @ u
        
        # Covariance prediction  
        P_pred = self.F @ self.P @ self.F.T + self.Q
        
        return x_pred, P_pred
        
    def update(self, y, x_pred, P_pred):
        """
        Update state estimate with new observation.
        
        Mathematical foundation:
        - Innovation: v = y - H*x_{t|t-1}
        - Innovation covariance: S = H*P_{t|t-1}*H^T + R
        - Kalman gain: K = P_{t|t-1}*H^T*S^(-1)
        - State update: x_{t|t} = x_{t|t-1} + K*v
        - Covariance update: P_{t|t} = (I - K*H)*P_{t|t-1}
        """
        # Innovation
        innovation = y - self.H @ x_pred
        
        # Innovation covariance
        S = self.H @ P_pred @ self.H.T + self.R
        
        # Kalman gain
        K = P_pred @ self.H.T @ np.linalg.inv(S)
        
        # Update estimates
        self.x = x_pred + K @ innovation
        self.P = (np.eye(len(self.x)) - K @ self.H) @ P_pred
        
        return self.x, self.P
```

## Quality Assurance

### Mathematical Verification

**Unit Tests for Mathematical Properties**
```python
def test_optimization_properties():
    """Test mathematical properties of optimization algorithms."""
    
    # Test convexity preservation
    def test_convex_combination():
        x1, x2 = generate_feasible_points()
        lambda_val = 0.3
        combo = lambda_val * x1 + (1 - lambda_val) * x2
        assert is_feasible(combo), "Convex combination should be feasible"
        
    # Test optimality conditions (KKT conditions for constrained optimization)
    def test_kkt_conditions():
        solution = solve_optimization_problem()
        assert check_stationarity(solution), "Gradient should be zero at optimum"
        assert check_primal_feasibility(solution), "Solution should satisfy constraints"
        assert check_dual_feasibility(solution), "Dual variables should be non-negative"
        assert check_complementary_slackness(solution), "KKT complementarity should hold"
        
    # Test numerical stability
    def test_condition_number():
        A = get_constraint_matrix()
        cond_num = np.linalg.cond(A)
        assert cond_num < 1e12, f"Matrix is ill-conditioned: {cond_num}"
```

**Convergence Testing**
```python
def test_algorithm_convergence():
    """Verify theoretical convergence guarantees empirically."""
    
    problem = create_test_problem()
    
    # Test different starting points
    for _ in range(10):
        start = generate_random_start()
        solution, iterations = solve_with_tracking(problem, start)
        
        # Verify convergence to same solution
        assert np.allclose(solution, expected_solution, rtol=1e-6)
        
        # Verify convergence rate matches theory
        convergence_rate = analyze_convergence_rate(iterations)
        assert convergence_rate <= theoretical_bound * 1.1  # Allow 10% tolerance
```

### Performance Validation

**Benchmarking Against Theory**
```python
def benchmark_algorithm_performance():
    """Compare actual performance to theoretical predictions."""
    
    problem_sizes = [10, 50, 100, 500, 1000]
    
    for size in problem_sizes:
        problem = generate_problem(size)
        
        # Time the algorithm
        start_time = time.time()
        solution = solve(problem)
        actual_time = time.time() - start_time
        
        # Compare to theoretical complexity
        theoretical_time = theoretical_complexity(size)
        
        assert actual_time <= theoretical_time * 2.0, \
            f"Algorithm too slow for size {size}: {actual_time} vs {theoretical_time}"
```

## Documentation Standards

**Mathematical Specification**
```python
class OptimizationAlgorithm:
    """
    Primal-Dual Interior Point Method for Linear Programming
    
    Mathematical Formulation:
        min c^T x
        s.t. Ax = b
             x ≥ 0
    
    Algorithm:
        1. Initialize (x⁰, λ⁰, s⁰) satisfying x⁰ > 0, s⁰ > 0
        2. While not converged:
           a) Solve Newton system for search direction
           b) Compute step size maintaining positivity  
           c) Update variables: x^{k+1} = x^k + α*Δx
        3. Return primal solution x*
    
    Convergence:
        - Polynomial time: O(n^{3.5} log(1/ε))
        - Superlinear convergence near solution
        
    References:
        - Nocedal & Wright, "Numerical Optimization", Chapter 14
        - Boyd & Vandenberghe, "Convex Optimization", Chapter 11
    """
```

Remember: Mathematical rigor enables predictable system behavior and provides theoretical guarantees for performance and correctness.
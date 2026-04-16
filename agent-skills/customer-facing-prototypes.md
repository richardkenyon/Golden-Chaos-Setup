---
name: customer-facing-prototypes
description: Build compelling demos, POCs, and customer presentations with proper narratives, validated numbers, and professional execution. Use when creating customer-facing prototypes, interactive demos, or sales presentations.
---

# Customer-Facing Prototypes & Demos

## Overview

Create compelling, credible demonstrations that tell a clear story and drive customer decisions. Focus on narrative structure, number validation, and professional execution that builds confidence rather than raising questions.

**Core principle:** Every demo element must serve the customer's decision-making process and be defensible under scrutiny.

## When to Use

**Always:**
- Customer presentations and sales demos  
- Proof-of-concept development
- Trade show demonstrations
- Board presentations
- Investor pitches

**Especially when:**
- High-stakes customer meetings
- Competitive evaluations
- Large deal negotiations
- Technical buyers in the audience
- Claims need regulatory compliance

## Demo Development Framework

### 1. Macro Frame First (Before Any Code)

**The 3-Sentence Executive Summary**
```markdown
## Executive Summary Template

**What (The Problem):** [Industry] wastes $X billion annually on [specific inefficiency]

**So What (Cost of Inaction):** Each [customer unit] loses $Y per [time period] due to [root cause]  

**Now What (Our Solution):** Our [approach] reduces [waste metric] by Z%, delivering $[value] in [timeframe]

Example:
- **What:** Pig farming wastes $2.1B annually on inefficient feed conversion
- **So What:** Each farm loses $47,000/year due to suboptimal feed timing and composition  
- **Now What:** Our AI optimization reduces feed waste by 18%, delivering $8,500/month per farm
```

**Numbers Foundation Document**
Create `numbers.md` with every base number and its source:
```markdown
# Numbers Foundation - Feed Optimization Demo

## Base Numbers (with Sources)

| Number | Value | Source | Date | Notes |
|--------|--------|--------|------|-------|
| US Pig Farms | 67,000 | USDA Census 2022 | Jan 2023 | Commercial operations only |
| Avg Farm Size | 2,400 head | NASS Report 2023 | Mar 2023 | Finishing operations |
| Feed Cost/Pig | $312 | Iowa State Extension | Jun 2023 | Corn at $4.50/bu |
| FCR Industry Avg | 2.85:1 | National Pork Board | Dec 2022 | Nursery to market |
| Waste % Baseline | 12-15% | Journal Ag Science | Aug 2023 | Peer reviewed |

## Derived Calculations
- Total US Feed Market: 67k farms × 2.4k pigs × $312 = $50.1B
- Addressable Waste: $50.1B × 13.5% = $6.8B annually
- Per-Farm Impact: $6.8B ÷ 67k farms = $101k/farm/year potential
```

### 2. Scenario Development

**One-Sentence Scenario Descriptions**
Each scenario must be defensible in one sentence:

```markdown
## Scenario Catalog

**Scenario 0 - Big Picture**  
"Show the $2.1B waste problem across US pig farming and how 18% efficiency gains deliver industry transformation."

**Scenario 1 - Weight Journey**
"Demonstrate AI-optimized feed scheduling that reduces time-to-market by 8 days, worth $47 per pig."

**Scenario 2 - FCR Cliff**  
"Visualize the feed conversion rate cliff after day 120 and how early intervention saves $12,000 per batch."

**Scenario 3 - Real-time Alerts**
"Show predictive alerts that catch feed efficiency drops 3 days before visible symptoms, preventing $8,500 losses."
```

**Talk Track Before Chart**
For each scenario, write presenter script BEFORE building visuals:

```markdown
# Scenario 1: Weight Journey - Talk Track

## Opening (10 seconds)
"Let me show you a typical pig's journey from nursery to market, and where we lose money."

## Setup Phase (20 seconds)  
- "Here's a 40-pound pig entering the finishing barn"
- "Industry standard says 150 days to reach 280 pounds"
- "But watch what happens with optimized feeding..."

## Revelation Phase (30 seconds)
- "Our AI adjusts feed composition daily based on growth patterns"  
- "Same genetics, same facilities - but 8 days faster to market"
- "That's $47 additional profit per pig"

## Impact Phase (20 seconds)
- "For a 2,400-head operation, that's $113,000 additional profit per cycle"
- "With 2.3 cycles per year, we're talking $260,000 annual impact"
- "From software alone - no new facilities, no new genetics"

## Transition (10 seconds)  
"Now let me show you how we catch problems before they cost you money..."
```

### 3. Visual Design Standards

**Chart Design Principles**
```python
# Matplotlib configuration for professional demos
import matplotlib.pyplot as plt
import matplotlib.patches as patches

def setup_demo_style():
    """Configure matplotlib for customer-facing presentations."""
    
    plt.rcParams.update({
        # Font settings - readable at 3 meters
        'font.size': 14,
        'axes.titlesize': 18,
        'axes.labelsize': 16,
        'xtick.labelsize': 14,
        'ytick.labelsize': 14,
        'legend.fontsize': 12,
        
        # Professional color palette
        'axes.prop_cycle': plt.cycler('color', [
            '#1f77b4', '#ff7f0e', '#2ca02c', '#d62728',  # Blue, Orange, Green, Red
            '#9467bd', '#8c564b', '#e377c2', '#7f7f7f'   # Purple, Brown, Pink, Gray
        ]),
        
        # Clean appearance
        'axes.spines.top': False,
        'axes.spines.right': False,
        'axes.grid': True,
        'grid.alpha': 0.3,
        'figure.facecolor': 'white'
    })

def create_locked_axes(x_range, y_range):
    """Lock axis ranges to prevent auto-scaling during animation."""
    fig, ax = plt.subplots(figsize=(12, 8))
    ax.set_xlim(x_range)
    ax.set_ylim(y_range)
    return fig, ax

def add_annotation(ax, x, y, text, arrow_props=None):
    """Add professional annotations readable at distance."""
    if arrow_props is None:
        arrow_props = dict(
            arrowstyle='->',
            color='red',
            lw=2,
            connectionstyle="arc3,rad=0.1"
        )
    
    ax.annotate(
        text, 
        xy=(x, y), 
        xytext=(x+0.1, y+0.1),
        fontsize=16,
        fontweight='bold',
        bbox=dict(boxstyle="round,pad=0.3", facecolor="yellow", alpha=0.7),
        arrowprops=arrow_props
    )
```

**Animation Guidelines**
```python
def create_smooth_animation(data_points, duration_ms=3000):
    """
    Create smooth animations that support narrative flow.
    
    Rules:
    1. Never auto-scale axes during animation
    2. Foreshadow key moments with faint markers
    3. Sync animation beats with talk track timing
    4. Include pause points for presenter emphasis
    """
    
    # Calculate frame timing
    fps = 30
    total_frames = int(duration_ms / 1000 * fps)
    frames_per_point = total_frames // len(data_points)
    
    def animate_frame(frame):
        # Clear previous frame
        ax.clear()
        
        # Redraw static elements
        setup_base_chart()
        
        # Calculate current data point
        current_point = min(frame // frames_per_point, len(data_points) - 1)
        
        # Draw data up to current point
        ax.plot(data_points[:current_point+1], 'b-', linewidth=3)
        
        # Foreshadow upcoming points (faint)
        if current_point < len(data_points) - 1:
            ax.plot(data_points[current_point:], 'b--', alpha=0.3, linewidth=1)
            
        # Add dynamic annotations at key moments
        if current_point in key_moments:
            add_key_annotation(current_point)
            
    return animate_frame
```

### 4. Data Integrity & Validation

**Number Traceability System**
```python
class NumberValidator:
    """Ensure all demo numbers are traceable and defensible."""
    
    def __init__(self, numbers_file_path):
        self.numbers_db = self.load_numbers_database(numbers_file_path)
        
    def validate_calculation(self, calc_name, inputs, formula, expected_result):
        """
        Validate a calculation chain with full traceability.
        
        Example:
        validator.validate_calculation(
            "per_farm_annual_impact",
            inputs={"waste_pct": 0.135, "feed_cost": 50.1e9, "farms": 67000},
            formula="(waste_pct * feed_cost) / farms", 
            expected_result=101000
        )
        """
        # Verify all inputs are in numbers database
        for input_name, value in inputs.items():
            db_entry = self.numbers_db.get(input_name)
            assert db_entry, f"Input {input_name} not in numbers database"
            assert abs(db_entry['value'] - value) < 0.01, f"Input {input_name} mismatch"
            
        # Execute calculation
        actual_result = eval(formula, inputs)
        
        # Validate result
        assert abs(actual_result - expected_result) / expected_result < 0.05, \
            f"Calculation {calc_name} failed: {actual_result} vs {expected_result}"
            
        return True
        
    def cross_reference_external_docs(self, external_sources):
        """
        Cross-check demo numbers against proposals, RFPs, competitor analysis.
        
        Prevents embarrassing contradictions in customer meetings.
        """
        discrepancies = []
        
        for source_name, source_data in external_sources.items():
            for number_name, external_value in source_data.items():
                if number_name in self.numbers_db:
                    internal_value = self.numbers_db[number_name]['value']
                    if abs(internal_value - external_value) / external_value > 0.1:
                        discrepancies.append({
                            'number': number_name,
                            'internal': internal_value,
                            'external': external_value,
                            'source': source_name,
                            'difference_pct': abs(internal_value - external_value) / external_value
                        })
                        
        return discrepancies
```

**Research Alignment Verification**
```python
def verify_research_claims(scenario_claims, research_database):
    """
    Ensure all performance claims are supported by research evidence.
    
    Links demo scenarios to research basis documented elsewhere.
    """
    
    verification_report = {}
    
    for scenario, claims in scenario_claims.items():
        scenario_verification = []
        
        for claim in claims:
            # Find supporting research
            supporting_papers = research_database.find_supporting_evidence(claim)
            
            if not supporting_papers:
                scenario_verification.append({
                    'claim': claim,
                    'status': 'UNSUPPORTED',
                    'risk': 'HIGH',
                    'action': 'Remove claim or find supporting research'
                })
            elif len(supporting_papers) == 1 and supporting_papers[0]['confidence'] == 'LOW':
                scenario_verification.append({
                    'claim': claim,
                    'status': 'WEAK_SUPPORT', 
                    'risk': 'MEDIUM',
                    'action': 'Add confidence qualifier or find additional support'
                })
            else:
                scenario_verification.append({
                    'claim': claim,
                    'status': 'SUPPORTED',
                    'papers': supporting_papers,
                    'risk': 'LOW'
                })
                
        verification_report[scenario] = scenario_verification
        
    return verification_report
```

### 5. Execution Standards

**Pre-Demo Checklist**
```markdown
## Technical Verification
- [ ] All scenarios run end-to-end without errors
- [ ] Axis ranges locked (no auto-scaling surprises)
- [ ] Animations sync with talk track timing  
- [ ] All dollar figures traceable to numbers.md
- [ ] No placeholder text or "lorem ipsum"
- [ ] Legend entries match chart elements exactly
- [ ] Text readable at 3-meter distance

## Content Verification  
- [ ] All claims cross-referenced against external materials
- [ ] Research citations available for technical questions
- [ ] Alternative explanations prepared for key metrics
- [ ] Competitive differentiation points highlighted
- [ ] Risk mitigation messages prepared

## Logistics Verification
- [ ] Backup demo environment tested
- [ ] Screen resolution/projection tested
- [ ] Audio levels checked for embedded media
- [ ] Handoff materials prepared
- [ ] Demo timing validated with full run-through
```

**Live Demo Resilience**
```python
class DemoController:
    """Robust demo execution with graceful failure handling."""
    
    def __init__(self):
        self.backup_data = self.load_static_backup()
        self.current_scenario = None
        self.fallback_mode = False
        
    def execute_scenario(self, scenario_name):
        """Execute scenario with automatic fallback to static content."""
        try:
            # Attempt live calculation
            result = self.run_live_scenario(scenario_name)
            self.fallback_mode = False
            return result
            
        except Exception as e:
            # Log error but continue with backup
            self.log_demo_error(scenario_name, str(e))
            self.fallback_mode = True
            return self.backup_data[scenario_name]
            
    def validate_before_demo(self):
        """Pre-flight check of all demo components."""
        issues = []
        
        # Test each scenario
        for scenario in self.get_all_scenarios():
            try:
                self.run_live_scenario(scenario, dry_run=True)
            except Exception as e:
                issues.append(f"Scenario {scenario} failed: {e}")
                
        # Validate data integrity
        for number in self.get_critical_numbers():
            if not self.validate_number_source(number):
                issues.append(f"Number {number} lacks valid source")
                
        return issues
```

## Quality Gates

**Before Customer Presentation:**
- [ ] "What if they push back on this number?" answered for every claim
- [ ] All scenarios tested in presentation environment
- [ ] Backup static version prepared for each dynamic element  
- [ ] Research citations ready for technical deep-dives
- [ ] Competitive responses prepared
- [ ] Success metrics defined and measurable

**Demo Excellence Indicators:**
- Customer asks "how soon can we start?" instead of "how does this work?"
- Technical buyers engage with implementation details
- No requests to "go back to that slide" due to unclear content
- Questions focus on business impact, not technical credibility
- Follow-up meetings scheduled before demo ends

**Common Demo Anti-Patterns:**
- ❌ "This should work..." (uncertainty kills confidence)
- ❌ Placeholder data or "sample" results
- ❌ Technical explanations that lose business audience
- ❌ Claims that can't be defended under scrutiny
- ❌ Features showcase without business value connection

Remember: Customer demos are designed user experiences. Every element should move the customer closer to a purchasing decision.
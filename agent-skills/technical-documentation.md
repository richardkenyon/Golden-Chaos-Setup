---
name: technical-documentation
description: Create comprehensive, discoverable technical documentation that serves different audiences and stays current with code changes. Use when writing READMEs, API docs, architecture guides, or any technical communication.
---

# Technical Documentation Excellence

## Overview

Create documentation that developers actually use. Focus on clarity, completeness, and maintainability. Documentation should be discoverable, scannable, and actionable.

**Core principle:** Documentation is a user interface for your system. Design it like you would any other interface - with user needs and workflows in mind.

## When to Use

**Always:**
- Creating new repositories or projects
- Adding new features or APIs
- Architectural decisions or changes
- Onboarding processes
- Release notes and changelogs

**Especially when:**
- Team members repeatedly ask the same questions
- Deployment or setup processes are complex
- System behavior is non-obvious
- External teams need to integrate
- New developers join the team

## Documentation Hierarchy

### 1. Discovery Layer (README.md)
**Purpose**: Get someone from "what is this?" to "running locally" in < 5 minutes

**Structure:**
```markdown
# Project Name
One-line description of what this does.

## Quick Start
Three commands to get running:
1. Install dependencies
2. Run locally  
3. Run tests

## What's Here
Brief overview of main components.

## Next Steps
- [API Documentation](docs/api.md)
- [Architecture Guide](docs/architecture.md)  
- [Contributing Guide](docs/contributing.md)
```

### 2. Getting Started Layer
**Purpose**: Get someone productive within 30 minutes

**Include:**
- Installation requirements and steps
- Development environment setup
- First meaningful task walkthrough
- Common troubleshooting

### 3. Reference Layer
**Purpose**: Answer specific questions during development

**Include:**
- API documentation
- Configuration options
- Command references
- Error codes and solutions

### 4. Deep Dive Layer
**Purpose**: Understand system design and make changes

**Include:**
- Architecture decisions
- Design patterns used
- Performance characteristics
- Security considerations

## Documentation Types and Standards

### API Documentation

**For REST APIs:**
```markdown
## Authentication
All requests require API key in header: `Authorization: Bearer <token>`

## Endpoints

### GET /users/{id}
Get user by ID.

**Parameters:**
- `id` (path, required): User identifier

**Response:**
```json
{
  "id": "123",
  "name": "John Doe",
  "email": "john@example.com"
}
```

**Error Responses:**
- `404`: User not found
- `401`: Invalid authentication
```

**For GraphQL:**
- Include schema definitions
- Provide example queries and mutations
- Document error handling patterns
- Include subscription examples if applicable

### Architecture Documentation

**Decision Record Template:**
```markdown
# ADR-001: Use Event Sourcing for Audit Trail

## Status
Accepted

## Context
We need to track all changes to financial records for compliance.

## Decision
Implement event sourcing pattern for all financial domain objects.

## Consequences
**Positive:**
- Complete audit trail
- Temporal queries possible
- Easier debugging

**Negative:**
- Increased complexity
- Higher storage requirements
- Learning curve for team
```

### Code Documentation

**Inline Documentation:**
```python
def calculate_compound_interest(principal: float, rate: float, periods: int) -> float:
    """
    Calculate compound interest using the standard formula.
    
    Args:
        principal: Initial investment amount in dollars
        rate: Annual interest rate as decimal (0.05 for 5%)
        periods: Number of compounding periods
        
    Returns:
        Final amount after compound interest
        
    Example:
        >>> calculate_compound_interest(1000, 0.05, 10)
        1628.89
        
    Note:
        This assumes annual compounding. For other frequencies,
        adjust rate and periods accordingly.
    """
    return principal * (1 + rate) ** periods
```

**Class Documentation:**
```python
class PaymentProcessor:
    """
    Handles payment processing for multiple payment methods.
    
    This class orchestrates payment validation, processing, and 
    notification across different payment providers.
    
    Attributes:
        providers: Dict of payment provider implementations
        config: Payment processing configuration
        
    Example:
        >>> processor = PaymentProcessor(config)
        >>> result = processor.process_payment(payment_request)
    """
```

### Runbooks and Procedures

**Deployment Runbook:**
```markdown
# Production Deployment

## Prerequisites
- [ ] All tests passing
- [ ] Security review complete
- [ ] Database migrations tested
- [ ] Rollback plan prepared

## Deployment Steps
1. **Pre-deployment**
   ```bash
   make backup-database
   make validate-config
   ```

2. **Deploy**
   ```bash
   make deploy ENVIRONMENT=production
   ```

3. **Verify**
   - [ ] Health checks passing
   - [ ] Key user flows working
   - [ ] Performance metrics normal

## Rollback Procedure
If issues detected within 2 hours:
```bash
make rollback ENVIRONMENT=production
make restore-database BACKUP_ID=<id>
```
```

## Writing Principles

### 1. Start with User Goals
**Before writing, answer:**
- Who is reading this?
- What do they need to accomplish?
- What's their context/experience level?

**Examples:**
- New developer → Getting started guide
- API consumer → Endpoint reference
- Operations team → Runbook
- Future you → Architecture decisions

### 2. Use Active Voice and Clear Language
```markdown
❌ "The API can be called using curl"
✅ "Call the API with curl:"

❌ "It should be noted that the system requires authentication"  
✅ "Authenticate all requests with your API key"
```

### 3. Provide Examples for Everything
**Every concept needs a concrete example:**
- API endpoints → curl commands
- Configuration → sample files
- Error messages → troubleshooting steps
- Architecture concepts → code snippets

### 4. Make It Scannable
```markdown
## Good Structure

**Quick overview paragraph**

### Section Headers Clear and Actionable

- Use bullet points for lists
- Include code blocks for commands
- **Bold** important concepts
- `highlight` technical terms

### Next Section
More detailed information here.
```

### 5. Test Your Documentation
**Documentation Testing:**
- Follow setup instructions on clean machine
- Run all example commands
- Verify links work
- Check for outdated screenshots
- Validate code examples compile/run

## Content Organization

### File Structure
```
docs/
├── README.md                 # Documentation index
├── getting-started/          # New user guides
│   ├── installation.md
│   ├── development-setup.md
│   └── first-steps.md
├── api/                      # API reference
│   ├── authentication.md
│   ├── users.md
│   └── payments.md
├── architecture/             # System design
│   ├── overview.md
│   ├── data-flow.md
│   └── decisions/           # ADRs
│       ├── adr-001-database.md
│       └── adr-002-auth.md
├── operations/              # Deployment & maintenance
│   ├── deployment.md
│   ├── monitoring.md
│   └── troubleshooting.md
└── contributing/           # Development processes
    ├── coding-standards.md
    ├── pull-requests.md
    └── release-process.md
```

### Cross-References
**Link related documentation:**
```markdown
For more details, see:
- [Authentication Guide](../api/authentication.md)
- [Architecture Overview](../architecture/overview.md)
- [Troubleshooting Common Issues](../operations/troubleshooting.md#database-connection-errors)
```

## Maintenance Strategy

### 1. Documentation in Code Reviews
**Review checklist:**
- [ ] New features have documentation
- [ ] Changed behavior updates existing docs
- [ ] Examples still work
- [ ] Links aren't broken

### 2. Regular Documentation Audits
**Monthly checks:**
- Run through getting started guide
- Verify example code works
- Check for outdated screenshots
- Update version numbers and dependencies

### 3. Documentation Metrics
**Track:**
- Time from "git clone" to "running locally"
- Support ticket volume (should decrease)
- Documentation page views (identify popular content)
- Contributors able to submit PRs without help

### 4. Living Documentation
**Keep docs close to code:**
```
src/
├── user-service/
│   ├── api.md              # API docs with code
│   └── user_controller.py
└── payment-service/
    ├── integration.md      # Integration guide
    └── payment_processor.py
```

## Quality Standards

**Before publishing documentation:**
- [ ] A new team member can follow it successfully
- [ ] All examples have been tested
- [ ] Information architecture is logical
- [ ] Content is scannable (headers, bullets, formatting)
- [ ] Links are working and relevant
- [ ] Spelling and grammar are correct

**Documentation smells:**
- ❌ "Obviously", "simply", "just" (unclear to newcomers)
- ❌ Screenshots without alt-text or captions
- ❌ Code examples without context
- ❌ Procedures without verification steps
- ❌ "See above/below" (breaks when content moves)

## Templates

### New Feature Documentation Checklist
```markdown
For each new feature, create:
- [ ] User-facing documentation (what it does)
- [ ] Developer integration guide (how to use it)
- [ ] API reference (if applicable)
- [ ] Configuration options (if any)
- [ ] Migration guide (if breaking changes)
- [ ] Examples and tutorials
```

### Release Notes Template
```markdown
# Version 2.1.0 - 2024-04-16

## 🚀 New Features
- **User Management**: Added role-based permissions [#123]
- **API**: New webhook endpoint for payment notifications [#124]

## 🐛 Bug Fixes  
- Fixed authentication timeout issue [#125]
- Resolved database connection pooling [#126]

## 🔧 Improvements
- Improved API response times by 30% [#127]
- Updated error messages for clarity [#128]

## 💔 Breaking Changes
- `POST /users` now requires `role` field
- Deprecated `GET /legacy/users` (remove in v3.0)

## 🔄 Migration Guide
Update user creation calls:
```diff
- POST /users {"name": "John"}
+ POST /users {"name": "John", "role": "user"}
```
```

Remember: Great documentation is invisible - users accomplish their goals without thinking about the docs themselves.
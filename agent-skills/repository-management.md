---
name: repository-management
description: Create well-organized, logical repository structures and maintain codebase organization standards. Use when creating new repos, refactoring project layouts, or standardizing team structures.
---

# Repository Management & Organization

## Overview

Create systematic, discoverable repository structures that scale from single projects to enterprise codebases. Apply consistent organizational principles that make codebases self-documenting and maintainable.

**Core principle:** Structure reflects intent. A well-organized repo tells the story of what the system does and how to work with it.

## When to Use

**Always:**
- Creating new repositories
- Refactoring existing project structure
- Onboarding new team members
- Setting up multi-service architectures
- Migrating or consolidating codebases

**Especially when:**
- Repository has grown organically without structure
- Multiple teams need to work in the same codebase
- Documentation is scattered or outdated
- Build/deployment processes are unclear
- New developers struggle to understand the layout

## Core Principles

### 1. Intent-Driven Structure
Every directory should have a clear, single purpose:

```
src/           # Source code (what we build)
docs/          # Documentation (how to understand/use)
tests/         # Test code (how we verify)
scripts/       # Automation (how we operate)
configs/       # Configuration (how we deploy)
```

### 2. Discoverability Hierarchy
Most important files at the top level:
1. `README.md` - What this is and how to start
2. `package.json`/`requirements.txt` - Dependencies
3. `Makefile`/`scripts/` - How to build/run/test
4. `docs/` - Deeper documentation
5. `src/` or language-specific source directory

### 3. Separation of Concerns
Keep different types of content in separate hierarchies:
- **Source code**: Organized by feature/domain
- **Tests**: Mirror source structure
- **Documentation**: Organized by audience
- **Configuration**: Organized by environment
- **Scripts**: Organized by purpose

## Standard Repository Patterns

### Single Service/Application
```
my-app/
├── README.md                 # Project overview
├── package.json             # Dependencies & scripts
├── Makefile                 # Common operations
├── .gitignore              # VCS exclusions
├── .cursorrules            # Agent behavior
├── src/                    # Source code
│   ├── components/         # Reusable pieces
│   ├── services/           # Business logic
│   ├── utils/             # Helper functions
│   └── main.js            # Entry point
├── tests/                  # Test code
│   ├── unit/              # Unit tests
│   ├── integration/       # Integration tests
│   └── fixtures/          # Test data
├── docs/                   # Documentation
│   ├── api.md             # API documentation
│   ├── deployment.md      # Deployment guide
│   └── architecture.md    # System design
├── configs/               # Configuration files
│   ├── development.json   # Dev config
│   ├── production.json    # Prod config
│   └── docker/           # Container configs
└── scripts/              # Automation scripts
    ├── build.sh          # Build automation
    ├── deploy.sh         # Deployment
    └── test.sh           # Test runner
```

### Multi-Service Repository
```
platform/
├── README.md
├── docker-compose.yml       # Local development
├── Makefile                 # Cross-service operations
├── services/                # Individual services
│   ├── auth-service/
│   │   ├── src/
│   │   ├── tests/
│   │   └── Dockerfile
│   ├── user-service/
│   └── payment-service/
├── shared/                  # Shared libraries
│   ├── models/             # Data models
│   ├── utils/              # Common utilities
│   └── configs/           # Shared configuration
├── docs/                   # System documentation
│   ├── architecture/       # System design
│   ├── apis/              # API specifications
│   └── deployment/        # Operations guides
├── infrastructure/         # Infrastructure as code
│   ├── terraform/         # Cloud resources
│   ├── kubernetes/        # K8s manifests
│   └── ansible/          # Configuration management
└── scripts/               # Cross-cutting automation
    ├── setup-dev.sh      # Development setup
    ├── deploy-all.sh     # Multi-service deployment
    └── run-tests.sh      # Test all services
```

### Research/Analysis Repository
```
research-project/
├── README.md
├── requirements.txt        # Python dependencies
├── data/                   # Raw and processed data
│   ├── raw/               # Original datasets
│   ├── processed/         # Cleaned data
│   └── external/          # Third-party data
├── notebooks/             # Jupyter notebooks
│   ├── exploration/       # Data exploration
│   ├── analysis/          # Main analysis
│   └── validation/        # Result verification
├── src/                   # Reusable code
│   ├── data_processing/   # ETL pipelines
│   ├── models/           # ML models
│   └── visualization/    # Plotting utilities
├── results/              # Analysis outputs
│   ├── figures/          # Generated plots
│   ├── tables/           # Summary tables
│   └── reports/          # Written findings
├── docs/                 # Documentation
│   ├── methodology.md    # Approach documentation
│   ├── data-sources.md   # Data documentation
│   └── findings.md       # Results summary
└── scripts/              # Automation
    ├── download-data.sh  # Data acquisition
    ├── run-analysis.py   # Main pipeline
    └── generate-report.py # Report generation
```

## Essential Files

### README.md Structure
```markdown
# Project Name

Brief description of what this does and why it exists.

## Quick Start
Three commands to get running locally.

## Architecture
High-level system overview.

## Development
How to contribute and develop locally.

## Deployment
How to deploy to different environments.

## API
Links to API documentation.
```

### Makefile for Common Operations
```makefile
.PHONY: help install test build deploy clean

help:           ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

install:        ## Install dependencies
	npm install

test:           ## Run tests
	npm test

build:          ## Build application
	npm run build

deploy:         ## Deploy to production
	./scripts/deploy.sh

clean:          ## Clean build artifacts
	rm -rf dist/ node_modules/
```

## Organization Guidelines

### File Naming Conventions
- **Kebab-case for directories**: `user-management/`, `api-docs/`
- **Consistent file extensions**: `.md` for docs, `.js`/`.py` for source
- **Descriptive names**: `user-authentication.js` not `auth.js`
- **Version/environment suffixes**: `config.prod.json`, `deploy.staging.sh`

### Directory Depth Guidelines
- **Maximum 4 levels deep** for most navigation
- **Group related files** before creating new directories
- **Use index files** to provide directory overviews
- **Flatten when possible** - avoid single-child directories

### Documentation Organization
```
docs/
├── README.md              # Documentation overview
├── getting-started/       # New user guides
│   ├── installation.md
│   └── first-steps.md
├── api/                   # API documentation
│   ├── authentication.md
│   └── endpoints/
├── architecture/          # System design
│   ├── overview.md
│   └── decisions/        # ADRs
└── operations/           # Deployment & maintenance
    ├── deployment.md
    └── monitoring.md
```

## Quality Standards

**Before calling a repository "well-organized":**
- [ ] New developer can start contributing in < 30 minutes
- [ ] All common operations have documented commands
- [ ] File purposes are clear from names and locations
- [ ] No more than 10 items in any directory
- [ ] Documentation matches actual codebase structure
- [ ] Build/test/deploy processes are automated and documented

**Maintenance Standards:**
- [ ] Regular cleanup of unused files
- [ ] Consistent naming across the entire repository
- [ ] All directories have clear purposes
- [ ] No "misc" or "utils" directories without specific scope

## Migration Strategy

### Refactoring Existing Repository
1. **Audit Current Structure**
   - Map all files and their purposes
   - Identify unclear or misplaced items
   - Note missing documentation or automation

2. **Plan New Structure**
   - Design target organization
   - Plan migration steps
   - Identify breaking changes

3. **Migrate Incrementally**
   - Move files in logical groups
   - Update references and imports
   - Test after each migration step

4. **Update Documentation**
   - Revise README and guides
   - Update build/deployment scripts
   - Communicate changes to team

### Multi-Repository Consolidation
1. **Inventory All Repositories**
2. **Identify Shared Components**
3. **Design Unified Structure**
4. **Migrate with Git History Preservation**
5. **Update CI/CD Pipelines**

## Anti-Patterns to Avoid

**The Junk Drawer**
```
❌ src/misc/, src/utils/, src/stuff/
✅ src/user-management/, src/payment-processing/
```

**Deeply Nested Hierarchies**
```
❌ src/components/ui/forms/inputs/text/validation/
✅ src/components/forms/, src/validation/
```

**Unclear Purposes**
```
❌ helpers/, lib/, common/
✅ data-processing/, api-clients/, math-utilities/
```

**Documentation Scatter**
```
❌ README.md, docs/, wiki/, comments-in-code
✅ Centralized docs/ with clear hierarchy
```

Remember: Repository structure is user experience design for developers. Make it intuitive, predictable, and purposeful.
---
name: pacific-agentic-architecture
description: Pacific Agentic API architectural patterns including hexagonal architecture, ReBAC authorization, testing strategies, and Azure cloud integration. Use when building agentic AI systems or following the Pacific architectural standard.
---

# Pacific Agentic Architecture Patterns

## Overview

The architectural patterns and standards from the Pacific Agentic API - a production-grade FastAPI backend implementing hexagonal architecture with sophisticated AI capabilities. These patterns represent the "golden standard" for agentic AI system architecture.

**Core principle:** Build AI systems with clean architecture, strong typing, and comprehensive testing that can scale from prototype to enterprise production.

## Architectural Foundation

### 1. Hexagonal Architecture (Ports & Adapters)

**Core Structure:**
```
┌─────────────────────────────────────────────────────────────┐
│                      Driving Adapters                        │
│         (FastAPI Routers, CLI, Event Handlers)              │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         Core Domain                          │
│     (Services, Business Logic, Domain Models)               │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      Driven Adapters                         │
│    (CosmosDB, Blob Storage, OpenAI, Auth0)                  │
└─────────────────────────────────────────────────────────────┘
```

**Module Organization Pattern:**
```
app/module_name/
├── __init__.py
├── module_schema.py          # Pydantic domain models
├── module_service.py         # Core business logic
├── module_router.py          # FastAPI router (thin driving adapter)
├── AGENTS.md                 # Module-specific AI guidelines
├── ports/                    # Abstract interfaces
│   ├── __init__.py
│   └── repository_port.py
└── adapters/                 # Concrete implementations
    ├── __init__.py
    ├── cosmosdb_repository.py
    └── mock_repository.py
```

**Port Definition Pattern:**
```python
from abc import ABC, abstractmethod
from typing import Optional, List

class ThreadRepositoryPort(ABC):
    """Abstract interface for thread storage operations."""
    
    @abstractmethod
    async def create_thread(self, thread: Thread) -> None:
        """Create a new thread."""
        pass
    
    @abstractmethod
    async def get_thread(self, thread_key: ThreadKey) -> Optional[Thread]:
        """Retrieve thread by key."""
        pass
    
    @abstractmethod
    async def update_thread(self, thread: Thread) -> None:
        """Update existing thread."""
        pass
    
    @abstractmethod
    async def list_threads_by_workspace(self, workspace_id: str) -> List[ThreadSummary]:
        """List all threads in workspace."""
        pass
```

**Service Implementation Pattern:**
```python
class ThreadService:
    """Stateless business logic container for thread operations."""
    
    def __init__(self, 
                 thread_repository: ThreadRepositoryPort,
                 thread_completion_generator: ThreadCompletionGeneratorPort,
                 workspace_auth: WorkspaceAuth):
        self.thread_repository = thread_repository
        self.thread_completion_generator = thread_completion_generator
        self.workspace_auth = workspace_auth
        
    async def create_thread(self, 
                           context: Context, 
                           workspace_id: str,
                           thread_data: CreateThreadRequest) -> Thread:
        """Create new thread with authorization."""
        
        # Authorization first
        self.workspace_auth.guard_workspace_access(context, workspace_id)
        
        # Business logic
        thread = Thread(
            workspace_id=workspace_id,
            thread_id=generate_thread_id(),
            title=thread_data.title,
            messages=[],
            created_by=context.user_id
        )
        
        # Persistence
        await self.thread_repository.create_thread(thread)
        
        return thread
```

### 2. ReBAC Authorization Pattern

**Role-Based Access Control Implementation:**
```python
class OrgAuth:
    """Organization authorization using ReBAC (Relationship-Based Access Control)."""
    
    def rebac_guard_role(self, 
                        context: Context, 
                        org_key: OrgKey, 
                        required_role: str) -> None:
        """Guard method requiring specific role in organization."""
        
        if not self._user_has_org_role(context.user_id, org_key, required_role):
            raise PermissionError(f"User {context.user_id} lacks '{required_role}' role in org {org_key.org_id}")
            
    def _user_has_org_role(self, 
                          user_id: str, 
                          org_key: OrgKey, 
                          required_role: str) -> bool:
        """Check if user has required role in organization."""
        
        # Query user-org-role relationships
        user_roles = self.get_user_org_roles(user_id, org_key.org_id)
        
        # Role hierarchy checking
        role_hierarchy = {
            "owner": ["owner", "admin", "member"],
            "admin": ["admin", "member"], 
            "member": ["member"]
        }
        
        allowed_roles = role_hierarchy.get(required_role, [required_role])
        return any(role in user_roles for role in allowed_roles)

# Authorization Guards in Service Methods
class OrgDocumentService:
    """Document service with comprehensive authorization."""
    
    async def list_documents_by_org(self, 
                                   context: Context, 
                                   org_key: OrgKey) -> List[OrgDocument]:
        """List documents with role-based access control."""
        
        # Authorization guard - must be org member
        self.org_auth.rebac_guard_role(context, org_key, "member")
        
        # Business logic after authorization
        return await self.org_document_catalog.list_documents_by_org(org_key)
        
    async def create_document(self, 
                             context: Context,
                             org_key: OrgKey,
                             document_data: CreateDocumentRequest) -> OrgDocument:
        """Create document with admin role requirement."""
        
        # Higher privilege required for creation
        self.org_auth.rebac_guard_role(context, org_key, "admin")
        
        # Implementation continues...
```

### 3. Multi-Tenant Architecture

**Soft Multitenancy Pattern:**
```python
@dataclass(frozen=True)
class OrgKey:
    """Organization key for multi-tenant isolation."""
    
    org_id: str
    
    def to_cosmos_partition_key(self) -> str:
        """Convert to CosmosDB partition key for tenant isolation."""
        return f"org:{self.org_id}"
        
    def to_blob_container_name(self) -> str:
        """Convert to blob storage container for tenant isolation."""
        return f"org-{self.org_id.lower().replace('_', '-')}"

class MultiTenantCosmosRepository:
    """Repository with tenant isolation built-in."""
    
    def __init__(self, database: DatabaseProxy):
        self.database = database
        
    async def get_document(self, org_key: OrgKey, document_id: str) -> Optional[OrgDocument]:
        """Get document with automatic tenant scoping."""
        
        # Partition key provides tenant isolation
        partition_key = org_key.to_cosmos_partition_key()
        
        try:
            item = await self.database.read_item(
                item=document_id,
                partition_key=partition_key
            )
            return OrgDocument.model_validate(item)
            
        except CosmosResourceNotFoundError:
            return None
            
    async def create_document(self, org_key: OrgKey, document: OrgDocument) -> None:
        """Create document with tenant isolation."""
        
        # Ensure document belongs to correct tenant
        document_dict = document.model_dump()
        document_dict["org_id"] = org_key.org_id
        document_dict["partition_key"] = org_key.to_cosmos_partition_key()
        
        await self.database.create_item(document_dict)
```

### 4. AI Integration Patterns

**Structured AI Output Generation:**
```python
from pydantic_ai import Agent
from pydantic import BaseModel

class ThreadCompletionRequest(BaseModel):
    """Structured request for AI completion."""
    
    messages: List[ModelMessage]
    knowledge_context: List[str]
    max_tokens: int = 4000
    temperature: float = 0.1

class ThreadCompletionResponse(BaseModel):
    """Structured AI response."""
    
    content: str
    reasoning: Optional[str] = None
    citations: List[str] = []
    confidence_score: float
    knowledge_used: List[str] = []

class PydanticAiThreadCompletionGenerator(ThreadCompletionGeneratorPort):
    """AI completion generator using PydanticAI."""
    
    def __init__(self, azure_openai_client):
        self.client = azure_openai_client
        self.agent = Agent(
            'gpt-4',
            result_type=ThreadCompletionResponse,
            system_prompt=self._build_system_prompt
        )
        
    async def generate_completion(self, 
                                request: ThreadCompletionRequest) -> ThreadCompletionResponse:
        """Generate structured AI completion with knowledge grounding."""
        
        # Build context-aware prompt
        enriched_prompt = self._enrich_with_knowledge_context(
            request.messages, request.knowledge_context
        )
        
        # Generate structured response
        response = await self.agent.run(enriched_prompt)
        
        # Validate response structure
        if not isinstance(response.data, ThreadCompletionResponse):
            raise AIGenerationError("Invalid response structure from AI")
            
        return response.data
        
    def _build_system_prompt(self, messages: List[ModelMessage], knowledge: List[str]) -> str:
        """Build system prompt with knowledge context."""
        
        base_prompt = """You are an AI assistant with access to organizational knowledge.
        
        IMPORTANT: Always ground your responses in the provided knowledge context.
        Include citations for any factual claims.
        """
        
        if knowledge:
            knowledge_prompt = f"""
            
            KNOWLEDGE CONTEXT:
            {chr(10).join(f"- {item}" for item in knowledge)}
            
            Base your responses on this context and cite sources appropriately.
            """
            base_prompt += knowledge_prompt
            
        return base_prompt
```

### 5. Testing Architecture

**Three-Tier Testing Strategy:**
```python
# 1. Unit Tests - Service business logic with concrete mocks
@pytest.mark.asyncio
@pytest.mark.unit
async def test_thread_service_create_success():
    """Test thread creation business logic."""
    
    # Use concrete mock adapters
    mock_repository = MockThreadRepository()
    mock_completion_generator = MockThreadCompletionGenerator()
    mock_auth = MockWorkspaceAuth()
    
    service = ThreadService(mock_repository, mock_completion_generator, mock_auth)
    
    # Test business logic
    thread = await service.create_thread(context, workspace_id, thread_data)
    
    assert thread.id is not None
    assert thread.created_by == context.user_id

# 2. Router Contract Tests - HTTP interface with AsyncMock
@pytest.mark.router
def test_create_thread_returns_201():
    """Test POST /threads returns 201 status."""
    
    # Use AsyncMock for services in router tests
    mock_service = AsyncMock(spec=ThreadService)
    mock_service.create_thread.return_value = Thread(id="123", title="Test")
    
    client = TestClient(app_with_mock_service(mock_service))
    
    response = client.post("/api/v1/threads", json={"title": "Test"})
    
    assert response.status_code == 201
    assert response.json()["id"] == "123"

# 3. Integration Tests - Real infrastructure
@pytest.mark.integration_read_only
async def test_thread_repository_integration():
    """Test thread repository with real CosmosDB."""
    
    # Use real adapters with test data
    repository = CosmosDbThreadRepository(real_cosmos_container)
    
    thread = Thread(workspace_id="test", thread_id="123", title="Integration Test")
    await repository.create_thread(thread)
    
    retrieved = await repository.get_thread(ThreadKey(workspace_id="test", thread_id="123"))
    assert retrieved is not None
    assert retrieved.title == "Integration Test"
```

**Coverage Requirements:**
```python
# .coveragerc.unit - Unit test coverage (excludes adapters/routers)
[run]
source = app
omit = 
    app/*/adapters/*
    app/*/router.py
    app/main*.py

[report] 
exclude_lines =
    pragma: no cover
    def __repr__
    raise AssertionError
    raise NotImplementedError

# Target: 83% minimum (CI enforced)

# .coveragerc.router - Router test coverage (routers only)
[run]
source = app
include = 
    app/*/router.py
    app/*_router.py

# Target: 99% minimum (CI enforced)
```

### 6. Azure Cloud Integration Patterns

**Azure Services Configuration:**
```python
from azure.cosmos import CosmosClient, PartitionKey
from azure.storage.blob import BlobServiceClient
from azure.identity import DefaultAzureCredential

class AzureServiceConfiguration:
    """Centralized Azure services configuration."""
    
    def __init__(self):
        self.credential = DefaultAzureCredential()
        
    def get_cosmos_client(self) -> CosmosClient:
        """Get configured CosmosDB client."""
        return CosmosClient(
            url=os.environ["COSMOS_ENDPOINT"],
            credential=self.credential
        )
        
    def get_blob_client(self) -> BlobServiceClient:
        """Get configured Blob Storage client."""
        return BlobServiceClient(
            account_url=os.environ["BLOB_STORAGE_ENDPOINT"],
            credential=self.credential
        )
        
    def get_openai_client(self):
        """Get configured Azure OpenAI client."""
        return AzureOpenAI(
            api_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
            api_version="2024-02-01",
            credential=self.credential
        )

# Adapter implementations for Azure services
class CosmosDbThreadRepository(ThreadRepositoryPort):
    """Thread repository using Azure CosmosDB."""
    
    def __init__(self, thread_container: ContainerProxy):
        self._thread_container = thread_container
        
    async def create_thread(self, thread: Thread) -> None:
        """Create thread with proper partitioning."""
        
        thread_dict = thread.model_dump()
        thread_dict["id"] = thread.thread_id
        thread_dict["partition_key"] = f"workspace:{thread.workspace_id}"
        
        await self._thread_container.create_item(
            body=thread_dict,
            partition_key=thread_dict["partition_key"]
        )
        
    async def get_thread(self, thread_key: ThreadKey) -> Optional[Thread]:
        """Get thread with partition key optimization."""
        
        try:
            item = await self._thread_container.read_item(
                item=thread_key.thread_id,
                partition_key=f"workspace:{thread_key.workspace_id}"
            )
            return Thread.model_validate(item)
            
        except CosmosResourceNotFoundError:
            return None
```

### 7. AI Agent Integration Patterns

**Structured AI Output with Citations:**
```python
from pydantic_ai import Agent
from typing import List, Optional

class CitedResponse(BaseModel):
    """Structured AI response with citations."""
    
    content: str
    confidence_score: float = Field(ge=0.0, le=1.0)
    citations: List[str] = []
    reasoning: Optional[str] = None
    knowledge_gaps: List[str] = []

class SystemMessageGrounder:
    """Enhance system prompts with organizational knowledge."""
    
    def __init__(self, 
                 knowledge_retriever: KnowledgeRetrieverPort,
                 citation_formatter: CitationFormatterPort):
        self.knowledge_retriever = knowledge_retriever
        self.citation_formatter = citation_formatter
        
    async def ground_system_message(self,
                                  base_prompt: str,
                                  user_message: str,
                                  org_keys: List[OrgKey],
                                  context: Context) -> str:
        """Enhance system prompt with relevant knowledge."""
        
        # Retrieve relevant knowledge
        knowledge_chunks = await self.knowledge_retriever.retrieve_relevant_chunks(
            query=user_message,
            org_keys=org_keys,
            context=context,
            max_chunks=10
        )
        
        # Format citations and references
        formatted_citations = await self.citation_formatter.format_knowledge_context(
            knowledge_chunks
        )
        
        # Build enhanced system prompt
        enhanced_prompt = f"""{base_prompt}

AVAILABLE KNOWLEDGE:
{formatted_citations}

CITATION INSTRUCTIONS:
- Always cite your sources using [Source: document_name] format
- If you're unsure about information, acknowledge the limitation
- Prioritize organizational knowledge over general knowledge
- Include confidence scores for factual claims

RESPONSE FORMAT:
Provide your response as structured JSON with content, citations, confidence_score, and reasoning.
"""
        
        return enhanced_prompt

class ThreadCompletionGenerator(ThreadCompletionGeneratorPort):
    """Generate AI completions with knowledge grounding."""
    
    def __init__(self, 
                 agent: Agent,
                 system_message_grounder: SystemMessageGrounder):
        self.agent = agent
        self.system_message_grounder = system_message_grounder
        
    async def generate_completion(self, 
                                request: ThreadCompletionRequest,
                                context: Context) -> List[ModelMessage]:
        """Generate completion with knowledge grounding and structured output."""
        
        # Ground system message with organizational knowledge
        enhanced_system_prompt = await self.system_message_grounder.ground_system_message(
            base_prompt=self.get_base_system_prompt(),
            user_message=request.user_message,
            org_keys=request.knowledge_from_orgs,
            context=context
        )
        
        # Prepare messages for AI agent
        messages = [
            {"role": "system", "content": enhanced_system_prompt},
            *request.conversation_history,
            {"role": "user", "content": request.user_message}
        ]
        
        # Generate structured response
        try:
            response = await self.agent.run(
                messages=messages,
                model_settings={
                    "max_tokens": 4000,
                    "temperature": 0.1,
                    "response_format": {"type": "json_object"}
                }
            )
            
            # Validate and structure response
            if isinstance(response.data, CitedResponse):
                return self._convert_to_model_messages(response.data)
            else:
                raise AIGenerationError("Invalid response structure")
                
        except Exception as e:
            # Fallback to basic response on AI failure
            fallback_response = CitedResponse(
                content=f"I apologize, but I encountered an error processing your request: {str(e)}",
                confidence_score=0.0,
                citations=[],
                reasoning="AI generation failed, providing error message"
            )
            return self._convert_to_model_messages(fallback_response)
```

### 8. FastAPI Application Mounting Pattern

**Standardized App Factory:**
```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.httpsredirect import HTTPSRedirectMiddleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware

class AppSettings(BaseModel):
    """Standardized application settings."""
    
    title: str
    description: str
    version: str
    servers: List[Dict[str, str]]
    allowed_origins_regex: str
    root_path: str = ""

def mount_app(settings: AppSettings) -> FastAPI:
    """Standard app factory with required middleware stack."""
    
    app = FastAPI(
        title=settings.title,
        description=settings.description,
        version=settings.version,
        servers=settings.servers,
        root_path=settings.root_path
    )
    
    # Required security middleware (never bypass)
    app.add_middleware(
        CORSMiddleware,
        allow_origin_regex=settings.allowed_origins_regex,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"]
    )
    
    app.add_middleware(HTTPSRedirectMiddleware)
    app.add_middleware(TrustedHostMiddleware, allowed_hosts=["*"])
    
    # Exception handling middleware
    app.add_exception_handler(Exception, global_exception_handler)
    app.add_exception_handler(PermissionError, permission_error_handler)
    
    return app

# Entry point pattern
def create_main_app() -> FastAPI:
    """Create main application with all routers."""
    
    settings = AppSettings(
        title="Pacific Agentic API",
        description="Production AI platform backend",
        version="1.0.0",
        servers=[
            {"url": "http://localhost:8000", "description": "Local Development"},
            {"url": "https://api.pacific.com", "description": "Production"}
        ],
        allowed_origins_regex=r"https?://localhost(:\d+)?|https://.*\.pacific\.com"
    )
    
    app = mount_app(settings)
    prefix = "/api/v1"
    
    # Router initialization pattern
    router_initializers = [
        init_health_router,
        init_thread_router,
        init_org_router,
        init_workspace_router,
        init_org_document_router
    ]
    
    for init_router in router_initializers:
        app.include_router(init_router(), prefix=prefix)
        
    return app
```

### 9. Strong Typing Standards

**Modern Python Typing:**
```python
# ✅ Modern Python typing (3.10+)
from typing import Optional, Dict, List  # Only for backwards compatibility

# Use built-in generics
def process_items(items: list[str]) -> dict[str, int]:
    """Process list of items and return counts."""
    pass

# Use union syntax
def get_user(user_id: str) -> User | None:
    """Get user by ID, return None if not found."""
    pass

# Strong Pydantic models
class ThreadKey(BaseModel):
    """Strongly typed thread identifier."""
    
    workspace_id: str = Field(min_length=1, max_length=100)
    thread_id: str = Field(min_length=1, max_length=100)
    
    @field_validator('workspace_id', 'thread_id')
    @classmethod
    def validate_ids(cls, v: str) -> str:
        """Validate ID format."""
        if not re.match(r'^[a-zA-Z0-9_-]+$', v):
            raise ValueError('IDs must be alphanumeric with underscores or hyphens')
        return v

# Avoid Any and Dict[Any]
class ProcessingResult(BaseModel):
    """Specific result type instead of Dict[str, Any]."""
    
    success: bool
    result_data: ProcessedData | None = None
    error_details: ErrorDetails | None = None
    processing_metrics: ProcessingMetrics
```

## Quality Standards

**Pacific Agentic Architecture Excellence:**
- [ ] Strict hexagonal architecture with ports and adapters
- [ ] ReBAC authorization guards on all protected operations
- [ ] Multi-tenant isolation built into data access patterns
- [ ] Three-tier testing strategy (unit/router/integration)
- [ ] Strong typing throughout with modern Python syntax
- [ ] AI integration with structured outputs and knowledge grounding
- [ ] Azure cloud services integration with proper credential handling
- [ ] Standardized FastAPI application mounting with security middleware

**Architectural Compliance Checklist:**
- [ ] Each module has AGENTS.md for domain-specific guidance
- [ ] Services are stateless with constructor dependency injection
- [ ] Routers are thin adapters with no business logic
- [ ] All external interfaces defined as abstract ports
- [ ] Mock and real adapters provided for each port
- [ ] Authorization checks at service boundaries
- [ ] Structured AI outputs with citations and confidence scores
- [ ] Multi-tenant data isolation with partition keys

This skill captures the sophisticated architectural patterns that make the Pacific Agentic API a production-grade system. Use these patterns as the golden standard for building scalable, secure, and maintainable agentic AI systems.
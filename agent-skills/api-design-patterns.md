---
name: api-design-patterns
description: Design consistent, intuitive APIs following REST and GraphQL best practices. Use when creating APIs, reviewing API specifications, or establishing API design standards across teams.
---

# API Design Patterns & Standards

## Overview

Create APIs that developers love to use through consistent design, clear documentation, and predictable behavior. Apply proven patterns for REST and GraphQL APIs with proper versioning and error handling.

**Core principle:** APIs are user interfaces for developers. Design them with the same care and user-centered thinking as any UI.

## REST API Design Standards

### 1. Resource-Oriented Design

**URL Structure & Naming**
```
# ✅ Good resource naming
GET    /api/v1/farms                    # List all farms
GET    /api/v1/farms/{farm-id}          # Get specific farm
POST   /api/v1/farms                    # Create new farm
PUT    /api/v1/farms/{farm-id}          # Update entire farm
PATCH  /api/v1/farms/{farm-id}          # Partial update
DELETE /api/v1/farms/{farm-id}          # Delete farm

# Nested resources
GET    /api/v1/farms/{farm-id}/pigs              # Pigs in specific farm
GET    /api/v1/farms/{farm-id}/pigs/{pig-id}     # Specific pig
POST   /api/v1/farms/{farm-id}/feed-schedules    # Create feed schedule

# ❌ Avoid action-oriented URLs
POST   /api/v1/createFarm               # Use POST /farms instead
GET    /api/v1/getFarmData             # Use GET /farms/{id} instead
POST   /api/v1/optimizeFeed            # Use POST /farms/{id}/optimizations
```

**HTTP Methods & Status Codes**
```python
from enum import Enum
from typing import Dict, Any, Optional

class HTTPStatus(Enum):
    """Standard HTTP status codes for API responses."""
    
    # Success responses
    OK = 200                    # GET, PUT, PATCH successful
    CREATED = 201              # POST successful
    NO_CONTENT = 204           # DELETE successful
    
    # Client error responses  
    BAD_REQUEST = 400          # Invalid request format/data
    UNAUTHORIZED = 401         # Authentication required
    FORBIDDEN = 403           # Insufficient permissions
    NOT_FOUND = 404           # Resource doesn't exist
    CONFLICT = 409            # Resource conflict (duplicate)
    UNPROCESSABLE_ENTITY = 422 # Valid format, invalid data
    TOO_MANY_REQUESTS = 429    # Rate limit exceeded
    
    # Server error responses
    INTERNAL_SERVER_ERROR = 500 # Unexpected server error
    SERVICE_UNAVAILABLE = 503   # Temporary service issue

class APIResponse:
    """Standardized API response structure."""
    
    @staticmethod
    def success(data: Any, status_code: int = 200, meta: Optional[Dict] = None):
        """Standard success response format."""
        response = {
            'status': 'success',
            'data': data
        }
        
        if meta:
            response['meta'] = meta
            
        return response, status_code
        
    @staticmethod  
    def error(message: str, status_code: int, details: Optional[Dict] = None):
        """Standard error response format."""
        response = {
            'status': 'error',
            'message': message,
            'code': status_code
        }
        
        if details:
            response['details'] = details
            
        return response, status_code

# Example endpoint implementation
class FarmAPI:
    def get_farm(self, farm_id: str) -> tuple[dict, int]:
        """Get farm by ID with proper error handling."""
        
        # Validate input
        if not farm_id or not farm_id.strip():
            return APIResponse.error(
                "Farm ID is required", 
                HTTPStatus.BAD_REQUEST.value,
                {'field': 'farm_id', 'code': 'REQUIRED'}
            )
            
        try:
            farm = self.farm_service.get_by_id(farm_id)
            
            if not farm:
                return APIResponse.error(
                    f"Farm with ID '{farm_id}' not found",
                    HTTPStatus.NOT_FOUND.value
                )
                
            return APIResponse.success({
                'id': farm.id,
                'name': farm.name,
                'location': farm.location,
                'pig_count': farm.pig_count,
                'created_at': farm.created_at.isoformat(),
                'updated_at': farm.updated_at.isoformat()
            })
            
        except ValidationError as e:
            return APIResponse.error(
                "Invalid farm ID format",
                HTTPStatus.UNPROCESSABLE_ENTITY.value,
                {'validation_errors': str(e)}
            )
            
        except Exception as e:
            self.logger.exception("Unexpected error in get_farm")
            return APIResponse.error(
                "Internal server error",
                HTTPStatus.INTERNAL_SERVER_ERROR.value
            )
```

### 2. Request/Response Design

**Request Body Standards**
```json
// ✅ Good request structure - clear, validated
POST /api/v1/farms/{farm-id}/feed-schedules
{
  "pig_group": "finishing_batch_202401",
  "feed_type": "grower_pellets", 
  "schedule": {
    "start_date": "2024-04-16",
    "end_date": "2024-06-15",
    "daily_amount_kg": 2.5,
    "feeding_times": ["06:00", "12:00", "18:00"]
  },
  "optimization_settings": {
    "target_fcr": 2.8,
    "weight_target_kg": 110,
    "cost_optimization": true
  }
}

// ✅ Good response structure - consistent format
{
  "status": "success",
  "data": {
    "schedule_id": "sched_abc123",
    "pig_group": "finishing_batch_202401",
    "estimated_completion": "2024-06-15",
    "projected_fcr": 2.75,
    "cost_savings": {
      "amount": 1250.00,
      "currency": "USD",
      "percentage": 8.5
    }
  },
  "meta": {
    "created_at": "2024-04-16T10:30:00Z",
    "created_by": "user_xyz789"
  }
}
```

**Pagination & Filtering**
```python
from dataclasses import dataclass
from typing import Optional, List, Dict

@dataclass
class PaginationParams:
    """Standard pagination parameters."""
    page: int = 1
    per_page: int = 20
    sort_by: Optional[str] = None
    sort_order: str = 'asc'  # 'asc' or 'desc'
    
    def __post_init__(self):
        # Validate and constrain parameters
        self.page = max(1, self.page)
        self.per_page = min(100, max(1, self.per_page))  # Limit to 100 items
        self.sort_order = self.sort_order.lower()
        if self.sort_order not in ['asc', 'desc']:
            self.sort_order = 'asc'

class FarmListAPI:
    def list_farms(self, 
                   pagination: PaginationParams,
                   filters: Optional[Dict] = None) -> tuple[dict, int]:
        """List farms with pagination and filtering."""
        
        try:
            # Apply filters
            query_filters = {}
            if filters:
                # Whitelist allowed filters to prevent injection
                allowed_filters = ['location', 'min_pig_count', 'max_pig_count', 'status']
                query_filters = {k: v for k, v in filters.items() if k in allowed_filters}
            
            # Get paginated results
            farms, total_count = self.farm_service.list_farms(
                page=pagination.page,
                per_page=pagination.per_page,
                sort_by=pagination.sort_by,
                sort_order=pagination.sort_order,
                filters=query_filters
            )
            
            # Calculate pagination metadata
            total_pages = (total_count + pagination.per_page - 1) // pagination.per_page
            has_next = pagination.page < total_pages
            has_prev = pagination.page > 1
            
            return APIResponse.success(
                data=[self._serialize_farm(farm) for farm in farms],
                meta={
                    'pagination': {
                        'page': pagination.page,
                        'per_page': pagination.per_page,
                        'total_items': total_count,
                        'total_pages': total_pages,
                        'has_next': has_next,
                        'has_previous': has_prev,
                        'next_page': pagination.page + 1 if has_next else None,
                        'previous_page': pagination.page - 1 if has_prev else None
                    },
                    'applied_filters': query_filters
                }
            )
            
        except Exception as e:
            return APIResponse.error(
                "Failed to retrieve farms",
                HTTPStatus.INTERNAL_SERVER_ERROR.value
            )
```

### 3. API Versioning Strategy

**URL-Based Versioning**
```python
# Version in URL path (recommended for major versions)
/api/v1/farms/{farm-id}
/api/v2/farms/{farm-id}

# Header-based versioning (for minor versions)
# Request Headers:
# Accept: application/vnd.farmapi.v1+json
# API-Version: 2024-04-16

class APIVersionManager:
    """Handle API versioning and backward compatibility."""
    
    def __init__(self):
        self.supported_versions = ['v1', 'v2']
        self.default_version = 'v2'
        self.deprecated_versions = {'v1': '2024-12-31'}  # Deprecation date
        
    def get_api_version(self, request) -> str:
        """Extract API version from request."""
        
        # Check URL path first
        path_version = self._extract_version_from_path(request.path)
        if path_version:
            return path_version
            
        # Check Accept header
        accept_header = request.headers.get('Accept', '')
        header_version = self._extract_version_from_header(accept_header)
        if header_version:
            return header_version
            
        # Use default version
        return self.default_version
        
    def validate_version(self, version: str) -> tuple[bool, Optional[str]]:
        """Validate requested API version."""
        
        if version not in self.supported_versions:
            return False, f"Unsupported API version: {version}"
            
        if version in self.deprecated_versions:
            deprecation_date = self.deprecated_versions[version]
            warning = f"API version {version} is deprecated and will be removed on {deprecation_date}"
            return True, warning
            
        return True, None
        
    def transform_response_for_version(self, data: dict, version: str) -> dict:
        """Transform response data for specific API version."""
        
        if version == 'v1':
            # Transform v2 response to v1 format for backward compatibility
            return self._transform_to_v1_format(data)
        else:
            return data  # Return current format
```

## GraphQL API Design

### 1. Schema Design Principles

```graphql
# Well-designed GraphQL schema for farm management

type Farm {
  id: ID!
  name: String!
  location: Location!
  pigCount: Int!
  status: FarmStatus!
  
  # Relationships
  pigs(
    first: Int = 20
    after: String
    status: PigStatus
    weightRange: WeightRangeInput
  ): PigConnection!
  
  feedSchedules(
    active: Boolean = true
    dateRange: DateRangeInput
  ): [FeedSchedule!]!
  
  # Computed fields
  averageWeight: Float
  feedEfficiencyRatio: Float
  
  # Timestamps
  createdAt: DateTime!
  updatedAt: DateTime!
}

type PigConnection {
  edges: [PigEdge!]!
  pageInfo: PageInfo!
  totalCount: Int!
}

type PigEdge {
  node: Pig!
  cursor: String!
}

type PageInfo {
  hasNextPage: Boolean!
  hasPreviousPage: Boolean!
  startCursor: String
  endCursor: String
}

# Input types for mutations
input CreateFarmInput {
  name: String!
  location: LocationInput!
  initialPigCount: Int! = 0
  farmType: FarmType!
}

input UpdateFeedScheduleInput {
  scheduleId: ID!
  dailyAmountKg: Float
  feedingTimes: [Time!]
  optimizationEnabled: Boolean
}

# Mutations with proper error handling
type Mutation {
  createFarm(input: CreateFarmInput!): CreateFarmPayload!
  updateFeedSchedule(input: UpdateFeedScheduleInput!): UpdateFeedSchedulePayload!
}

type CreateFarmPayload {
  farm: Farm
  userErrors: [UserError!]!
  success: Boolean!
}

type UserError {
  field: String
  message: String!
  code: String!
}
```

### 2. Resolver Optimization

```python
import dataclasses
from typing import List, Dict, Any
from graphene import ObjectType, String, Int, List as GrapheneList, Field

class FarmResolver(ObjectType):
    """Optimized GraphQL resolvers with N+1 query prevention."""
    
    def resolve_pigs(self, info, **args):
        """Resolve pigs with DataLoader to prevent N+1 queries."""
        
        # Use DataLoader for batched loading
        pig_loader = info.context['pig_loader']
        return pig_loader.load(self.id)
        
    def resolve_feed_efficiency_ratio(self, info):
        """Computed field with caching."""
        
        # Check if already computed in this request
        if hasattr(self, '_feed_efficiency_ratio'):
            return self._feed_efficiency_ratio
            
        # Use efficient aggregation query
        ratio = self.calculate_feed_efficiency()
        self._feed_efficiency_ratio = ratio
        
        return ratio
        
class DataLoaderRegistry:
    """Registry for GraphQL DataLoaders to batch database queries."""
    
    def __init__(self, database_session):
        self.session = database_session
        self.pig_loader = self._create_pig_loader()
        self.feed_schedule_loader = self._create_feed_schedule_loader()
        
    def _create_pig_loader(self):
        """Create DataLoader for pig queries."""
        
        async def batch_load_pigs(farm_ids: List[str]) -> List[List[Pig]]:
            # Single query to load pigs for multiple farms
            pigs_by_farm = {}
            
            pigs = self.session.query(Pig).filter(
                Pig.farm_id.in_(farm_ids)
            ).all()
            
            # Group pigs by farm_id
            for pig in pigs:
                if pig.farm_id not in pigs_by_farm:
                    pigs_by_farm[pig.farm_id] = []
                pigs_by_farm[pig.farm_id].append(pig)
                
            # Return in same order as requested farm_ids
            return [pigs_by_farm.get(farm_id, []) for farm_id in farm_ids]
            
        return DataLoader(batch_load_pigs)
```

## API Documentation Standards

### 1. OpenAPI/Swagger Specification

```yaml
# openapi.yml - Complete API specification
openapi: 3.0.3
info:
  title: Farm Management API
  description: |
    REST API for managing pig farms, feed optimization, and performance tracking.
    
    ## Authentication
    All requests require Bearer token authentication:
    ```
    Authorization: Bearer <your_api_token>
    ```
    
    ## Rate Limits
    - 1000 requests per hour for authenticated users
    - 100 requests per hour for unauthenticated requests
    
  version: 2.0.0
  contact:
    name: API Support
    email: api-support@farmtech.com
  license:
    name: MIT
    url: https://opensource.org/licenses/MIT

servers:
  - url: https://api.farmtech.com/v2
    description: Production server
  - url: https://api-staging.farmtech.com/v2  
    description: Staging server

paths:
  /farms:
    get:
      summary: List all farms
      description: |
        Retrieve a paginated list of farms with optional filtering.
        
        ### Examples
        
        Get farms in Iowa:
        ```
        GET /farms?location=Iowa&page=1&per_page=20
        ```
        
        Get farms with more than 1000 pigs:
        ```
        GET /farms?min_pig_count=1000
        ```
        
      parameters:
        - name: page
          in: query
          schema:
            type: integer
            minimum: 1
            default: 1
          example: 1
        - name: per_page
          in: query
          schema:
            type: integer
            minimum: 1
            maximum: 100
            default: 20
        - name: location
          in: query
          schema:
            type: string
          example: "Iowa"
      responses:
        '200':
          description: Successful response
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/FarmListResponse'
              examples:
                success_example:
                  summary: Successful farm list
                  value:
                    status: success
                    data:
                      - id: "farm_abc123"
                        name: "Sunrise Acres"
                        location: "Iowa"
                        pig_count: 2400
                    meta:
                      pagination:
                        page: 1
                        per_page: 20
                        total_items: 150
                        has_next: true

components:
  schemas:
    Farm:
      type: object
      required:
        - id
        - name
        - location
        - pig_count
      properties:
        id:
          type: string
          description: Unique farm identifier
          example: "farm_abc123"
        name:
          type: string
          description: Farm display name
          example: "Sunrise Acres"
        location:
          type: string
          description: Farm location
          example: "Iowa"
        pig_count:
          type: integer
          minimum: 0
          description: Current number of pigs
          example: 2400
          
  securitySchemes:
    BearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT

security:
  - BearerAuth: []
```

## Quality Standards & Testing

### 1. API Testing Strategy

```python
import pytest
import requests
from unittest.mock import Mock, patch

class TestFarmAPI:
    """Comprehensive API testing suite."""
    
    @pytest.fixture
    def api_client(self):
        """Authenticated API client for testing."""
        return APITestClient(base_url="http://localhost:8000/api/v1")
        
    def test_get_farm_success(self, api_client):
        """Test successful farm retrieval."""
        
        farm_id = "farm_test123"
        
        response = api_client.get(f"/farms/{farm_id}")
        
        assert response.status_code == 200
        assert response.json()['status'] == 'success'
        
        farm_data = response.json()['data']
        assert farm_data['id'] == farm_id
        assert 'name' in farm_data
        assert 'pig_count' in farm_data
        assert isinstance(farm_data['pig_count'], int)
        
    def test_get_farm_not_found(self, api_client):
        """Test farm not found error handling."""
        
        response = api_client.get("/farms/nonexistent_farm")
        
        assert response.status_code == 404
        assert response.json()['status'] == 'error'
        assert 'not found' in response.json()['message'].lower()
        
    def test_create_farm_validation_errors(self, api_client):
        """Test input validation on farm creation."""
        
        invalid_data = {
            'name': '',  # Empty name should fail
            'location': 'Iowa',
            'pig_count': -5  # Negative count should fail
        }
        
        response = api_client.post("/farms", json=invalid_data)
        
        assert response.status_code == 422
        assert response.json()['status'] == 'error'
        assert 'validation_errors' in response.json().get('details', {})
        
    def test_api_rate_limiting(self, api_client):
        """Test rate limiting enforcement."""
        
        # Make many requests quickly
        responses = []
        for _ in range(105):  # Exceed 100 request limit
            response = api_client.get("/farms")
            responses.append(response)
            
        # Should get 429 Too Many Requests
        rate_limited_responses = [r for r in responses if r.status_code == 429]
        assert len(rate_limited_responses) > 0
        
        # Check rate limit headers
        last_response = responses[-1]
        assert 'X-RateLimit-Limit' in last_response.headers
        assert 'X-RateLimit-Remaining' in last_response.headers
```

Remember: Great APIs are consistent, predictable, and well-documented. Design them as products that developers will love to use.
---
name: security-by-design
description: Build security into systems from the ground up with defense-in-depth principles. Use when designing new systems, reviewing security posture, or implementing security controls across all technology stacks.
---

# Security-by-Design Principles

## Overview

Integrate security considerations into every design decision rather than retrofitting security later. Apply defense-in-depth principles and assume breach mentality to build resilient systems.

**Core principle:** Security is not a feature to be added - it's a property that emerges from secure design decisions throughout the system.

## Security Design Framework

### 1. Threat Modeling Process

**STRIDE Threat Analysis**
```markdown
## Threat Model for Feed Optimization API

### System Components
- Web API Gateway (public-facing)
- Authentication Service (JWT tokens)
- Feed Optimization Engine (business logic) 
- Farm Database (PostgreSQL)
- External Weather API (third-party)

### STRIDE Analysis

**Spoofing Identity**
- Threat: Attacker impersonates legitimate user
- Mitigation: Multi-factor authentication, certificate pinning
- Priority: High

**Tampering with Data** 
- Threat: Malicious modification of feed recommendations
- Mitigation: Input validation, database constraints, audit logging
- Priority: High

**Repudiation**
- Threat: User denies performing actions
- Mitigation: Comprehensive audit trails, digital signatures
- Priority: Medium

**Information Disclosure**
- Threat: Unauthorized access to farm data
- Mitigation: Encryption at rest/transit, access controls, data classification
- Priority: High

**Denial of Service**
- Threat: System unavailability affecting farm operations
- Mitigation: Rate limiting, auto-scaling, circuit breakers
- Priority: Medium

**Elevation of Privilege**
- Threat: Attacker gains admin access
- Mitigation: Principle of least privilege, role-based access control
- Priority: High
```

### 2. Secure Architecture Patterns

**Defense in Depth**
```python
from functools import wraps
import jwt
import bcrypt
from dataclasses import dataclass
from typing import Optional, List
import logging

@dataclass
class SecurityContext:
    """Encapsulate security information for requests."""
    user_id: str
    roles: List[str]
    permissions: List[str]
    session_id: str
    ip_address: str
    
class SecurityLayer:
    """Multi-layered security implementation."""
    
    def __init__(self):
        self.logger = logging.getLogger('security')
        
    def authenticate_user(self, token: str) -> Optional[SecurityContext]:
        """Layer 1: Authentication - Who are you?"""
        try:
            # Verify JWT token
            payload = jwt.decode(token, self.get_secret_key(), algorithms=['HS256'])
            
            # Validate token claims
            if not self._validate_token_claims(payload):
                self._log_security_event('invalid_token_claims', payload.get('user_id'))
                return None
                
            # Build security context
            return SecurityContext(
                user_id=payload['user_id'],
                roles=payload.get('roles', []),
                permissions=payload.get('permissions', []),
                session_id=payload.get('session_id'),
                ip_address=payload.get('ip_address')
            )
            
        except jwt.ExpiredSignatureError:
            self._log_security_event('expired_token', None)
            return None
        except jwt.InvalidTokenError:
            self._log_security_event('invalid_token', None)
            return None
            
    def authorize_action(self, context: SecurityContext, resource: str, action: str) -> bool:
        """Layer 2: Authorization - What can you do?"""
        
        required_permission = f"{resource}:{action}"
        
        # Check direct permissions
        if required_permission in context.permissions:
            return True
            
        # Check role-based permissions
        for role in context.roles:
            role_permissions = self._get_role_permissions(role)
            if required_permission in role_permissions:
                return True
                
        # Check resource ownership (for user's own resources)
        if self._check_resource_ownership(context.user_id, resource):
            owner_permissions = ['read', 'update']  # Owners can read/update their resources
            if action in owner_permissions:
                return True
                
        self._log_security_event('unauthorized_access', context.user_id, {
            'resource': resource,
            'action': action,
            'ip': context.ip_address
        })
        
        return False
        
    def validate_input(self, data: dict, schema: dict) -> tuple[bool, dict]:
        """Layer 3: Input validation - Is the data safe?"""
        
        errors = {}
        
        for field, rules in schema.items():
            if field not in data:
                if rules.get('required', False):
                    errors[field] = 'Required field missing'
                continue
                
            value = data[field]
            
            # Type validation
            expected_type = rules.get('type')
            if expected_type and not isinstance(value, expected_type):
                errors[field] = f'Expected {expected_type.__name__}, got {type(value).__name__}'
                continue
                
            # Length validation
            if 'max_length' in rules and len(str(value)) > rules['max_length']:
                errors[field] = f'Exceeds maximum length of {rules["max_length"]}'
                
            # Pattern validation (prevents injection)
            if 'pattern' in rules and not rules['pattern'].match(str(value)):
                errors[field] = 'Invalid format'
                
            # Sanitization
            if rules.get('sanitize', False):
                data[field] = self._sanitize_input(value)
                
        return len(errors) == 0, errors

def require_auth_and_permission(resource: str, action: str):
    """Decorator combining authentication and authorization."""
    def decorator(func):
        @wraps(func)
        def wrapper(self, *args, **kwargs):
            # Extract token from request headers
            token = self._extract_token_from_request()
            if not token:
                raise SecurityError('Authentication required')
                
            # Authenticate user
            security = SecurityLayer()
            context = security.authenticate_user(token)
            if not context:
                raise SecurityError('Invalid authentication')
                
            # Check authorization
            if not security.authorize_action(context, resource, action):
                raise SecurityError('Insufficient permissions')
                
            # Inject security context into request
            kwargs['security_context'] = context
            
            return func(self, *args, **kwargs)
        return wrapper
    return decorator
```

### 3. Data Protection & Encryption

**Encryption at Rest and in Transit**
```python
from cryptography.fernet import Fernet
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.kdf.pbkdf2 import PBKDF2HMAC
import base64
import os

class DataProtection:
    """Handle encryption and data protection throughout system."""
    
    def __init__(self):
        self.encryption_key = self._derive_encryption_key()
        self.cipher_suite = Fernet(self.encryption_key)
        
    def _derive_encryption_key(self) -> bytes:
        """Derive encryption key from environment secret."""
        password = os.environ.get('ENCRYPTION_MASTER_KEY', '').encode()
        salt = os.environ.get('ENCRYPTION_SALT', 'default_salt').encode()
        
        kdf = PBKDF2HMAC(
            algorithm=hashes.SHA256(),
            length=32,
            salt=salt,
            iterations=100000,  # High iteration count for security
        )
        key = base64.urlsafe_b64encode(kdf.derive(password))
        return key
        
    def encrypt_sensitive_data(self, plaintext: str) -> str:
        """Encrypt PII and sensitive business data."""
        if not plaintext:
            return plaintext
            
        encrypted_data = self.cipher_suite.encrypt(plaintext.encode())
        return base64.urlsafe_b64encode(encrypted_data).decode()
        
    def decrypt_sensitive_data(self, ciphertext: str) -> str:
        """Decrypt sensitive data for authorized use."""
        if not ciphertext:
            return ciphertext
            
        try:
            encrypted_data = base64.urlsafe_b64decode(ciphertext.encode())
            decrypted_data = self.cipher_suite.decrypt(encrypted_data)
            return decrypted_data.decode()
        except Exception:
            raise SecurityError('Decryption failed - data may be corrupted')
            
    def hash_password(self, password: str) -> str:
        """Secure password hashing with salt."""
        salt = bcrypt.gensalt(rounds=12)  # High cost factor
        hashed = bcrypt.hashpw(password.encode('utf-8'), salt)
        return hashed.decode('utf-8')
        
    def verify_password(self, password: str, hashed: str) -> bool:
        """Verify password against hash."""
        return bcrypt.checkpw(password.encode('utf-8'), hashed.encode('utf-8'))

# Database field-level encryption
class SecureDatabaseField:
    """Automatically encrypt/decrypt sensitive database fields."""
    
    def __init__(self, data_protection: DataProtection):
        self.dp = data_protection
        
    def __set_name__(self, owner, name):
        self.name = name
        self.private_name = f'_encrypted_{name}'
        
    def __get__(self, instance, owner):
        if instance is None:
            return self
        encrypted_value = getattr(instance, self.private_name, None)
        if encrypted_value:
            return self.dp.decrypt_sensitive_data(encrypted_value)
        return None
        
    def __set__(self, instance, value):
        if value:
            encrypted_value = self.dp.encrypt_sensitive_data(str(value))
            setattr(instance, self.private_name, encrypted_value)
        else:
            setattr(instance, self.private_name, None)

# Usage example
class FarmModel:
    """Farm data with automatic encryption of sensitive fields."""
    
    def __init__(self):
        self.dp = DataProtection()
        
    # These fields are automatically encrypted/decrypted
    owner_ssn = SecureDatabaseField(DataProtection())
    bank_account = SecureDatabaseField(DataProtection())
    
    # Non-sensitive fields stored in plaintext
    farm_name: str
    location: str
```

### 4. SQL Injection Prevention

**Parameterized Queries and ORM Usage**
```python
import psycopg2
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

class SecureDatabaseAccess:
    """Database access with SQL injection prevention."""
    
    def __init__(self, connection_string: str):
        self.engine = create_engine(connection_string)
        self.Session = sessionmaker(bind=self.engine)
        
    def get_farm_data_secure(self, farm_id: str, date_range: tuple) -> List[dict]:
        """Secure database query using parameterized statements."""
        
        # ✅ SECURE: Using parameterized query
        query = text("""
            SELECT farm_id, measurement_date, pig_count, avg_weight
            FROM farm_measurements 
            WHERE farm_id = :farm_id 
              AND measurement_date BETWEEN :start_date AND :end_date
            ORDER BY measurement_date DESC
        """)
        
        with self.Session() as session:
            result = session.execute(query, {
                'farm_id': farm_id,
                'start_date': date_range[0], 
                'end_date': date_range[1]
            })
            
            return [dict(row) for row in result]
    
    def get_farm_data_vulnerable(self, farm_id: str, date_range: tuple) -> List[dict]:
        """❌ VULNERABLE: String concatenation allows SQL injection."""
        
        # This is what NOT to do - vulnerable to injection
        query = f"""
            SELECT * FROM farm_measurements 
            WHERE farm_id = '{farm_id}' 
              AND measurement_date BETWEEN '{date_range[0]}' AND '{date_range[1]}'
        """
        
        # Attacker could pass: farm_id = "'; DROP TABLE farm_measurements; --"
        
    def validate_database_inputs(self, **params) -> dict:
        """Additional input validation before database operations."""
        
        validated = {}
        
        for key, value in params.items():
            # Whitelist validation for known parameters
            if key == 'farm_id':
                if not re.match(r'^[A-Za-z0-9_-]+$', value):
                    raise ValueError(f'Invalid farm_id format: {value}')
                validated[key] = value
                
            elif key in ['start_date', 'end_date']:
                # Validate date format
                try:
                    validated[key] = datetime.strptime(value, '%Y-%m-%d').date()
                except ValueError:
                    raise ValueError(f'Invalid date format: {value}')
                    
            else:
                # Unknown parameter - reject
                raise ValueError(f'Unknown parameter: {key}')
                
        return validated
```

### 5. API Security

**Rate Limiting and DDoS Protection**
```python
import time
from collections import defaultdict, deque
from threading import Lock
import redis

class RateLimiter:
    """Rate limiting to prevent abuse and DDoS attacks."""
    
    def __init__(self, redis_client: redis.Redis):
        self.redis = redis_client
        self.local_counters = defaultdict(deque)
        self.lock = Lock()
        
    def check_rate_limit(self, 
                        client_id: str, 
                        limit: int = 100, 
                        window_seconds: int = 3600) -> tuple[bool, dict]:
        """
        Check if client has exceeded rate limit.
        
        Args:
            client_id: Unique identifier for client (IP, user ID, API key)
            limit: Maximum requests allowed in window
            window_seconds: Time window in seconds
            
        Returns:
            (allowed, info) - whether request is allowed and rate limit info
        """
        
        now = time.time()
        window_start = now - window_seconds
        
        # Use Redis for distributed rate limiting
        pipe = self.redis.pipeline()
        
        # Remove expired entries
        pipe.zremrangebyscore(f"rate_limit:{client_id}", 0, window_start)
        
        # Count current requests in window
        pipe.zcard(f"rate_limit:{client_id}")
        
        # Add current request
        pipe.zadd(f"rate_limit:{client_id}", {str(now): now})
        
        # Set expiration
        pipe.expire(f"rate_limit:{client_id}", window_seconds)
        
        results = pipe.execute()
        current_count = results[1] + 1  # +1 for current request
        
        rate_limit_info = {
            'limit': limit,
            'remaining': max(0, limit - current_count),
            'reset_time': int(now + window_seconds),
            'window_seconds': window_seconds
        }
        
        if current_count > limit:
            # Log rate limit violation
            self._log_rate_limit_violation(client_id, current_count, limit)
            return False, rate_limit_info
            
        return True, rate_limit_info
        
    def _log_rate_limit_violation(self, client_id: str, count: int, limit: int):
        """Log rate limit violations for security monitoring."""
        self.logger.warning(
            "Rate limit exceeded",
            extra={
                'client_id': client_id,
                'request_count': count,
                'limit': limit,
                'event_type': 'rate_limit_violation'
            }
        )

def rate_limit(limit: int = 100, window: int = 3600):
    """Decorator for applying rate limits to API endpoints."""
    def decorator(func):
        @wraps(func)
        def wrapper(self, request, *args, **kwargs):
            rate_limiter = RateLimiter(self.redis_client)
            
            # Identify client (prefer user ID, fallback to IP)
            client_id = getattr(request, 'user_id', None) or request.remote_addr
            
            allowed, info = rate_limiter.check_rate_limit(client_id, limit, window)
            
            if not allowed:
                # Return 429 Too Many Requests
                response = {
                    'error': 'Rate limit exceeded',
                    'retry_after': info['reset_time']
                }
                return self._error_response(response, status_code=429, headers={
                    'X-RateLimit-Limit': str(info['limit']),
                    'X-RateLimit-Remaining': str(info['remaining']),
                    'X-RateLimit-Reset': str(info['reset_time']),
                    'Retry-After': str(info['window_seconds'])
                })
                
            # Add rate limit headers to successful response
            response = func(self, request, *args, **kwargs)
            response.headers.update({
                'X-RateLimit-Limit': str(info['limit']),
                'X-RateLimit-Remaining': str(info['remaining']),
                'X-RateLimit-Reset': str(info['reset_time'])
            })
            
            return response
        return wrapper
    return decorator
```

### 6. Security Monitoring & Incident Response

**Security Event Logging**
```python
import json
import logging
from datetime import datetime
from enum import Enum

class SecurityEventType(Enum):
    """Classification of security events."""
    AUTHENTICATION_FAILURE = "auth_failure"
    AUTHORIZATION_FAILURE = "authz_failure"
    SUSPICIOUS_ACTIVITY = "suspicious_activity"
    DATA_ACCESS = "data_access"
    ADMIN_ACTION = "admin_action"
    RATE_LIMIT_VIOLATION = "rate_limit_violation"
    INJECTION_ATTEMPT = "injection_attempt"

class SecurityLogger:
    """Centralized security event logging."""
    
    def __init__(self):
        # Configure separate security logger
        self.logger = logging.getLogger('security')
        handler = logging.FileHandler('/var/log/security/security_events.log')
        formatter = logging.Formatter(
            '%(asctime)s | %(levelname)s | %(message)s'
        )
        handler.setFormatter(formatter)
        self.logger.addHandler(handler)
        self.logger.setLevel(logging.INFO)
        
    def log_security_event(self, 
                          event_type: SecurityEventType,
                          user_id: str = None,
                          details: dict = None,
                          severity: str = 'INFO'):
        """Log structured security events for monitoring."""
        
        event_data = {
            'timestamp': datetime.utcnow().isoformat(),
            'event_type': event_type.value,
            'user_id': user_id,
            'severity': severity,
            'details': details or {}
        }
        
        # Add contextual information
        event_data['details']['server'] = os.uname().nodename
        event_data['details']['process_id'] = os.getpid()
        
        log_message = json.dumps(event_data)
        
        if severity == 'CRITICAL':
            self.logger.critical(log_message)
            self._trigger_security_alert(event_data)
        elif severity == 'WARNING':
            self.logger.warning(log_message)
        else:
            self.logger.info(log_message)
            
    def _trigger_security_alert(self, event_data: dict):
        """Trigger immediate response for critical security events."""
        # Send to SIEM, PagerDuty, etc.
        pass

# Usage in security-sensitive operations
def secure_farm_data_access(farm_id: str, user_id: str) -> dict:
    """Example of security logging in data access."""
    
    security_logger = SecurityLogger()
    
    try:
        # Log data access attempt
        security_logger.log_security_event(
            SecurityEventType.DATA_ACCESS,
            user_id=user_id,
            details={
                'resource': f'farm_data:{farm_id}',
                'action': 'read',
                'ip_address': request.remote_addr
            }
        )
        
        # Perform secure data retrieval
        data = get_farm_data_secure(farm_id)
        return data
        
    except SecurityError as e:
        # Log security violation
        security_logger.log_security_event(
            SecurityEventType.AUTHORIZATION_FAILURE,
            user_id=user_id,
            details={
                'resource': f'farm_data:{farm_id}',
                'error': str(e),
                'ip_address': request.remote_addr
            },
            severity='WARNING'
        )
        raise
```

## Security Quality Gates

**Pre-Deployment Security Checklist**
```markdown
## Security Validation Checklist

### Authentication & Authorization
- [ ] All endpoints require authentication
- [ ] Role-based access control implemented
- [ ] Token expiration and refresh handled
- [ ] Multi-factor authentication for admin accounts

### Input Validation & Injection Prevention  
- [ ] All user inputs validated and sanitized
- [ ] Parameterized queries used for database access
- [ ] File upload restrictions in place
- [ ] XSS prevention measures implemented

### Data Protection
- [ ] Sensitive data encrypted at rest
- [ ] All communications use TLS 1.3+
- [ ] PII properly classified and protected
- [ ] Secure key management practices

### Infrastructure Security
- [ ] Rate limiting implemented
- [ ] CORS policies properly configured
- [ ] Security headers included in responses
- [ ] Regular security updates applied

### Monitoring & Response
- [ ] Security event logging comprehensive
- [ ] Anomaly detection in place
- [ ] Incident response procedures documented
- [ ] Regular security assessments scheduled
```

Remember: Security is everyone's responsibility. Build security into every component and assume that every other component may be compromised.
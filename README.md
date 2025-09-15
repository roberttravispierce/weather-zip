# WeatherZip - An Example Rails Application

[![Ruby](https://img.shields.io/badge/Ruby-3.4.4-red)](https://www.ruby-lang.org)
[![Rails](https://img.shields.io/badge/Rails-8.0.2-red)](https://rubyonrails.org)
[![Tests](https://img.shields.io/badge/Tests-Passing-green)](https://github.com/roberttravispierce/weather-zip/actions)
[![Test Coverage](https://img.shields.io/badge/coverage-86%25-green)](https://github.com/roberttravispierce/weather-zip)

**WeatherZip** is a responsive weather forecast service that provides instant weather data for any US location. Built as a demonstration of senior-level Rails engineering practices, the application emphasizes clean architecture, comprehensive testing, intelligent caching, and production-ready deployment.

<img width="460" alt="Image" src="https://github.com/user-attachments/assets/4b7245dd-27ab-4eef-83de-44890a418270" />


**Live Demo Application**: [weatherzip.app](https://weatherzip.app)

**Staging Application**: [staging.weatherzip.app](https://weatherzip.app)

---
## General Implementation Plan:
This was the abbreviated planning doc I used for implementing and deploying the app due to time constraint expectations in the assessment.

- [x] Install Rails 8
- [x] Setup gems and environment
- [x] Configure Application and database
- [x] Setup testing
- [x] Setup WeatherAPI service
- [x] Implement MVP (no UI)
- [x] Add basic UI
- [x] Enhance UI with additional features (Note: at this point, about 3.5 hrs into the coding, the app met the basic functional criteria and a screenshot of it running locally is shown above.)
- [x] Prep for staging/production deploy
- [x] Documentation

## Technical Decisions & Rationale

### API Provider Selection

After evaluating multiple weather data providers, **WeatherAPI.com** was selected to fulfill the requirements. Other options considered:
- OpenWeatherMap (requires separate calls for current/forecast)
- Weather.gov (US only, complex response format)
- Tomorrow.io (limited free tier)

### Technology Stack

The application leverages a modern Rails 8 stack, informed by production experience with developing and maintaining [Disciplecraft.com](https://disciplecraft.com):

- **Rails 8.0**: Latest stable release with built-in caching improvements
- **Stimulus/Hotwire**: Reactive UI without JavaScript framework complexity
- **Tailwind CSS**: Utility-first CSS for rapid, consistent styling
- **PostgreSQL**: Production-grade database (based on using Heroku for production deployment)
- **SolidCache**: Rails 8's built-in caching solution
- **HTTParty**: Time-tested HTTP client with clean DSL

This stack prioritizes:
- Developer productivity
- Maintainability
- Production stability
- Minimal JavaScript complexity

## Architecture & Design Patterns

### Service Object Pattern
```ruby
app/services/
├── weather_service.rb       # Orchestrates weather data fetching
├── cache_service.rb         # Manages caching logic
└── application_service.rb   # Base service class
```
Rationale: Encapsulates business logic, keeps controllers thin, enables easy testing and reuse.

Value Objects
```ruby
rubyapp/models/
├── weather_data.rb          # Immutable weather data structure
└── location.rb              # Location parsing and validation
```
Rationale: Ensures data integrity, provides clear interfaces, enables type checking.

### Caching Strategy
Implemented multi-level caching with 30-minute TTL:
- Primary Key: ZIP code (when available)
- Fallback Key: Normalized location string
- Cache Warming: Pre-fetches common locations
- Race Condition Prevention: Uses Rails' race_condition_ttl

### Cache key examples:
```ruby
"weather:zip:10001"          # ZIP code based
"weather:city:new_york_ny"   # City based
```

### Cache Performance:
- Cache Hit: ~5ms response time
- Cache Miss: ~200-400ms (API call)
- 30-minute TTL balances freshness vs API limits

## Production Considerations
### Scalability

- Horizontal Scaling: Stateless design supports multiple dynos
- Database Connection Pooling: Configured for concurrent requests
- Redis Ready: Can switch from SolidCache to Redis for high traffic
- CDN Compatible: Static assets fingerprinted and cacheable
- Rate Limiting: Implements client-side throttling to prevent API abuse

### Error Handling
Comprehensive error handling for production resilience:
- API timeouts (10-second limit)
- Invalid locations
- Rate limiting (429 responses)
- Network failures
- Malformed responses

### Monitoring & Observability
- Structured Logging: JSON logs for aggregation
- Error Tracking: Integrates with Heroku error monitoring
- Performance Metrics: Response time tracking via Heroku metrics

### Security

- API Key Management: Uses Rails encrypted credentials
- Input Sanitization: Validates and sanitizes location input
- CORS Headers: Properly configured for API access
- SQL Injection Prevention: Parameterized queries only
- XSS Protection: Rails default protections enabled

### Testing Strategy
Test Coverage: 86%
```bash
# Run full test suite
rails test

# Run with coverage report
rails test:coverage
```

### Testing Approach

- Unit Tests (test/services/): Service objects, business logic
- Integration Tests (test/controllers/): Request/response cycles
- System Tests (test/system/): End-to-end user flows
- VCR Cassettes: Recorded API responses for consistent testing

Key Test Scenarios

- Valid ZIP codes (5-digit, ZIP+4)
- City/state combinations
- Full addresses
- Cache hit/miss scenarios
- API error handling
- Invalid location handling
- Rate limiting
- Network timeouts

## Code Quality & Best Practices
### Naming Conventions

- Models: Singular, descriptive (WeatherData, Location)
- Services: Action-oriented (FetchWeatherService)
- Controllers: RESTful resource names
- Methods: Verb phrases for actions, noun phrases for queries

### SOLID Principles

- Single Responsibility: Each service has one clear purpose
- Open/Closed: Extensible through inheritance and modules
- Liskov Substitution: Consistent interfaces for services
- Interface Segregation: Small, focused interfaces
- Dependency Inversion: Depends on abstractions, not concretions

## Documentation

- Inline Comments: Explain "why" not "what"
- YARD Documentation: Service and method documentation
- README: Comprehensive setup and architecture guide
- API Documentation: Clear endpoint documentation

## Deployment
### Environments
- Production: weatherzip.app
- Staging: staging.weatherzip.com
- CI/CD: GitHub Actions → Heroku Pipeline

### Deployment Process
Automated deployment pipeline:
1. Push to main branch
2. Run test suite
3. Deploy to staging
4. Manual promotion to production

### Infrastructure
- Hosting: Heroku (PaaS for rapid deployment)
- Database: PostgreSQL (Heroku Postgres)
- Cache: SolidCache (file-based in development, memory in production)
- CDN: Cloudflare (for static assets)

## Local Development
### Prerequisites
- Ruby 3.3.0
- PostgreSQL 14+
- Node.js 18+ (for Tailwind CSS)

### Setup
```bash
# Clone repository
git clone https://github.com/roberttravispierce/weather-zip.git
cd weather-zip

# Install dependencies
bundle install

# Setup environment
cp .env.example .env

# Add your WeatherAPI.com key to .env

# Setup database
rails db:create db:migrate

# Run tests
rails test

# Start server
bin/dev

# Visit http://localhost:3000
```

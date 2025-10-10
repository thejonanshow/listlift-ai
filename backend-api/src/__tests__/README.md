# Backend Tests

## Running Tests

```bash
# Run all tests
npm test

# Run tests in watch mode
npm test -- --watch

# Run with coverage
npm test -- --coverage

# Run specific test file
npm test ai.service.test.ts
```

## Test Structure

- `ai.service.test.ts` - Unit tests for AI analysis and description generation
- `api.integration.test.ts` - Integration tests for REST API endpoints
- `helpers.ts` - Shared test utilities and mock data generators

## Test Coverage

### AI Service Tests
- Category inference with confidence scoring
- Fallback description generation
- OCR text extraction and brand detection
- Error handling and resilience
- Complete analysis flow validation

### API Integration Tests
- Image upload and validation
- Product CRUD operations
- WebSocket event emissions
- Database interactions
- Error handling and edge cases

## Adding New Tests

1. Create test file in `__tests__/` directory
2. Import necessary helpers from `helpers.ts`
3. Use vitest's `describe`, `it`, `expect` for structure
4. Mock external dependencies as needed
5. Run tests to verify

## Mocking

External services are mocked to enable fast, isolated testing:
- Google Cloud Vision API
- Anthropic Claude API
- Cloudinary storage
- Database connections

See `helpers.ts` for mock data generators.

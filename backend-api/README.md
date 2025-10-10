# ListLift Backend API

Consolidated backend service for ListLift AI - handles image uploads, AI analysis, and data persistence.

## Architecture

This service consolidates the functionality of multiple microservices into a single, maintainable codebase:

- **Upload Service**: Image upload to Cloudinary with Sharp optimization
- **Vision Service**: Google Cloud Vision API for image analysis
- **LLM Service**: Claude AI for product description generation
- **Database**: PostgreSQL with connection pooling
- **Real-time Updates**: Socket.io for live progress updates

## Setup

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment

Create a `.env` file with:

```bash
# Server Configuration
PORT=3001
FRONTEND_URL=http://localhost:3000

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=listlift
DB_USER=postgres
DB_PASSWORD=postgres

# Cloudinary (Required)
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret

# Google Cloud Vision (Optional - falls back to basic analysis)
GOOGLE_CLOUD_PROJECT_ID=your_project_id
GOOGLE_APPLICATION_CREDENTIALS=/path/to/credentials.json

# Anthropic Claude (Optional - falls back to template descriptions)
ANTHROPIC_API_KEY=sk-ant-your-key
```

### 3. Set Up Database

```bash
# Using Docker
docker run --name listlift-postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=listlift \
  -p 5432:5432 \
  -d postgres:15

# Or install PostgreSQL locally
# The schema will be created automatically on first run
```

### 4. Run

```bash
# Development (with hot reload)
npm run dev

# Production
npm run build
npm start
```

## API Endpoints

### Health Check
- `GET /health` - Server health status

### Products
- `POST /upload` - Upload and create product
  - Body: multipart/form-data with `image` file
  - Returns: Product object with `id` and `status: 'uploaded'`
  - Triggers async AI analysis

- `GET /products` - List all products
  - Returns: Array of product objects

- `GET /products/:id` - Get single product
  - Returns: Product object or 404

- `PATCH /products/:id` - Update product
  - Body: JSON with fields to update
  - Returns: Updated product object

- `DELETE /products/:id` - Delete product
  - Returns: Success response

## Real-time Events

Connect to Socket.io to receive live updates:

```javascript
import io from 'socket.io-client';

const socket = io('http://localhost:3001');

socket.on('product:created', (product) => {
  console.log('New product:', product);
});

socket.on('product:analyzing', ({ productId }) => {
  console.log('Analyzing:', productId);
});

socket.on('product:vision_complete', ({ productId, visionResult }) => {
  console.log('Vision analysis done:', productId);
});

socket.on('product:ready', (product) => {
  console.log('Product ready:', product);
});

socket.on('product:error', ({ productId, error }) => {
  console.error('Analysis error:', productId, error);
});
```

## Product Processing Flow

1. **Upload** → Image uploaded to Cloudinary, product created with `status: 'uploaded'`
2. **Analysis Start** → Status changes to `'analyzing'`, socket event emitted
3. **Vision AI** → Google Cloud Vision analyzes image for labels, colors, text
4. **LLM Generation** → Claude generates title, description, category
5. **Ready** → Status changes to `'ready'`, product fully populated

## Fallback Modes

The service has intelligent fallbacks for development:

- **No Cloudinary**: Returns mock URLs (for testing without Cloudinary account)
- **No Google Vision**: Uses filename-based heuristics and common patterns
- **No Claude API**: Generates template descriptions based on vision labels

This allows development without all API keys configured.

## Testing

```bash
npm test
```

Tests cover:
- Database operations
- Image upload and optimization
- Vision analysis
- LLM description generation
- API endpoints

## Error Handling

The service handles errors gracefully:
- Invalid image formats
- API failures
- Database connection issues
- Network errors

All errors are logged and appropriate HTTP status codes are returned.

## Performance

- Connection pooling for database
- Image optimization with Sharp
- Async processing for AI analysis
- Real-time updates via Socket.io
- Proper indexing on database

## Security

- CORS configured for frontend origin
- File size limits (10MB)
- Image format validation
- SQL injection prevention via parameterized queries
- Environment variable validation

## Monitoring

Logs include:
- Request/response timing
- Database query performance
- AI provider responses
- Error stack traces
- Client connections

## Production Deployment

For production deployment:

1. Set appropriate environment variables
2. Use a managed PostgreSQL service (AWS RDS, Neon, Supabase)
3. Configure Cloudinary for CDN
4. Set up proper logging/monitoring
5. Use PM2 or similar for process management
6. Enable HTTPS
7. Configure rate limiting

## License

MIT

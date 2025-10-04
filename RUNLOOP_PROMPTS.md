# ListLift AI - Complete Runloop Agent Prompts

## Agent Execution Order

```
Agent 1 (Database) → MUST COMPLETE FIRST
    ↓
Agents 2, 3, 4, 6 → RUN IN PARALLEL
    ↓
Agent 5 (Orchestrator) → DEPENDS ON 3, 4
    ↓
Agent 7 (PWA) → DEPENDS ON ALL BACKEND
```

---

## Agent 1: Database & Shared Types

**Branch:** `agent-1-database`
**Priority:** 🔴 CRITICAL - Must complete before all others

```
PROJECT: ListLift AI - Database Schema & TypeScript Types
REPOSITORY: https://github.com/yourname/listlift-ai
BRANCH: agent-1-database

BUILD: PostgreSQL database schema and shared TypeScript types for an AI-powered reseller platform.

REQUIREMENTS:

1. DATABASE SCHEMA (services/database/schema.sql):

CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    image_url TEXT NOT NULL,
    thumbnail_url TEXT,
    
    -- AI Analysis
    ai_raw_data JSONB DEFAULT '{}',
    vision_labels JSONB DEFAULT '[]',
    vision_provider TEXT,
    
    -- Product Info
    title TEXT,
    description TEXT,
    brand TEXT,
    category TEXT,
    condition TEXT CHECK (condition IN ('new', 'like_new', 'good', 'fair', 'poor')),
    size TEXT,
    color TEXT,
    
    -- Pricing
    our_price DECIMAL(10,2),
    pricing_guidance JSONB DEFAULT '{}',
    
    -- Status
    status TEXT DEFAULT 'uploaded' CHECK (status IN ('uploaded', 'analyzing', 'ready', 'listed', 'sold')),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE listings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    platform TEXT NOT NULL CHECK (platform IN ('ebay', 'facebook')),
    platform_listing_id TEXT,
    listing_url TEXT,
    status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'sold', 'ended')),
    platform_data JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_listings_product ON listings(product_id);

2. SHARED TYPES (packages/shared-types/src/index.ts):

export interface Product {
  id: string;
  image_url: string;
  thumbnail_url?: string;
  ai_raw_data: Record<string, any>;
  vision_labels: VisionLabel[];
  vision_provider?: string;
  title?: string;
  description?: string;
  brand?: string;
  category?: string;
  condition?: 'new' | 'like_new' | 'good' | 'fair' | 'poor';
  size?: string;
  color?: string;
  our_price?: number;
  pricing_guidance?: PricingGuidance;
  status: 'uploaded' | 'analyzing' | 'ready' | 'listed' | 'sold';
  created_at: Date;
  updated_at: Date;
}

export interface Listing {
  id: string;
  product_id: string;
  platform: 'ebay' | 'facebook';
  platform_listing_id?: string;
  listing_url?: string;
  status: 'draft' | 'published' | 'sold' | 'ended';
  platform_data: Record<string, any>;
  created_at: Date;
  updated_at: Date;
}

export interface VisionLabel {
  label: string;
  confidence: number;
}

export interface VisionResult {
  labels: VisionLabel[];
  text: string[];
  colors: string[];
  provider: string;
}

export interface LLMResult {
  title: string;
  description: string;
  category: string;
  brand?: string;
  provider: string;
}

export interface PricingGuidance {
  suggested_price: number;
  confidence: number;
}

export interface ApiResponse<T> {
  success: boolean;
  data?: T;
  error?: {
    message: string;
    code: string;
  };
}

3. MIGRATIONS (use node-pg-migrate):
   - Create initial migration
   - Seed 3 test products

4. DB CLIENT (packages/db-client/src/index.ts):
   - Connection pool
   - Query helpers with types
   - Export configured client

DELIVERABLES:
- /services/database/schema.sql
- /services/database/migrations/001_initial.sql
- /services/database/seed.sql
- /packages/shared-types/src/index.ts
- /packages/shared-types/package.json
- /packages/db-client/src/index.ts  
- /packages/db-client/package.json
- README.md with setup instructions

EXIT CRITERIA:
✓ Schema creates successfully
✓ Types compile without errors
✓ Migrations run
✓ Seed data loads
✓ Other services can import types
```

---

## Agent 2: Upload Service

**Branch:** `agent-2-upload`
**Depends on:** Agent 1

```
PROJECT: ListLift AI - Image Upload Service
BRANCH: agent-2-upload
DEPENDS ON: agent-1 (types package)

BUILD: Image upload service with multi-provider storage.

PORT: 3001

REQUIREMENTS:

1. EXPRESS API:
POST /upload - Upload image
GET /images/:productId - Get image URLs
GET /health - Health check

2. STORAGE PROVIDERS (with fallback):
- Cloudinary (primary)
- ImageKit (fallback)
Use environment variables to detect which is configured

3. IMAGE PROCESSING:
- Use Sharp for thumbnails (300x300)
- Validate: JPEG, PNG, WebP only
- Max size: 10MB
- Strip EXIF data

4. FLOW:
- Accept multipart/form-data
- Process with Sharp
- Upload to storage provider
- Create product record in database (status='uploaded')
- Return productId and URLs

DEPENDENCIES:
- express
- multer
- sharp
- cloudinary
- @listlift/shared-types (from Agent 1)
- pg (PostgreSQL client)

DELIVERABLES:
- /services/upload/src/index.ts
- /services/upload/src/storage/cloudinary.ts
- /services/upload/src/storage/imagekit.ts
- /services/upload/src/processor.ts
- /services/upload/package.json
- /services/upload/Dockerfile
- /services/upload/README.md

EXIT CRITERIA:
✓ Service runs on port 3001
✓ Uploads to Cloudinary
✓ Creates thumbnails
✓ Saves to database
✓ Returns valid JSON
```

---

## Agent 3: Vision Service

**Branch:** `agent-3-vision`
**Depends on:** Agent 1

```
PROJECT: ListLift AI - Vision Analysis Service  
BRANCH: agent-3-vision

BUILD: Multi-provider vision API service with automatic fallback.

PORT: 3003

REQUIREMENTS:

1. VISION PROVIDERS (implement with fallback chain):
Priority order:
a. Google Cloud Vision (if GOOGLE_CLOUD_PROJECT_ID set)
b. Azure Computer Vision (if AZURE_VISION_KEY set)
c. AWS Rekognition (if AWS_ACCESS_KEY_ID set)

2. ENDPOINT:
POST /analyze/vision
Body: { imageUrl: string, productId: string }
Response: {
  success: true,
  data: {
    labels: [{label: string, confidence: number}],
    text: string[],
    colors: string[],
    provider: string
  }
}

3. PROVIDER ROTATION:
- Try primary provider
- If rate limited (429) or error, try next
- Return result with provider name
- Log which provider was used

4. NORMALIZATION:
All providers return same format regardless of their native response structure

DEPENDENCIES:
- express
- @google-cloud/vision
- @azure/cognitiveservices-computervision  
- @aws-sdk/client-rekognition
- @listlift/shared-types

DELIVERABLES:
- /services/vision/src/index.ts
- /services/vision/src/providers/google.ts
- /services/vision/src/providers/azure.ts
- /services/vision/src/providers/aws.ts
- /services/vision/src/normalizer.ts
- /services/vision/package.json
- /services/vision/Dockerfile

EXIT CRITERIA:
✓ Runs on port 3003
✓ Implements at least Google Vision
✓ Automatic fallback works
✓ Returns normalized results
```

---

## Agent 4: LLM Service

**Branch:** `agent-4-llm`
**Depends on:** Agent 1

```
PROJECT: ListLift AI - LLM Description Generator
BRANCH: agent-4-llm

BUILD: Multi-provider LLM service for product descriptions.

PORT: 3004

REQUIREMENTS:

1. LLM PROVIDERS (with fallback):
Priority:
a. Google Gemini Flash (if GEMINI_API_KEY)
b. Groq (if GROQ_API_KEY)
c. Together AI (if TOGETHER_AI_API_KEY)

2. ENDPOINT:
POST /generate
Body: {
  productId: string,
  visionLabels: string[],
  textDetections: string[],
  colors: string[]
}

Response: {
  success: true,
  data: {
    title: string,
    description: string,
    category: string,
    brand?: string,
    provider: string
  }
}

3. PROMPT TEMPLATE:
"Create a product listing based on:
Labels: {labels}
Text detected: {text}
Colors: {colors}

Return JSON only:
{
  \"title\": \"SEO-optimized title (60 chars max)\",
  \"description\": \"Detailed description (200-300 words)\",
  \"category\": \"Product category\",
  \"brand\": \"Brand name if identifiable\"
}"

4. PROVIDER ROTATION:
Same logic as Vision service - try providers in order until success

DEPENDENCIES:
- express
- @google/generative-ai
- groq-sdk
- together-ai
- @listlift/shared-types

DELIVERABLES:
- /services/gpt/src/index.ts
- /services/gpt/src/providers/gemini.ts
- /services/gpt/src/providers/groq.ts
- /services/gpt/src/providers/together.ts
- /services/gpt/src/prompts.ts
- /services/gpt/package.json
- /services/gpt/Dockerfile

EXIT CRITERIA:
✓ Runs on port 3004
✓ Generates descriptions
✓ Automatic fallback
✓ Returns valid JSON
```

---

## Agent 5: Orchestrator Service

**Branch:** `agent-5-orchestrator`
**Depends on:** Agents 1, 3, 4

```
PROJECT: ListLift AI - AI Orchestrator
BRANCH: agent-5-orchestrator

BUILD: Orchestrates Vision + LLM services with job queue and WebSocket updates.

PORT: 3005

REQUIREMENTS:

1. EXPRESS + SOCKET.IO:
POST /analyze/product - Start analysis
GET /analyze/status/:jobId - Check status
WebSocket for real-time updates

2. JOB QUEUE (Bull + Redis):
- Job type: 'analyze-product'
- Max concurrency: 5
- Retry: 3 attempts
- Timeout: 2 minutes

3. WORKFLOW:
a. Receive request → create job
b. Call Vision service (port 3003) → emit progress 0-40%
c. Call LLM service (port 3004) with vision results → emit progress 40-80%
d. Update database with combined results → emit progress 80-100%
e. Update product status to 'ready'
f. Emit 'analysis-complete' event

4. WEBSOCKET EVENTS:
Client: socket.emit('subscribe-product', productId)
Server emits:
- 'analysis-progress': {stage, progress, timestamp}
- 'analysis-complete': {productId, result}
- 'analysis-error': {productId, error}

5. ERROR HANDLING:
- If Vision fails: retry with different provider
- If LLM fails: use fallback
- Save partial results
- Emit error events

DEPENDENCIES:
- express
- socket.io
- bull
- ioredis
- axios
- @listlift/shared-types
- pg

DELIVERABLES:
- /services/orchestrator/src/index.ts
- /services/orchestrator/src/queue.ts
- /services/orchestrator/src/worker.ts
- /services/orchestrator/src/websocket.ts
- /services/orchestrator/src/clients/vision.ts
- /services/orchestrator/src/clients/llm.ts
- /services/orchestrator/package.json
- /services/orchestrator/Dockerfile

EXIT CRITERIA:
✓ Runs on port 3005
✓ Job queue processes jobs
✓ Calls Vision and LLM services
✓ WebSocket emits progress
✓ Updates database
```

---

## Agent 6: Listing Service

**Branch:** `agent-6-listing`
**Depends on:** Agent 1

```
PROJECT: ListLift AI - Multi-Platform Listing Service
BRANCH: agent-6-listing

BUILD: Create listings on eBay and Facebook Marketplace.

PORT: 3006

REQUIREMENTS:

1. ENDPOINTS:
POST /listings/create - Create listing(s)
GET /listings/:productId - Get product listings
PUT /listings/:listingId/sync - Sync status from platform
DELETE /listings/:listingId - End listing

2. EBAY INTEGRATION:
- Use eBay Trading API
- Create fixed-price listings
- Map categories
- Handle item specifics

3. FACEBOOK INTEGRATION:
- Use Facebook Graph API
- Create marketplace listings
- Upload images

4. REQUEST FORMAT:
POST /listings/create
{
  productId: string,
  platforms: ['ebay' | 'facebook'][],
  listingData: {
    title: string,
    description: string,
    price: number,
    category: string,
    condition: string
  }
}

5. DATABASE:
- Create listing records
- Link to products
- Store platform_data
- Track status

DEPENDENCIES:
- express
- ebay-api
- axios (for Facebook API)
- @listlift/shared-types
- pg

DELIVERABLES:
- /services/listing/src/index.ts
- /services/listing/src/platforms/ebay.ts
- /services/listing/src/platforms/facebook.ts
- /services/listing/src/category-mapper.ts
- /services/listing/package.json
- /services/listing/Dockerfile

EXIT CRITERIA:
✓ Runs on port 3006
✓ Creates eBay listings
✓ Creates Facebook listings
✓ Database records created
```

---

## Agent 7: PWA Application

**Branch:** `agent-7-pwa`
**Depends on:** All backend services

```
PROJECT: ListLift AI - Progressive Web App
BRANCH: agent-7-pwa

BUILD: Next.js 14 PWA with customer app + admin dashboard.

PORT: 3000

REQUIREMENTS:

1. NEXT.JS 14 APP ROUTER:
- TypeScript
- Tailwind CSS
- PWA configuration (next-pwa)

2. CUSTOMER APP ROUTES:
- / - Camera capture interface
- /inventory - Product list
- /product/[id] - Product detail + edit
- /listings - Active listings

3. ADMIN ROUTES:
- /admin - Operations dashboard
- /admin/financials - Cost vs revenue tracking
- /admin/health - System health monitoring

4. PWA CONFIGURATION:
manifest.json with:
- name: "ListLift AI"
- short_name: "ListLift"
- display: "standalone"
- icons: Multiple sizes (72x72 to 512x512)
- theme_color: "#0066FF"

Service worker for:
- Offline support
- Upload queue when offline
- Cache images and data

5. KEY COMPONENTS:

CameraCapture.tsx:
- Use getUserMedia API
- Capture photo
- Upload to backend
- Show progress

ProductCard.tsx:
- Display product with image
- Show AI analysis status
- Real-time progress via WebSocket

AdminDashboard.tsx:
- Real-time metrics
- Provider health
- Cost tracking
- System alerts

6. WEBSOCKET CLIENT:
- Connect to orchestrator (port 3005)
- Subscribe to product updates
- Display real-time progress

7. API ROUTES (BFF):
/api/upload → proxy to port 3001
/api/analyze → proxy to port 3005
/api/products → database queries
/api/listings → proxy to port 3006

DEPENDENCIES:
- next 14
- react 18
- typescript
- tailwindcss
- next-pwa
- socket.io-client
- @tanstack/react-query
- @listlift/shared-types

DELIVERABLES:
- /app/(customer)/page.tsx (camera interface)
- /app/(customer)/inventory/page.tsx
- /app/(customer)/product/[id]/page.tsx
- /app/admin/page.tsx (dashboard)
- /app/admin/financials/page.tsx
- /app/admin/health/page.tsx
- /app/api/upload/route.ts
- /app/api/analyze/route.ts
- /app/api/products/route.ts
- /app/api/listings/route.ts
- /components/CameraCapture.tsx
- /components/ProductCard.tsx
- /components/AdminDashboard.tsx
- /public/manifest.json
- /public/sw.js
- /next.config.js (with PWA config)
- package.json
- README.md

EXIT CRITERIA:
✓ Runs on port 3000
✓ Camera works on mobile
✓ Uploads images
✓ Real-time progress updates
✓ Can create listings
✓ PWA installs to home screen
✓ Works offline (queues uploads)
✓ Admin dashboard shows metrics
```

---

## Docker Compose Configuration

Create `docker-compose.yml` in project root:

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: listlift
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data

volumes:
  postgres_data:
  redis_data:
```

---

## Execution Instructions

1. **Start Agent 1 first** - Wait for completion (2-3 hours)
2. **Verify types package** - Ensure other agents can import it
3. **Start Agents 2, 3, 4, 6 in parallel** - All can run simultaneously
4. **Start Agent 5** after Agents 3 and 4 complete
5. **Start Agent 7** after all backend services complete

Total development time: ~12-14 hours with all agents running in parallel.

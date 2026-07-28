# Sefer-Med Backend (Rails)

This is the Rails API backend for Sefer-Med, a medical article analysis platform. It replaces the Next.js backend (`nextjs-backend/`) with a Rails 8.1 API-only application.

## Requirements

- **Ruby** 3.4.3
- **PostgreSQL** 14+
- **Groq API key** — get one at https://console.groq.com/keys

## Setup

```bash
# Install dependencies
bundle install

# Set up environment variables
cp .env.example .env
# Edit .env: set GROQ_API_KEY to your real key

# Create and migrate database
bin/rails db:create
bin/rails db:migrate
```

## Running

```bash
# Start Rails server on port 3002
bin/rails s -p 3002
```

## Running Tests

```bash
bundle exec rspec
```

## API Endpoints

### `POST /api/v1/analyses`
Upload a medical article for AI analysis.

**Request:** `multipart/form-data` with `file` field (PDF, DOCX, or TXT, max 20MB)

**Response (201):**
```json
{
  "id": 1,
  "hasDataset": true,
  "datasetType": "clinical records",
  "datasetDescription": "...",
  "algorithms": [{ "name": "Random Forest", "mentioned_as": "Random Forest classifier" }],
  "confidence": "high",
  "rawSummary": "...",
  "status": "completed",
  "article": { "filename": "paper.pdf", "fileType": "application/pdf", "fileSize": 12345 },
  "createdAt": "...",
  "updatedAt": "..."
}
```

### `GET /api/v1/analyses`
List all analyses (newest first).

### `GET /api/v1/analyses/:id`
Get a single analysis with its algorithms.

## Error Responses

| Status | Meaning |
|--------|---------|
| 400 | Missing file, unsupported type, or empty file |
| 413 | File exceeds 20MB limit |
| 422 | Text extraction failed (empty/unreadable) |
| 502 | Groq API error |
| 500 | Schema validation or unexpected error |

---

## Parallel Testing with Next.js Backend

You can run both backends simultaneously to compare outputs:

**Terminal 1 (Next.js — port 3001):**
```bash
cd nextjs-backend
npm run dev
```

**Terminal 2 (Rails — port 3002):**
```bash
cd backend
bin/rails s -p 3002
```

**Compare outputs:**
```bash
cd backend
bash scripts/compare-backends.sh
```

The comparison script sends the same test file to both backends and diffs the JSON responses.

#!/usr/bin/env bash
# Compare Rails and Next.js backend responses
# Usage: bash scripts/compare-backends.sh [test_file]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
TEST_FILE="${1:-$PROJECT_DIR/backend/spec/fixtures/files/sample_article.txt}"

if [ ! -f "$TEST_FILE" ]; then
  echo "Error: Test file not found: $TEST_FILE"
  echo "Usage: $0 [path/to/test/file]"
  exit 1
fi

echo "=== Sefer-Med Backend Comparison ==="
echo "Test file: $TEST_FILE"
echo ""

# Test Rails backend (port 3002)
echo "--- Rails (port 3002) ---"
rails_response=$(curl -s -w "\n%{http_code}" -X POST http://localhost:3002/api/v1/analyses \
  -F "file=@$TEST_FILE" 2>/dev/null || echo "CONNECTION_ERROR")
rails_http_code=$(echo "$rails_response" | tail -1)
rails_body=$(echo "$rails_response" | head -n -1)
echo "HTTP $rails_http_code"
echo "$rails_body" | python3 -m json.tool 2>/dev/null || echo "$rails_body"
echo ""

# Test Next.js backend (port 3001)
echo "--- Next.js (port 3001) ---"
nextjs_response=$(curl -s -w "\n%{http_code}" -X POST http://localhost:3001/api/analyze-article \
  -F "file=@$TEST_FILE" 2>/dev/null || echo "CONNECTION_ERROR")
nextjs_http_code=$(echo "$nextjs_response" | tail -1)
nextjs_body=$(echo "$nextjs_response" | head -n -1)
echo "HTTP $nextjs_http_code"
echo "$nextjs_body" | python3 -m json.tool 2>/dev/null || echo "$nextjs_body"
echo ""

# Compare (non-field-by-field since Rails adds extra fields)
if [ "$rails_http_code" = "CONNECTION_ERROR" ] || [ "$nextjs_http_code" = "CONNECTION_ERROR" ]; then
  echo "⚠️  One or both backends are not running."
  echo "   Start them with:"
  echo "     backend:  cd backend && bin/rails s -p 3002"
  echo "     nextjs:   cd nextjs-backend && npm run dev"
elif [ "$rails_http_code" = "201" ] && [ "$nextjs_http_code" = "200" ]; then
  echo "✅ Both backends responded successfully."
  echo "   Note: Rails response includes extra fields (id, article, status, createdAt, updatedAt)."
else
  echo "⚠️  Status codes differ: Rails=$rails_http_code, Next.js=$nextjs_http_code"
fi

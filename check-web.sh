#!/bin/sh
# Health check script for BTC Tracker on Start9
# Queries the /api/health endpoint and exits 0 on success, 1 on failure.

RESULT=$(wget --quiet --timeout=5 -O - "http://127.0.0.1:3000/api/health" 2>/dev/null)

if echo "$RESULT" | grep -q '"status"'; then
    exit 0
else
    exit 1
fi

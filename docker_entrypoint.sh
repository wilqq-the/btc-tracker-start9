#!/bin/sh
set -e

echo "=== BTC Tracker - Start9 Entrypoint ==="

# -------------------------------------------------------
# DATABASE_URL
# -------------------------------------------------------
# Point to the persistent volume mounted at /app/data
export DATABASE_URL="${DATABASE_URL:-file:/app/data/bitcoin-tracker.db}"
echo "DATABASE_URL: $DATABASE_URL"

# -------------------------------------------------------
# NEXTAUTH_SECRET
# -------------------------------------------------------
# Generate once on first boot and persist to the data volume
# so it survives container restarts and upgrades.
SECRET_FILE="/app/data/.nextauth_secret"
if [ -z "$NEXTAUTH_SECRET" ]; then
    if [ -f "$SECRET_FILE" ]; then
        export NEXTAUTH_SECRET=$(cat "$SECRET_FILE")
        echo "NEXTAUTH_SECRET: loaded from persistent storage"
    else
        mkdir -p /app/data
        export NEXTAUTH_SECRET=$(openssl rand -hex 32 2>/dev/null || \
            head -c 64 /dev/urandom | base64 | tr -d '/+=\n' | head -c 64)
        echo "$NEXTAUTH_SECRET" > "$SECRET_FILE"
        chmod 600 "$SECRET_FILE"
        echo "NEXTAUTH_SECRET: generated and persisted"
    fi
fi

# -------------------------------------------------------
# NEXTAUTH_URL
# -------------------------------------------------------
# Start9 routes traffic via Tor (port 80 -> 3000) and LAN (443 -> 3000).
# Use TOR_ADDRESS if provided by Start9, otherwise fall back to localhost.
if [ -z "$NEXTAUTH_URL" ]; then
    if [ -n "$TOR_ADDRESS" ]; then
        export NEXTAUTH_URL="http://${TOR_ADDRESS}"
        echo "NEXTAUTH_URL: using Tor address"
    else
        export NEXTAUTH_URL="http://localhost:3000"
        echo "NEXTAUTH_URL: using localhost fallback"
    fi
fi
echo "NEXTAUTH_URL: $NEXTAUTH_URL"

# -------------------------------------------------------
# Start the application
# -------------------------------------------------------
echo "Handing off to application entrypoint..."
exec /app/scripts/docker-entrypoint.sh

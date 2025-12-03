#!/bin/sh
set -e

echo "Recreating SQLite database..."
node scripts/recreate_sqlite.js

echo "Starting API server (will seed after TypeORM sync)..."
exec node dist/index.js

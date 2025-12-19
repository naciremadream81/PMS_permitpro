#!/bin/bash

echo "🚀 Starting PermitPro Backend..."

# Wait for database to be ready
echo "⏳ Waiting for database to be ready..."
sleep 10

# Generate Prisma client first
echo "🔧 Generating Prisma client..."
bun run db:generate

# Run database migrations
echo "🗄️ Running database migrations..."
bun run db:migrate || {
    echo "❌ Migration failed, retrying in 5 seconds..."
    sleep 5
    bun run db:migrate
}

echo "✅ Database migrations completed!"

# Start the application
echo "🚀 Starting backend server..."
exec bun run start

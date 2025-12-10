#!/bin/bash

# Deploy Local Native Script
# Automates the build and run process for the AI Doctor Finder application without Docker.

set -e

echo "🚀 Starting Local Native Deployment..."

# Check requirements
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js 18+."
    exit 1
fi

echo "✅ Node.js found: $(node -v)"

# --- Backend Setup ---
echo "\n📦 Setting up Backend..."
cd "backend/backend"

if [ ! -f .env ]; then
    echo "⚠️  No .env file found in backend. Creating default from README..."
    cat > .env << EOL
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=your_password
DB_DATABASE=doctor_finder
JWT_SECRET=dev-secret-key-123
JWT_EXPIRATION=7d
PORT=3001
NODE_ENV=production
EOL
    echo "ℹ️  Created default .env"
fi

echo "⬇️  Installing Backend Dependencies..."
npm install --silent

echo "🔨 Building Backend..."
npm run build

echo "▶️  Starting Backend (Background)..."
# Start in background and save PID
nohup npm run start:prod > backend.log 2>&1 &
BACKEND_PID=$!
echo "✓ Backend running on PID $BACKEND_PID (Port 3001)"

# Wait for backend to be somewhat ready
sleep 5

cd ../..

# --- Frontend Setup ---
echo "\n🎨 Setting up Frontend..."
cd "frontend/doctor-finder-app"

echo "⬇️  Installing Frontend Dependencies..."
npm install --silent

echo "🔨 Building Frontend..."
npm run build

echo "▶️  Starting Frontend..."
echo "✅ Deployment Complete! App running at http://localhost:3000"
echo "ℹ️  Press Ctrl+C to stop the Frontend (Backend will remain running, kill with 'kill $BACKEND_PID')"

npm run start

# Cleanup handler (optional, but good for scripts)
# trap "kill $BACKEND_PID" EXIT

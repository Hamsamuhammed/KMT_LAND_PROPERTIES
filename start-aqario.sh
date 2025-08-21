#!/usr/bin/env bash

echo "🚀 Starting Aqario Real Estate Application..."

# Check if ports are available
echo "📡 Checking ports..."
if lsof -Pi :4000 -sTCP:LISTEN -t >/dev/null ; then
    echo "⚠️  Port 4000 is already in use"
else
    echo "✅ Port 4000 is available"
fi

if lsof -Pi :3000 -sTCP:LISTEN -t >/dev/null ; then
    echo "⚠️  Port 3000 is already in use"
else
    echo "✅ Port 3000 is available"
fi

echo ""
echo "🔧 Starting API service..."
cd services/api
npm run dev &
API_PID=$!

echo "🌐 Starting Web service..."
cd ../../apps/web
npm run dev &
WEB_PID=$!

echo ""
echo "⏳ Waiting for services to start..."
sleep 5

echo ""
echo "🔍 Testing services..."

# Test API
if curl -s http://localhost:4000/api/health >/dev/null; then
    echo "✅ API is running at http://localhost:4000/api/health"
else
    echo "❌ API failed to start"
fi

# Test Web
if curl -s http://localhost:3000 >/dev/null; then
    echo "✅ Web is running at http://localhost:3000"
else
    echo "❌ Web failed to start"
fi

echo ""
echo "🎯 Services started!"
echo "   API:  http://localhost:4000/api"
echo "   Web:  http://localhost:3000"
echo ""
echo "Press Ctrl+C to stop all services"

# Wait for user to stop
trap "echo '🛑 Stopping services...'; kill $API_PID $WEB_PID 2>/dev/null; exit" INT
wait
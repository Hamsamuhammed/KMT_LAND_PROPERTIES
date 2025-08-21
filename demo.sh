#!/usr/bin/env bash

echo "🏠 Aqario Real Estate Platform Demo"
echo "=================================="
echo ""

# Check if services are running
echo "🔍 Checking service status..."

# Test API
if curl -s http://localhost:4000/api/health >/dev/null; then
    echo "✅ API is running at http://localhost:4000/api/health"
else
    echo "❌ API is not running"
    echo "   Start it with: cd services/api && npm run dev"
    exit 1
fi

# Test Web
if curl -s http://localhost:3000 >/dev/null; then
    echo "✅ Web is running at http://localhost:3000"
else
    echo "❌ Web is not running"
    echo "   Start it with: cd apps/web && npm run dev"
    exit 1
fi

echo ""
echo "🎯 Demo Features:"
echo "================="

echo ""
echo "1️⃣  API Endpoints:"
echo "   • Health check: http://localhost:4000/api/health"
echo "   • Properties: http://localhost:4000/api/properties"
echo "   • Property details: http://localhost:4000/api/properties/p1"

echo ""
echo "2️⃣  Web Application:"
echo "   • Home page: http://localhost:3000"
echo "   • Properties listing: http://localhost:3000/properties"
echo "   • Property details: http://localhost:3000/properties/p1"

echo ""
echo "3️⃣  Sample Data:"
echo "   • Apartment in New Cairo (EGP 3,500,000)"
echo "   • Villa in 6th of October (EGP 65,000/month)"
echo "   • Office in Maadi (EGP 25,000/month)"

echo ""
echo "4️⃣  Features:"
echo "   • Arabic RTL layout support"
echo "   • Property search and filtering"
echo "   • Lead capture forms"
echo "   • Responsive design"

echo ""
echo "🚀 Try it out:"
echo "   Open http://localhost:3000 in your browser"
echo "   Navigate to /properties to see the listing"
echo "   Use the search filters to find properties"
echo "   Click on a property to see details and submit leads"

echo ""
echo "📱 Mobile Friendly:"
echo "   The application is fully responsive and works on mobile devices"

echo ""
echo "🔧 Development:"
echo "   • API logs: Check the terminal running the API service"
echo "   • Web logs: Check the terminal running the web service"
echo "   • Stop services: Press Ctrl+C in each terminal"

echo ""
echo "🎉 Enjoy exploring Aqario!"
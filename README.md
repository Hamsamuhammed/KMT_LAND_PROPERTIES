# 🏠 Aqario - Smart Real Estate Platform

Aqario is a modern, full-stack real estate application built with Express.js, Next.js, and TypeScript. It features Arabic language support with RTL layout, comprehensive property management, and lead capture capabilities.

## ✨ Features

- **🏢 Property Management**: List, search, and filter properties
- **🌍 Arabic RTL Support**: Full Arabic language support with right-to-left layout
- **🔒 Security**: Rate limiting, CORS, Helmet security headers
- **📱 Responsive Design**: Modern UI built with Tailwind CSS
- **⚡ Fast Development**: Hot reload with TypeScript support
- **🐳 Docker Ready**: Infrastructure setup for containerized deployment

## 🏗️ Architecture

```
aqario/
├── services/api/          # Express.js API with TypeScript
│   ├── src/
│   │   ├── server/        # Express server & routes
│   │   ├── services/      # Business logic
│   │   └── shared/        # Types & schemas
│   └── data/              # Sample property data
├── apps/web/              # Next.js 14 web application
│   ├── src/
│   │   ├── app/           # App Router pages
│   │   ├── components/    # Reusable UI components
│   │   └── lib/           # Utility functions
│   └── public/            # Static assets
└── infrastructure/        # Docker & deployment configs
```

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ 
- npm 9+

### Installation

1. **Clone and setup**:
   ```bash
   # Run the setup script
   ./setup-aqario.sh
   ```

2. **Install dependencies**:
   ```bash
   cd services/api && npm install
   cd ../../apps/web && npm install
   ```

3. **Start the application**:
   ```bash
   # Use the startup script
   ./start-aqario.sh
   
   # Or start manually:
   # Terminal 1: API
   cd services/api && npm run dev
   
   # Terminal 2: Web
   cd apps/web && npm run dev
   ```

### Access Points

- **🌐 Web Application**: http://localhost:3000
- **🔌 API Endpoints**: http://localhost:4000/api
- **📊 API Health**: http://localhost:4000/api/health

## 📋 API Endpoints

### Properties
- `GET /api/properties` - List all properties with filtering
- `GET /api/properties/:id` - Get property details
- `POST /api/integrations/lead` - Submit lead information

### Query Parameters
- `q` - Search query (title, location, description)
- `type` - Property type (apartment, villa, office, land)
- `status` - Property status (sale, rent)
- `minPrice` - Minimum price filter
- `maxPrice` - Maximum price filter

## 🎨 Web Application

### Pages
- **Home** (`/`) - Featured properties showcase
- **Properties** (`/properties`) - Property listing with filters
- **Property Details** (`/properties/[id]`) - Individual property view with lead form

### Features
- **Arabic RTL Layout**: Full right-to-left support
- **Responsive Design**: Mobile-first approach
- **Search & Filter**: Advanced property filtering
- **Lead Capture**: Contact forms for property inquiries

## 🛠️ Development

### API Development
```bash
cd services/api
npm run dev          # Start development server
npm run build        # Build for production
npm run check        # TypeScript check
```

### Web Development
```bash
cd apps/web
npm run dev          # Start development server
npm run build        # Build for production
npm run start        # Start production server
```

### Environment Variables

**API** (`.env`):
```env
PORT=4000
CORS_ORIGIN=http://localhost:3000
RATE_WINDOW_MS=60000
RATE_MAX=300
```

**Web** (`.env.local`):
```env
NEXT_PUBLIC_API_URL=http://localhost:4000/api
SITE_URL=http://localhost:3000
```

## 🐳 Docker Deployment

```bash
cd infrastructure/docker
docker-compose up -d
```

This will start:
- **API**: Port 4000
- **Web**: Port 3000  
- **Nginx**: Port 80 (reverse proxy)

## 🔧 Customization

### Adding New Properties
Edit `services/api/data/properties.json` to add new properties:

```json
{
  "id": "p4",
  "title": "New Property",
  "location": "Location",
  "type": "apartment",
  "status": "sale",
  "price": 500000,
  "images": [],
  "description": "Property description"
}
```

### Styling
- **Tailwind CSS**: Edit `apps/web/tailwind.config.js`
- **Global Styles**: Modify `apps/web/src/app/globals.css`
- **Components**: Update UI components in `apps/web/src/components/ui/`

## 🚨 Troubleshooting

### Common Issues

1. **Port conflicts**: Ensure ports 3000 and 4000 are available
2. **Build errors**: Check TypeScript compilation with `npm run check`
3. **Import errors**: Verify path aliases in `tsconfig.json`

### Logs
- **API logs**: Check terminal running the API service
- **Web logs**: Check terminal running the web service
- **Build logs**: Run `npm run build` to see compilation issues

## 📚 Tech Stack

- **Backend**: Express.js, TypeScript, Zod validation
- **Frontend**: Next.js 14, React 18, Tailwind CSS
- **Database**: JSON file storage (easily replaceable with PostgreSQL/MongoDB)
- **Security**: Helmet, CORS, Rate limiting
- **Development**: Hot reload, TypeScript compilation

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ for the real estate industry**


#!/usr/bin/env bash
set -euo pipefail

# Helper functions
say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err(){ printf "\033[1;31m[x]\033[0m %s\n" "$*" >&2; }

# Create directories
say "Creating project structure..."
mkdir -p services/api/src/{server,services,shared}
mkdir -p services/api/data
mkdir -p apps/web/src/app
mkdir -p apps/web/src/components/ui
mkdir -p apps/web/src/lib
mkdir -p infrastructure/docker/nginx
mkdir -p scripts logs tmp public

# Create .gitignore
say "Creating .gitignore..."
cat > .gitignore << 'EOF'
node_modules/
.next/
dist/
.env
logs/
tmp/
EOF

# Create API package.json
say "Creating API package.json..."
cat > services/api/package.json << 'EOF'
{
  "name": "aqario-api",
  "version": "1.0.0",
  "type": "module",
  "private": true,
  "scripts": {
    "dev": "tsx watch src/server/index.ts",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/server/index.js"
  },
  "dependencies": {
    "compression": "^1.7.4",
    "cors": "^2.8.5",
    "dotenv": "^16.4.5",
    "express": "^4.19.2",
    "express-rate-limit": "^7.2.0",
    "helmet": "^7.1.0",
    "zod": "^3.23.8"
  },
  "devDependencies": {
    "tsx": "^4.16.2",
    "typescript": "^5.5.4"
  }
}
EOF

# Create Web package.json
say "Creating Web package.json..."
cat > apps/web/package.json << 'EOF'
{
  "name": "aqario-web",
  "private": true,
  "version": "1.0.0",
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "start": "next start -p 3000"
  },
  "dependencies": {
    "next": "14.2.5",
    "react": "18.3.1",
    "react-dom": "18.3.1"
  },
  "devDependencies": {
    "@types/node": "^20.14.9",
    "@types/react": "^18.3.3",
    "@types/react-dom": "^18.3.0",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.4.41",
    "tailwindcss": "^3.4.10",
    "typescript": "^5.5.4"
  }
}
EOF

say "Basic structure created successfully!"
say "You can now run: cd services/api && npm install"
say "And: cd apps/web && npm install"
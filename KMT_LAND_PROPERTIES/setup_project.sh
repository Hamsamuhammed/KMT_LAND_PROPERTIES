#!/bin/bash

# Advanced Project Setup Script v3.0

# Comprehensive Logging and Error Handling
_log() {
    local level=$1
    local message=$2
    local color='\033[0m'
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    case $level in
        "INFO")    color='\033[0;32m' ;;  # Green
        "WARNING") color='\033[1;33m' ;;  # Yellow
        "ERROR")   color='\033[0;31m' ;;  # Red
        "DEBUG")   color='\033[0;34m' ;;  # Blue
    esac

    # Console Output
    echo -e "${color}[${level}] ${message}\033[0m"
    
    # Log to File
    echo "[${timestamp}] [${level}] ${message}" >> project_setup.log
}

# Advanced Dependency Checker
_check_dependencies() {
    local dependencies=(
        "python3:Python Interpreter:3.8"
        "pip3:Python Package Manager"
        "node:Node.js Runtime:16.0.0"
        "npm:Node Package Manager"
        "docker:Containerization Platform"
        "git:Version Control System"
    )

    _log "INFO" "🔍 Checking System Dependencies..."

    for dep in "${dependencies[@]}"; do
        IFS=':' read -r cmd description min_version <<< "$dep"
        
        if ! command -v "$cmd" &> /dev/null; then
            _log "ERROR" "❌ Missing Dependency: ${description}"
            return 1
        fi

        # Version Check (if minimum version specified)
        if [[ -n "$min_version" ]]; then
            current_version=$(${cmd} --version 2>&1 | grep -oP '(\d+\.)?(\d+\.)?(\*|\d+)')
            if [[ "$(printf '%s\n' "$min_version" "$current_version" | sort -V | head -n1)" != "$min_version" ]]; then
                _log "WARNING" "⚠️ ${description} version too low. Minimum: ${min_version}, Current: ${current_version}"
            fi
        fi
    done

    _log "INFO" "✅ All Dependencies Checked Successfully"
}

# Generate Comprehensive Configuration Files
_generate_config_files() {
    _log "INFO" "🛠 Generating Configuration Files..."

    # Python Environment Configuration
    cat > src/backend/.env << EOL
# Backend Environment Configuration
DEBUG=True
SECRET_KEY=$(openssl rand -hex 32)
DATABASE_URL=postgresql://user:password@localhost/kmtland
CORS_ORIGINS=["http://localhost:3000", "https://kmtland.com"]
JWT_SECRET=$(openssl rand -hex 32)
EOL

    # Next.js Configuration
    cat > src/frontend/next.config.js << EOL
/** @type {import('next').NextConfig} */
const nextConfig = {
    reactStrictMode: true,
    env: {
        API_URL: process.env.API_URL || 'http://localhost:8000',
        ANALYTICS_ID: process.env.ANALYTICS_ID
    },
    async rewrites() {
        return [
            {
                source: '/api/:path*',
                destination: 'http://localhost:8000/:path*'
            }
        ]
    }
}

module.exports = nextConfig
EOL

    # Docker Compose for Multi-Container Setup
    cat > docker-compose.yml << EOL
version: '3.8'
services:
  backend:
    build: ./src/backend
    ports:
      - "8000:8000"
    environment:
      - DATABASE_URL=postgresql://user:password@db/kmtland
    depends_on:
      - db

  frontend:
    build: ./src/frontend
    ports:
      - "3000:3000"
    depends_on:
      - backend

  db:
    image: postgres:13
    environment:
      POSTGRES_DB: kmtland
      POSTGRES_PASSWORD: secure_password
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
EOL

    _log "INFO" "✅ Configuration Files Generated"
}

# Advanced Dependency Management
_setup_dependencies() {
    _log "INFO" "🔗 Setting Up Project Dependencies..."

    # Python Virtual Environment
    python3 -m venv src/backend/venv
    source src/backend/venv/bin/activate
    pip install -r requirements.txt
    pip freeze > requirements.lock
    deactivate

    # Node.js Dependencies
    cd src/frontend
    npm init -y
    npm install \
        next react react-dom typescript \
        @types/react tailwindcss \
        axios zustand \
        @heroicons/react
    npm run build
    cd ../..

    _log "INFO" "✅ Dependencies Installed Successfully"
}

# Security Hardening
_security_hardening() {
    _log "INFO" "🔒 Applying Security Hardening..."

    # Advanced .gitignore
    cat > .gitignore << EOL
# Python
__pycache__/
*.py[cod]
venv/
*.env
*.log

# Node.js
node_modules/
.next/
out/
build/

# IDE
.vscode/
.idea/

# OS
.DS_Store
Thumbs.db

# Sensitive
*.key
*.pem
EOL

    # Basic Security Scan
    if command -v bandit &> /dev/null; then
        bandit -r src/backend -f custom
    fi

    _log "INFO" "✅ Security Hardening Complete"
}

# Main Orchestration Function
_main() {
    clear
    _log "INFO" "🚀 KMT Land Properties - Advanced Project Setup"

    # Execution Pipeline
    _check_dependencies
    _generate_config_files
    _setup_dependencies
    _security_hardening

    _log "INFO" "🎉 Project Setup Completed Successfully!"
}

# Execute Main Function
_main "$@"

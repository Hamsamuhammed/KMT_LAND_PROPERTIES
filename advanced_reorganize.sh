#!/bin/bash

# Advanced Project Reorganization Script v2.0

# Color Codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Global Variables
PROJECT_NAME="KMT_LAND_PROPERTIES"
BASE_DIR=$(pwd)
LOG_FILE="${BASE_DIR}/reorganization_log_$(date +%Y%m%d_%H%M%S).log"
ERROR_LOG_FILE="${BASE_DIR}/reorganization_errors_$(date +%Y%m%d_%H%M%S).log"

# Advanced Logging Function
_log() {
    local level=$1
    local message=$2
    local color=$NC
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    case $level in
        "INFO")    color=$GREEN ;;
        "WARNING") color=$YELLOW ;;
        "ERROR")   color=$RED ;;
        "DEBUG")   color=$BLUE ;;
    esac

    # Console Output
    echo -e "${color}[${level}] ${message}${NC}"

    # Log to File
    echo "[${timestamp}] [${level}] ${message}" >> "$LOG_FILE"

    # Error Logging
    if [[ $level == "ERROR" ]]; then
        echo "[${timestamp}] [${level}] ${message}" >> "$ERROR_LOG_FILE"
    fi
}

# Advanced Dependency Checker
_check_dependencies() {
    local critical_deps=(
        "python3:Python interpreter"
        "pip3:Python package manager"
        "node:Node.js runtime"
        "npm:Node package manager"
        "git:Version control system"
        "docker:Containerization platform"
    )

    _log "INFO" "🔍 Checking system dependencies..."
    
    for dep in "${critical_deps[@]}"; do
        IFS=':' read -r cmd description <<< "$dep"
        if ! command -v "$cmd" &> /dev/null; then
            _log "ERROR" "❌ Missing dependency: ${description} (${cmd})"
            return 1
        fi
    done

    _log "INFO" "✅ All critical dependencies are available"
}

# Advanced Project Structure Generator
_generate_project_structure() {
    _log "INFO" "🏗️ Generating advanced project structure..."

    # Comprehensive Project Structure
    local structure=(
        # Backend Layers
        "src/backend/core"
        "src/backend/services"
        "src/backend/domain"
        "src/backend/infrastructure"
        "src/backend/presentation"
        "src/backend/application"
        
        # Frontend Layers
        "src/frontend/components/atoms"
        "src/frontend/components/molecules"
        "src/frontend/components/organisms"
        "src/frontend/contexts"
        "src/frontend/hooks"
        "src/frontend/services"
        "src/frontend/utils"
        
        # Shared Components
        "src/shared/types"
        "src/shared/interfaces"
        "src/shared/constants"
        
        # DevOps & CI/CD
        "devops/ci"
        "devops/cd"
        "devops/monitoring"
        
        # Documentation
        "docs/api"
        "docs/architecture"
        "docs/guides"
        
        # Testing
        "tests/unit"
        "tests/integration"
        "tests/e2e"
        
        # Scripts
        "scripts/deployment"
        "scripts/maintenance"
        "scripts/database"
    )

    # Create Structure
    for dir in "${structure[@]}"; do
        mkdir -p "$dir"
        _log "DEBUG" "Created directory: ${dir}"
    done

    _log "INFO" "✅ Advanced project structure generated"
}

# Intelligent File Migration
_migrate_files() {
    _log "INFO" "📦 Initiating intelligent file migration..."

    # Migration Rules
    local migration_rules=(
        "backend/app/models:src/backend/domain/models"
        "backend/app/routers:src/backend/presentation/routes"
        "backend/app/services:src/backend/services"
        "frontend/src/components:src/frontend/components"
        "scripts:src/scripts"
    )

    for rule in "${migration_rules[@]}"; do
        IFS=':' read -r source dest <<< "$rule"
        
        if [[ -d "$source" ]]; then
            cp -R "$source"/* "$dest"/ 2>/dev/null
            _log "INFO" "Migrated ${source} → ${dest}"
        else
            _log "WARNING" "Source not found: ${source}"
        fi
    done

    _log "INFO" "✅ File migration completed"
}

# Advanced Dependency Management
_manage_dependencies() {
    _log "INFO" "🔗 Managing project dependencies..."

    # Python Virtual Environment
    python3 -m venv src/backend/venv
    source src/backend/venv/bin/activate
    pip install -r backend/requirements.txt
    pip freeze > src/backend/requirements.lock
    deactivate

    # Node.js Dependencies
    cd src/frontend
    npm init -y
    npm install \
        react react-dom next typescript \
        @types/react @types/node \
        tailwindcss postcss autoprefixer
    npm dedupe
    cd ../..

    _log "INFO" "✅ Dependencies managed successfully"
}

# Security Hardening
_security_hardening() {
    _log "INFO" "🔒 Applying security hardening..."

    # Create .gitignore
    cat > .gitignore << EOL
# Python
__pycache__/
*.py[cod]
*.pyo
*.pyd
venv/
*.venv
.env

# Node
node_modules/
.next/
out/
build/

# Logs
*.log
npm-debug.log*
yarn-debug.log*

# Sensitive
*.key
*.pem
.env.local
.env.development.local
.env.test.local
.env.production.local

# OS
.DS_Store
Thumbs.db
EOL

    # Basic Security Scan
    if command -v bandit &> /dev/null; then
        bandit -r src/backend -f custom
    fi

    _log "INFO" "✅ Security hardening applied"
}

# Docker Support
_docker_support() {
    _log "INFO" "🐳 Setting up Docker support..."

    # Backend Dockerfile
    cat > src/backend/Dockerfile << EOL
FROM python:3.10-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
EOL

    # Frontend Dockerfile
    cat > src/frontend/Dockerfile << EOL
FROM node:16-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 3000
CMD ["npm", "run", "dev"]
EOL

    _log "INFO" "✅ Docker support configured"
}

# Main Orchestration Function
_main() {
    clear
    _log "INFO" "🚀 Starting Advanced Project Reorganization"

    # Execution Pipeline
    _check_dependencies
    _generate_project_structure
    _migrate_files
    _manage_dependencies
    _security_hardening
    _docker_support

    _log "INFO" "🎉 Project Reorganization Complete!"
}

# Execute Main Function
_main "$@"

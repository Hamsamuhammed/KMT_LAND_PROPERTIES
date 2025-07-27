#!/bin/bash
git pull origin main
source venv/bin/activate
pip install -r requirements.txt
alembic upgrade head
systemctl restart uvicorn
echo "Auto Deploy Finished!"

#!/bin/bash
source venv/bin/activate
alembic upgrade head  # تحديث قاعدة البيانات (لو فيها تغييرات)
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

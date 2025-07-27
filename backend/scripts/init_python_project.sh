#!/bin/bash

# إعداد المتغيرات الأساسية (غيري البيانات حسب مشروعك)
PROJECT_NAME="kmt_land_properties"
AUTHOR_NAME="همسة مجدي"
AUTHOR_EMAIL="your@email.com"
DESCRIPTION="منصة عقارية ذكية متكاملة (KMT Land Properties)"
LICENSE_TYPE="BSD-3-Clause"

# إنشاء مجلد المشروع
mkdir -p $PROJECT_NAME/{app,scripts,tests,docs,logs,static,templates}
cd $PROJECT_NAME

# إنشاء ملف pyproject.toml تلقائي
cat > pyproject.toml <<EOF
[build-system]
requires = ["setuptools>=77.0.0"]
build-backend = "setuptools.build_meta"

[project]
name = "$PROJECT_NAME"
version = "1.0.0"
description = "$DESCRIPTION"
authors = [
    { name = "$AUTHOR_NAME", email = "$AUTHOR_EMAIL" }
]
maintainers = [
    { name = "$AUTHOR_NAME", email = "$AUTHOR_EMAIL" }
]
license = { text = "$LICENSE_TYPE" }
readme = "README.md"
requires-python = ">=3.10"

dependencies = [
    "fastapi==0.110.0",
    "uvicorn==0.29.0",
    "sqlalchemy==2.0.30",
    "alembic==1.13.1",
    "pydantic==2.7.1",
    "python-multipart==0.0.9",
    "requests==2.31.0",
    "psutil==7.0.0",
]

classifiers = [
    "Development Status :: 4 - Beta",
    "Intended Audience :: Developers",
    "Programming Language :: Python :: 3",
    "Programming Language :: Python :: 3.10"
]
EOF

# ملفات أساسية
echo "# $PROJECT_NAME" > README.md
echo "$DESCRIPTION" >> README.md
touch LICENSE
touch logs/app.log
echo 'print("KMT Land Properties API")' > app/main.py

echo "🎉 تم إنشاء مشروع بايثون كامل تلقائيًا في مجلد $PROJECT_NAME"

# طباعة الهيكل النهائي
echo -e "\n--- هيكل المشروع ---"
tree .

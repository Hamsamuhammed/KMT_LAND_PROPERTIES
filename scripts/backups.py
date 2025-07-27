# scripts/auto_update.py
import os

os.system("git pull && pip install -r requirements.txt")
print("Auto-updated codebase!")

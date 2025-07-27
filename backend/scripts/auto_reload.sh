#!/bin/bash
while true; do
  inotifywait -e modify,create,delete,move ./app
  pkill -f "uvicorn"
  uvicorn app.main:app --reload &
done

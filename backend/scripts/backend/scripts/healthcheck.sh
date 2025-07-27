#!/usr/bin/env bash
URL="http://localhost:8000"
CODE=$(curl -s -o /dev/null -w "%{http_code}" $URL)
if [ "$CODE" == "200" ]; then
    echo "Server Healthy"
else
    echo "Server Down"
fi

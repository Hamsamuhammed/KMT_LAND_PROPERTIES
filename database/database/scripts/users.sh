#!/bin/bash
psql $DATABASE_URL <<EOF
-- CREATE ROLE readonly LOGIN PASSWORD 'readonlypass';
-- GRANT CONNECT ON DATABASE kmt TO readonly;
-- GRANT USAGE ON SCHEMA public TO readonly;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly;
EOF

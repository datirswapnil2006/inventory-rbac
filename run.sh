#!/usr/bin/env bash
set -euo pipefail

echo "[1/2] Provisioning roles, inventory tables, and grants..."
sudo -u postgres psql -v ON_ERROR_STOP=1 -f ./setup.sql

echo "[2/2] Running RBAC verification tests..."
sudo -u postgres psql -v ON_ERROR_STOP=1 -f ./test_access.sql

echo "All role and access control checks passed."

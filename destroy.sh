#!/bin/bash
set -e

echo "====================================="
echo "Redmine Infrastructure Destruction"
echo "====================================="
echo ""

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo -e "${RED}WARNING: This will destroy all infrastructure resources!${NC}"
echo "This includes:"
echo "  - Web servers (VMs)"
echo "  - Load Balancer"
echo "  - PostgreSQL database (and all data)"
echo "  - Network resources"
echo ""
read -p "Are you sure you want to continue? Type 'yes' to confirm: " confirm

if [ "$confirm" != "yes" ]; then
    echo "Destruction cancelled"
    exit 0
fi

echo ""
echo -e "${YELLOW}Destroying infrastructure...${NC}"
cd terraform

terraform destroy

cd ..

echo ""
echo -e "${GREEN}Infrastructure destroyed successfully${NC}"
echo ""
echo "To clean up local files:"
echo "  rm outputs.json"
echo "  rm ansible/inventory/hosts.yml"
echo "  rm -rf terraform/.terraform"
echo ""

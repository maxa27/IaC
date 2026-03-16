#!/bin/bash
set -e

echo "==================================="
echo "Redmine Infrastructure Deployment"
echo "==================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if required tools are installed
command -v terraform >/dev/null 2>&1 || { echo -e "${RED}Error: terraform is not installed${NC}" >&2; exit 1; }
command -v ansible >/dev/null 2>&1 || { echo -e "${RED}Error: ansible is not installed${NC}" >&2; exit 1; }

echo -e "${GREEN}Step 1: Deploying infrastructure with Terraform${NC}"
cd terraform

# Check if terraform.tfvars exists
if [ ! -f terraform.tfvars ]; then
    echo -e "${YELLOW}Warning: terraform.tfvars not found${NC}"
    echo "Please copy terraform.tfvars.example to terraform.tfvars and fill in your values"
    exit 1
fi

# Initialize Terraform
echo "Initializing Terraform..."
terraform init

# Plan
echo "Creating Terraform plan..."
terraform plan -out=tfplan

# Ask for confirmation
echo ""
read -p "Do you want to apply this plan? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    echo "Deployment cancelled"
    exit 0
fi

# Apply
echo "Applying Terraform configuration..."
terraform apply tfplan

# Get outputs
echo "Saving Terraform outputs..."
terraform output -json > ../outputs.json

echo -e "${GREEN}Infrastructure deployed successfully!${NC}"
echo ""

# Extract IPs for Ansible
WEB_IPS=$(terraform output -json | jq -r '.web_servers.value | to_entries[] | .value.external_ip')
DB_HOST=$(terraform output -json | jq -r '.database_host.value')

echo "Web servers deployed at:"
echo "$WEB_IPS"
echo ""
echo "Database host: $DB_HOST"
echo ""

cd ..

echo -e "${GREEN}Step 2: Configuring servers with Ansible${NC}"
cd ansible

# Check if inventory exists
if [ ! -f inventory/hosts.yml ]; then
    echo -e "${YELLOW}Warning: inventory/hosts.yml not found${NC}"
    echo "Please create it based on inventory/hosts.yml.example with the IPs shown above"
    echo ""
    echo "After creating the inventory file, run:"
    echo "  cd ansible"
    echo "  ansible-playbook playbooks/site.yml"
    exit 1
fi

# Test connectivity
echo "Testing SSH connectivity..."
if ansible webservers -m ping; then
    echo -e "${GREEN}SSH connectivity OK${NC}"
else
    echo -e "${RED}Cannot connect to servers${NC}"
    exit 1
fi

# Run playbooks
echo "Running Ansible playbooks..."
ansible-playbook playbooks/site.yml

cd ..

echo ""
echo -e "${GREEN}==================================="
echo "Deployment completed successfully!"
echo "===================================${NC}"
echo ""
echo "Load Balancer IP: $(cd terraform && terraform output -raw load_balancer_ip)"
echo ""
echo "Access Redmine at: http://$(cd terraform && terraform output -raw load_balancer_ip)"
echo ""
echo "Default credentials:"
echo "  Username: admin"
echo "  Password: admin"
echo ""

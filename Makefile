.PHONY: help init plan apply deploy destroy clean ansible-ping ansible-deploy

help:
	@echo "Available commands:"
	@echo "  make init          - Initialize Terraform"
	@echo "  make plan          - Run Terraform plan"
	@echo "  make apply         - Apply Terraform configuration"
	@echo "  make deploy        - Full deployment (Terraform + Ansible)"
	@echo "  make ansible-ping  - Test Ansible connectivity"
	@echo "  make ansible-deploy - Deploy application with Ansible"
	@echo "  make destroy       - Destroy all infrastructure"
	@echo "  make clean         - Clean temporary files"

init:
	cd terraform && terraform init

plan:
	cd terraform && terraform plan

apply:
	cd terraform && terraform apply
	cd terraform && terraform output -json > ../outputs.json

deploy:
	./deploy.sh

ansible-ping:
	cd ansible && ansible webservers -m ping

ansible-deploy:
	cd ansible && ansible-playbook playbooks/site.yml

destroy:
	./destroy.sh

clean:
	rm -f outputs.json
	rm -f terraform/tfplan
	rm -f terraform/.terraform.lock.hcl
	rm -rf terraform/.terraform
	find . -name "*.retry" -delete
	find . -name "*.log" -delete

SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

.PHONY: init fmt validate plan-dev apply-dev output-dev destroy-dev plan-staging plan-prod \
        state-dev show-dev state-after-destroy env-info evidence lint

init:
	terraform init 2>&1 | tee -a evidence/init.txt

fmt:
	terraform fmt -check -recursive 2>&1 | tee -a evidence/fmt.txt
	terraform fmt -recursive 2>&1 | tee -a evidence/fmt.txt
	

validate:
	terraform validate -no-color 2>&1 | tee -a evidence/validate.txt

plan-dev:
	terraform plan -no-color -var-file=envs/dev.tfvars -out=dev.tfplan 2>&1 | tee -a evidence/plan-dev.txt

apply-dev:
	terraform apply -no-color dev.tfplan 2>&1 | tee -a evidence/apply-dev.txt

output-dev:
	terraform output -no-color 2>&1 | tee -a evidence/output-dev.txt

state-dev:
	terraform state list 2>&1 | tee -a evidence/state-list-dev.txt

show-dev:
	terraform show -no-color 2>&1 | tee -a evidence/show-dev.txt

destroy-dev:
	terraform destroy -no-color -auto-approve -var-file=envs/dev.tfvars 2>&1 | tee -a evidence/destroy-dev.txt

state-after-destroy:
	terraform state list 2>&1 | tee -a evidence/state-list-after-destroy.txt

plan-staging:
	terraform plan -no-color -var-file=envs/staging.tfvars 2>&1 | tee -a evidence/plan-staging.txt

plan-prod:
	terraform plan -no-color -var-file=envs/prod.tfvars 2>&1 | tee -a evidence/plan-prod.txt

env-info:
	terraform version 2>&1 | tee -a evidence/00-terraform-version.txt
	aws sts get-caller-identity 2>&1 | tee -a evidence/00-aws-identity.txt

lint:
	tflint --init 2>&1 | tee -a evidence/tflint.txt
	tflint 2>&1 | tee -a evidence/tflint.txt
	pre-commit run --all-files 2>&1 | tee -a evidence/pre-commit.txt

# Full evidence run in the required order (errors are appended to the same files)
evidence: env-info init fmt validate plan-dev apply-dev output-dev state-dev show-dev destroy-dev state-after-destroy plan-staging plan-prod

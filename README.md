# Terraform Assignment: Flat-File Multi-Environment AWS Infrastructure

**Repository:** https://github.com/Rashedul023/30251-terraform-assignment
**Name:** Md. Rashedul Islam (Employee ID 30251) | **Company:** BJIT | **Project:** `tfassign`

---

## Contents

1. [Project Purpose](#1-project-purpose)
2. [Architecture Overview](#2-architecture-overview)
3. [Folder Structure](#3-folder-structure)
4. [AWS Services Used](#4-aws-services-used)
5. [Cost Estimate and Cost Safety Rules](#5-cost-estimate-and-cost-safety-rules)
6. [How to Run Dev](#6-how-to-run-dev)
7. [How to Plan Staging and Prod](#7-how-to-plan-staging-and-prod)
8. [How to Destroy Dev Resources](#8-how-to-destroy-dev-resources)
9. [Terraform Features Demonstrated](#9-terraform-features-demonstrated)
10. [Known Limitations](#10-known-limitations)
11. [Errors Faced and Fixes](#11-errors-faced-and-fixes)
12. [Evidence](#12-evidence)
13. [Evaluation Rubric: Points and Proof](#13-evaluation-rubric-points-and-proof)
14. [Bonus Items: Proof](#14-bonus-items-proof)

---

## 1. Project Purpose

This project is one reusable Terraform codebase that builds a small AWS stack for **dev**, **staging** and **prod**.

- The same root code is used for all environments. Only the `.tfvars` file changes.
- No modules are used. Code is split by responsibility into flat files (`s3.tf`, `iam.tf`, ...).
- All names are computed in `locals`, never hardcoded.
- Only **dev** is applied (then destroyed). Staging and prod are **plan-only**.

| Setting | dev | staging | prod |
|---|---|---|---|
| S3 versioning | off | on | on |
| DynamoDB, IAM, SSM, CloudWatch | on | on | on |
| EC2 test instance | off | off | off (blocked by validation) |
| `prevent_destroy` | false | false | **true** |
| Lifecycle expiration (days) | 7 | 30 | 90 |
| Log retention (days) | 7 | 14 | 30 |
| Extra tags | - | - | `Environment`, `DataClass` |

---

## 2. Architecture Overview

![Architecture](docs/Project_architercure.png)

Resource names follow this pattern (built in [locals.tf:13](locals.tf#L13)):

`<company>-<employee_id>-<project>-<env-short>-<resource>-<region-short>`

Example (dev): `bjit-30251-tfassign-dev-app-bucket-apse2`
More detail: [docs/architecture.md](docs/architecture.md)

---

## 3. Folder Structure

![Folder structure](evidence/folder-structure.png)

There is no `modules/` directory. All `.tf` files are in the repository root. Environment values are in `envs/`, documents in `docs/`, and proof of every command in `evidence/`.

---

## 4. AWS Services Used

| Service | File | Purpose |
|---|---|---|
| S3 bucket | [s3.tf](s3.tf) | Artifact/config bucket with public access block, versioning, lifecycle |
| DynamoDB | [dynamodb.tf](dynamodb.tf) | Config table, `PAY_PER_REQUEST` |
| IAM role + policy | [iam.tf](iam.tf) | Least-privilege access to S3 and DynamoDB |
| SSM Parameter Store | [ssm.tf](ssm.tf) | Standard `String` parameters |
| CloudWatch Log Groups | [cloudwatch.tf](cloudwatch.tf) | Short retention |
| Security Group | [security-group.tf](security-group.tf) | HTTPS ingress from allowed CIDRs |
| EC2 (optional) | [ec2-optional.tf](ec2-optional.tf) | Disabled by default, never created |

Forbidden services (NAT Gateway, ALB, NLB, RDS, EKS, OpenSearch, Elastic IP, paid EC2) are not used.

---

## 5. Cost Estimate and Cost Safety Rules

![AWS cost estimate](docs/aws_cost_estimate.png)

AWS Pricing Calculator estimate: **$0.31 per month** (S3 $0.03, DynamoDB $0.28, others $0.00). See [docs/cost-notes.md](docs/cost-notes.md).
The dev stack was destroyed right after verification, so the real cost is far below the $5 limit.

## Estimated Cost for 2 Hours

Assuming 730 hours per month:

| Cost metric | Estimated cost |
|---|---:|
| Monthly estimate | $0.31 |
| Runtime | 2 hours |
| **Estimated 2-hour cost** | **Approximately $0.00085 ($0.001)** |

---

## 6. How to Run Dev

**Setup:** Terraform `>= 1.9.0`, AWS CLI configured, and the state bucket named in [backend.tf](backend.tf) must already exist.

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var-file=envs/dev.tfvars -out=dev.tfplan
terraform apply dev.tfplan
terraform output
```

Makefile shortcut: `make init fmt validate plan-dev apply-dev output-dev`
Result: `Apply complete! Resources: 15 added` ([apply-dev.txt:40](evidence/apply-dev.txt#L40)).

---

## 7. How to Plan Staging and Prod

Plan only. Never apply.

```bash
terraform plan -var-file=envs/staging.tfvars
terraform plan -var-file=envs/prod.tfvars
```

Makefile shortcut: `make plan-staging plan-prod`
Results: [plan-staging.txt:912](evidence/plan-staging.txt#L912) and [plan-prod.txt:1035](evidence/plan-prod.txt#L1035).

---

## 8. How to Destroy Dev Resources

```bash
terraform destroy -var-file=envs/dev.tfvars
```

Makefile shortcut: `make destroy-dev state-after-destroy`
Result: `Destroy complete! Resources: 15 destroyed` ([destroy-dev.txt:543](evidence/destroy-dev.txt#L543)). The state is empty afterwards ([state-list-after-destroy.txt](evidence/state-list-after-destroy.txt)) and the AWS Console screenshots in `evidence/screenshots/aws console after-destroy/` show all resources gone.

---

## 9. Terraform Features Demonstrated

**Conditional naming.** Every name is built in [locals.tf](locals.tf): `env_short` maps dev/staging/prod to dev/stg/prd ([L2-6](locals.tf#L2-L6)), `name_prefix` joins company, employee ID, project and environment ([L13](locals.tf#L13)), and `names` holds all resource names ([L17-24](locals.tf#L17-L24)). Changing the `.tfvars` file changes every name.

**Conditionals.** Ternary expressions control flags and settings, for example versioning ([s3.tf:40](s3.tf#L40)), SSM ([ssm.tf:2](ssm.tf#L2)) and CloudWatch ([cloudwatch.tf:2](cloudwatch.tf#L2)).

**`count` vs `for_each`.**
- `count` is used for a single optional resource (0 or 1): DynamoDB ([dynamodb.tf:2](dynamodb.tf#L2)), IAM ([iam.tf:2](iam.tf#L2)), S3 lifecycle ([s3.tf:45](s3.tf#L45)), EC2 ([ec2-optional.tf:3](ec2-optional.tf#L3)).
- `for_each` is used for named collections: SSM parameters ([ssm.tf:2](ssm.tf#L2)), log groups ([cloudwatch.tf:2](cloudwatch.tf#L2)), security-group CIDRs ([security-group.tf:8](security-group.tf#L8)). Each item is tracked by key, so changing one does not affect the others.

**Dynamic blocks.** S3 lifecycle rule ([s3.tf:48-60](s3.tf#L48-L60)), IAM policy statement ([iam.tf:29-35](iam.tf#L29-L35)), security-group ingress ([security-group.tf:7-16](security-group.tf#L7-L16)).

**tfvars strategy.** One root project and three small files in [envs/](envs). Each file only sets values (flags, retention, lifecycle days, tags). Validation in [variables.tf](variables.tf) protects each environment, for example prod must have `prevent_destroy = true` and a `DataClass` tag.

**Variable validation.** Environment, project name, region, prod tags, EC2 in prod, prod `prevent_destroy`, lifecycle days and log retention are validated ([variables.tf](variables.tf)).

**Safe outputs.** `one(...)` returns `null` for disabled resources, so `terraform output` never fails ([outputs.tf](outputs.tf)).

**`prevent_destroy` note.** Terraform needs a literal `true/false` here, not a variable. Therefore two bucket resources exist ([s3.tf:3-18](s3.tf#L3-L18)), and `count` creates only one of them.

**Cost control.** Dev-only apply, destroy after testing, zero-idle-cost billing modes, validation limits, and no forbidden services (see section 5).

---

## 10. Known Limitations

- **One state key.** [backend.tf](backend.tf) uses `tfassign/dev/terraform.tfstate`. Staging and prod plans are compared with the dev stack, so they show `15 to add, 15 to destroy` instead of a clean create. A separate state key per environment would fix this.
- **State bucket is created manually.** It must exist before `terraform init`.
- **Region.** The account allows only `ap-southeast-2`, so it is used instead of `us-east-1` from the assignment examples.
- **Employee ID in names.** It is added to keep names unique.
- **Staging and prod are plan-only.** They were never applied, as required.
- **EC2 was never enabled.** It is guarded but untested (cost rule).

---

## 11. Errors Faced and Fixes

### `terraform plan` errors (notes at the top of each plan file)

| # | Env | Error | File / line | Fix | Proof |
|---|---|---|---|---|---|
| 1 | dev | `retention_in_days` must be one of the allowed values, got 10 | [cloudwatch.tf:5](cloudwatch.tf#L5) | Set to 7 in [dev.tfvars:26](envs/dev.tfvars#L26) | [plan-dev.txt:4-8](evidence/plan-dev.txt#L4-L8), [L308](evidence/plan-dev.txt#L308) |
| 2 | dev | `lifecycle_expiration_days` must be between 1 and 365 (was 0) | [dev.tfvars:15](envs/dev.tfvars#L15), rule [variables.tf:97](variables.tf#L97) | Set to 7 | [plan-dev.txt:10-14](evidence/plan-dev.txt#L10-L14), [L315](evidence/plan-dev.txt#L315) |
| 3 | dev | Missing resource instance key | [iam.tf:33](iam.tf#L33) | Use `aws_dynamodb_table.config[0].arn` (table uses `count`) | [plan-dev.txt:16-20](evidence/plan-dev.txt#L16-L20), [L326](evidence/plan-dev.txt#L326) |
| 4 | dev | `10.0.0.0` is not a valid CIDR block | [security-group.tf:1](security-group.tf#L1), value in [dev.tfvars:17](envs/dev.tfvars#L17) | Use `10.0.0.0/16` | [plan-dev.txt:22-26](evidence/plan-dev.txt#L22-L26), [L337](evidence/plan-dev.txt#L337) |
| 5 | staging | `retention_in_days` invalid, got 15 | [cloudwatch.tf:5](cloudwatch.tf#L5) | Set to 14 in [staging.tfvars:26-27](envs/staging.tfvars#L26-L27) | [plan-staging.txt:4-8](evidence/plan-staging.txt#L4-L8), [L444](evidence/plan-staging.txt#L444) |
| 6 | prod | Log retention must be 30 days or less (was 40) | rule [variables.tf:112](variables.tf#L112) | Set to 30 in [prod.tfvars:26-27](envs/prod.tfvars#L26-L27) | [plan-prod.txt:4-8](evidence/plan-prod.txt#L4-L8), [L499](evidence/plan-prod.txt#L499) |

### `terraform validate` error

| # | Error | File / line | Fix | Proof |
|---|---|---|---|---|
| 7 | Reference to undeclared input variable `ssm_parameter` | [ssm.tf:2](ssm.tf#L2) | Renamed to `var.ssm_parameters` | [validate.txt:2-16](evidence/validate.txt#L2-L16); fixed: [L17](evidence/validate.txt#L17) `Success! The configuration is valid.` |

### Other issue

The first `terraform destroy` failed with `403 AccessDenied` on the state lock ([destroy-dev.txt:3-18](evidence/destroy-dev.txt#L3-L18)). It was run again and completed ([L543](evidence/destroy-dev.txt#L543)).

---

## 12. Evidence

| Required item | File |
|---|---|
| init / fmt / validate | [init.txt](evidence/init.txt), [fmt.txt](evidence/fmt.txt), [validate.txt](evidence/validate.txt) |
| dev, staging, prod plan | [plan-dev.txt](evidence/plan-dev.txt), [plan-staging.txt](evidence/plan-staging.txt), [plan-prod.txt](evidence/plan-prod.txt) |
| dev apply / output / destroy | [apply-dev.txt](evidence/apply-dev.txt), [output-dev.txt](evidence/output-dev.txt), [destroy-dev.txt](evidence/destroy-dev.txt) |
| Folder structure screenshot | [folder-structure.png](evidence/folder-structure.png) |
| Architecture diagram | [docs/architecture.md](docs/architecture.md), [docs/Project_architercure.png](docs/Project_architercure.png) |
| AWS Console screenshots | `evidence/screenshots/aws console after-apply/` and `after-destroy/` |

---

## 13. Evaluation Rubric: Points and Proof

| Area | Points | Proof |
|---|---:|---|
| Flat folder structure, no modules | 10 | No `modules/` directory, no `module` block; [folder-structure.png](evidence/folder-structure.png) |
| Multiple tfvars environments | 10 | [dev.tfvars](envs/dev.tfvars), [staging.tfvars](envs/staging.tfvars), [prod.tfvars](envs/prod.tfvars) (versioning L7, `prevent_destroy` L14, lifecycle L15) |
| Conditional resource creation | 15 | [dynamodb.tf:2](dynamodb.tf#L2), [iam.tf:2](iam.tf#L2), [s3.tf:4](s3.tf#L4), [s3.tf:45](s3.tf#L45), [ec2-optional.tf:3](ec2-optional.tf#L3), [data.tf:7](data.tf#L7) |
| Conditional naming with locals | 10 | [locals.tf:2-6](locals.tf#L2-L6), [L13](locals.tf#L13), [L17-24](locals.tf#L17-L24); real names in [output-dev.txt](evidence/output-dev.txt) |
| Proper use of count and for_each | 10 | `count`: [dynamodb.tf:2](dynamodb.tf#L2), [iam.tf:2](iam.tf#L2); `for_each`: [ssm.tf:2](ssm.tf#L2), [cloudwatch.tf:2](cloudwatch.tf#L2), [security-group.tf:8](security-group.tf#L8) |
| Dynamic block usage | 10 | [s3.tf:48-60](s3.tf#L48-L60), [iam.tf:29-35](iam.tf#L29-L35), [security-group.tf:7-16](security-group.tf#L7-L16) |
| Variable validation | 10 | [variables.tf](variables.tf): L4-7, L20-23, L29-32, L38-41, L78-81, L87-90, L97-100, L112-115; fired in [plan-dev.txt:315](evidence/plan-dev.txt#L315) and [plan-prod.txt:499](evidence/plan-prod.txt#L499) |
| Correct AWS resources and cost safety | 10 | Allowed services only (section 4); [dynamodb.tf:4](dynamodb.tf#L4); [ssm.tf:5](ssm.tf#L5); [cost-notes.md](docs/cost-notes.md); 15 added then 15 destroyed |
| Safe outputs | 5 | [outputs.tf:11](outputs.tf#L11), [L15](outputs.tf#L15), [L19](outputs.tf#L19), [L35](outputs.tf#L35) use `one()`; [output-dev.txt](evidence/output-dev.txt) |
| README and evidence quality | 10 | This README and the full [evidence/](evidence) folder |
| **Total** | **100** | |

---

## 14. Bonus Items: Proof

| Bonus item | Proof |
|---|---|
| Makefile (`fmt`, `validate`, `plan-dev`, `plan-staging`, `plan-prod`, `destroy-dev`) | [Makefile](Makefile): `fmt` [L10](Makefile#L10), `validate` [L15](Makefile#L15), `plan-dev` [L18](Makefile#L18), `destroy-dev` [L33](Makefile#L33), `plan-staging` [L39](Makefile#L39), `plan-prod` [L42](Makefile#L42) |
| GitHub Actions for fmt and validate | [.github/workflows/terraform.yml](.github/workflows/terraform.yml) (fmt [L15](.github/workflows/terraform.yml#L15), validate [L17](.github/workflows/terraform.yml#L17)); passing run: [github-actions-green-run.png](evidence/screenshots/bonus/github-actions-green-run.png) |
| tflint / pre-commit | [.tflint.hcl](.tflint.hcl), [.pre-commit-config.yaml](.pre-commit-config.yaml); run output: [tflint.txt](evidence/tflint.txt), [pre-commit.txt](evidence/pre-commit.txt) |
| `backend-example.tf` (S3 backend + DynamoDB lock design) | [backend-example.tf:1-9](backend-example.tf#L1-L9) (design explanation), [L11-19](backend-example.tf#L11-L19) (backend block) |

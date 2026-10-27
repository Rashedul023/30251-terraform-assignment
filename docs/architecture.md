# Architecture

One root Terraform configuration (flat files, no modules) builds the same AWS stack for
**dev**, **staging** and **prod**. The selected `envs/*.tfvars` file decides which
resources exist and how they are named. Only **dev** is applied and then destroyed;
staging and prod are plan-only.

## Diagram

![Project architecture](Project_architercure.png)

*Figure 1: Terraform workflow, remote state in S3, and the AWS resources in ap-southeast-2.*

## How the diagram reads

1. The developer picks an environment with `-var-file=envs/<env>.tfvars`.
2. The Terraform CLI runs the flat root files (`s3.tf`, `dynamodb.tf`, `iam.tf`,
   `ssm.tf`, `cloudwatch.tf`, `security-group.tf`, `ec2-optional.tf`, ...).
3. State is stored remotely in an S3 bucket through `backend.tf`, with native S3 locking.
4. `terraform apply` creates the application resources in region `ap-southeast-2`
   (dev only). `terraform destroy` removes them after verification.
5. GitHub Actions runs `fmt -check`, `init -backend=false` and `validate` without AWS credentials.

## Components

| Component | Terraform file | Purpose | Cost safety |
|---|---|---|---|
| S3 app bucket | `s3.tf` | Application artifact/config storage, public access blocked, optional versioning, lifecycle rule (dynamic block) | Lifecycle expiry, empty bucket |
| DynamoDB table | `dynamodb.tf` | Config/metadata table, hash key `id` (application table, not a lock table) | `PAY_PER_REQUEST` |
| IAM role and policy | `iam.tf` | Least-privilege access to the bucket, the table and logs (dynamic statements) | Free |
| SSM parameters | `ssm.tf` | `app_name`, `log_level`, `feature_flag` created with `for_each` | `String`, Standard tier |
| CloudWatch log groups | `cloudwatch.tf` | `app` and `worker` groups created with `for_each` | Short retention |
| Security group | `security-group.tf` | HTTPS (443) from allowed CIDRs, dynamic ingress | Free, no compute |
| EC2 test instance | `ec2-optional.tf` | Optional, disabled in every environment, blocked in prod by validation | Never created |
| S3 state bucket | `backend.tf` | Remote Terraform state, created manually in the console (ClickOps) | Tiny storage |

## Remote state and locking

| Setting | Value |
|---|---|
| Bucket | `bjit-30251-tfstate-apse2` |
| Key | `tfassign/dev/terraform.tfstate` |
| Region | `ap-southeast-2` |
| Encryption | `encrypt = true` |
| Locking | `use_lockfile = true` (native S3 lock file, no DynamoDB lock table) |

- The state bucket was created manually, so Terraform does not manage it and
  `terraform destroy` does not remove it.
- Native S3 locking needs Terraform 1.10 or newer.
- The DynamoDB table in the application stack is a config table and is not used for locking.
- Staging and prod plans use their own state keys (`tfassign/staging/...`, `tfassign/prod/...`),
  so they never compare against dev's state.

## Naming convention

`<company>-<employee_id>-<project>-<env-short>-<resource>-<region-short>`

All names are computed in `locals.tf` from `name_prefix`, the `env_short` map and the
`region_short` map. Nothing is hardcoded in the resource files.

| Environment | S3 app bucket example |
|---|---|
| dev | `bjit-30251-tfassign-dev-app-bucket-apse2` |
| staging | `bjit-30251-tfassign-stg-app-bucket-apse2` |
| prod | `bjit-30251-tfassign-prd-app-bucket-apse2` |

## Environment behavior

| Setting | dev | staging | prod |
|---|---|---|---|
| S3 versioning | off | on | on |
| Lifecycle expiration (days) | 7 | 30 | 90 |
| Log group retention (days) | 7 | 14 | 30 |
| SSM `log_level` / `feature_flag` | INFO / true | INFO / true | WARN / false |
| EC2 test instance | off | off | off (blocked) |
| `prevent_destroy` | false | false | true |
| Extra tags | none | none | `Environment`, `DataClass` |
| Applied to AWS | yes, then destroyed | plan only | plan only |

## Terraform patterns shown in the architecture

- **count:** one optional resource (DynamoDB, IAM, lifecycle config, EC2, bucket variants).
- **for_each:** keyed collections (SSM parameters, CloudWatch log groups).
- **Dynamic blocks:** S3 lifecycle `rule`, IAM policy `statement`, security group `ingress`.
- **prevent_destroy:** Terraform accepts only a literal value there, so `s3.tf` has a normal
  bucket and a protected bucket, and `count` creates exactly one of them.

## Cost estimate

![AWS cost estimate](aws_cost_estimate.png)

*Figure 2: AWS Pricing Calculator estimate for Asia Pacific (Sydney).*

The estimate is about **$0.28 per month** as an upper bound (3.36 USD for 12 months), below
the $5 limit even if left running. Dev is destroyed after verification, so the expected
real cost is about $0. Details are in [cost-notes.md](cost-notes.md).
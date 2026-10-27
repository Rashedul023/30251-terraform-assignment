# Architecture

One root Terraform configuration; the selected `envs/*.tfvars` file decides
which resources exist and how they are named.

```mermaid
flowchart LR
  tfvars["envs/dev | staging | prod .tfvars"] --> root["Root Terraform (flat files)"]
  root --> S3["S3 app bucket\n+ ownership, public block,\nversioning, lifecycle"]
  root --> DDB["DynamoDB config table\n(PAY_PER_REQUEST)"]
  root --> IAM["IAM role + policy"]
  root --> SSM["SSM String parameters\n(for_each)"]
  root --> CW["CloudWatch log groups\n(for_each)"]
  root --> SG["Security group\n(dynamic ingress)"]
  root -. "dev only, off by default" .-> EC2["EC2 test instance"]
  IAM -. "least-privilege access" .-> S3
  IAM -. "least-privilege access" .-> DDB
  IAM -. "write logs" .-> CW
  SG --- VPC["Default VPC"]
```

## Naming

`<company>-<employee_id>-<project>-<env-short>-<resource>-<region-short>`

| Environment | Example |
|---|---|
| dev | `bjit-30251-tfassign-dev-app-bucket-apse2` |
| staging | `bjit-30251-tfassign-stg-app-bucket-apse2` |
| prod | `bjit-30251-tfassign-prd-app-bucket-apse2` |

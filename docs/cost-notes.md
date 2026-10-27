# AWS Cost Estimate and Safety Notes

## AWS Pricing Calculator Estimate

| Cost metric | Estimated cost |
|---|---:|
| Upfront cost | $0.00 |
| Monthly cost | $0.31 |
| Total cost for 12 months | $3.72 |

| Service | Estimated monthly cost |
|---|---:|
| Amazon S3 | $0.03 |
| Amazon DynamoDB | $0.28 |
| Amazon CloudWatch | $0.00 |
| AWS Systems Manager | $0.00 |
| AWS IAM Access Analyzer | $0.00 |
| **Total** | **$0.31** |


## Estimated Cost for 2 Hours

Assuming 730 hours per month:

| Cost metric | Estimated cost |
|---|---:|
| Monthly estimate | $0.31 |
| Runtime | 2 hours |
| **Estimated 2-hour cost** | **Approximately $0.00085 ($0.001)** |

This is a proportional estimate, not the confirmed AWS charge. Any separately running EC2 instances or other billable resources may incur additional costs.

### Estimate Screenshot

![AWS Pricing Calculator estimate](aws_cost_estimate.png)

[Open the AWS cost estimate image](aws_cost_estimate.png)

## Cost Notes

| Service | Setting | Expected cost |
|---|---|---:|
| S3 | One empty bucket, lifecycle expiry | Approximately $0 |
| DynamoDB | `PAY_PER_REQUEST`, no traffic | $0 under assumed usage |
| IAM | Role and policy | $0 |
| SSM Parameter Store | Standard tier, String parameters only | $0 under assumed usage |
| CloudWatch Logs | 7-day retention, no ingestion | Approximately $0 |
| Security group | No attached compute | $0 |
| EC2 | Disabled in every environment | $0 |

**Note:** The calculator estimates $0.31/month and $3.72/year under its configured assumptions.




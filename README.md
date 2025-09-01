
# Activity 1 — EC2 → DynamoDB (Terraform)

Creates:
- **DynamoDB table** with composite key: Partition **ISBN** (String), Sort **Genre** (String)
- **IAM policy**: `dynamodb:ListTables` on `*` and `dynamodb:Scan` only on the created table
- **IAM role** for EC2 + **instance profile**
- **Security group** (SSH inbound; all egress)
- **EC2 instance** in the specified **public subnet** of the provided VPC
- **User data** validates access by seeding an item and scanning the table

## Fixed lab values
- Region: `us-east-1`
- Profile: `sctp`
- VPC: `vpc-09e36ed25c3d56f50`
- Subnet: `subnet-080a0190c8b7f4624`
- Instance type: `t3.micro`

## Usage
```bash
terraform init
terraform apply -auto-approve   -var 'vpc_id=vpc-09e36ed25c3d56f50'   -var 'subnet_id=subnet-080a0190c8b7f4624'   -var 'aws_profile=sctp'   -var 'aws_region=us-east-1'
```
Optionally set:
- `key_name` to enable SSH.
- `table_name` (default `cet11-tssohn-act1-table`).

## Notes
- Only key attributes are defined on the table (per Terraform provider guidance).
- Scans are fine for labs but can be expensive in production.

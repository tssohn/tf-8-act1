
############################
# DynamoDB table (ISBN, Genre)
############################
resource "aws_dynamodb_table" "this" {
  name         = var.table_name
  billing_mode = "PAY_PER_REQUEST"

  hash_key  = "ISBN"   # Partition Key
  range_key = "Genre"  # Sort Key

  attribute {
    name = "ISBN"
    type = "S"
  }

  attribute {
    name = "Genre"
    type = "S"
  }

  tags = var.tags
}

############################
# IAM for EC2
############################
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "ec2_role" {
  name               = "cet11-tssohn-act1-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

# Policy: ListTables on * ; Scan on the specific table only
data "aws_iam_policy_document" "ddb_policy_doc" {
  statement {
    sid     = "ListTablesAll"
    effect  = "Allow"
    actions = ["dynamodb:ListTables"]
    resources = ["*"]
  }

  statement {
    sid     = "ScanSpecificTable"
    effect  = "Allow"
    actions = ["dynamodb:Scan"]
    resources = [aws_dynamodb_table.this.arn]
  }
}

resource "aws_iam_policy" "ddb_policy" {
  name        = "cet11-tssohn-act1-ddb-scan-only"
  description = "Allow ListTables (*) and Scan on table ${var.table_name}"
  policy      = data.aws_iam_policy_document.ddb_policy_doc.json
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ddb_policy.arn
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "cet11-tssohn-act1-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

############################
# Security group (SSH + all egress)
############################
resource "aws_security_group" "ec2_sg" {
  name        = "cet11-tssohn-act1-ec2-sg"
  description = "Allow SSH"
  vpc_id      = var.vpc_id
  tags        = var.tags

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

############################
# AMI (Amazon Linux 2023, x86_64)
############################
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["137112412989"] # Amazon

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

############################
# EC2 instance
############################
locals {
  validate_script = <<-EOT
    #!/bin/bash
    set -euxo pipefail
    dnf -y update || true
    dnf -y install awscli jq || true

    mkdir -p /root/.aws
    cat > /root/.aws/config <<CFG
    [default]
    region = ${var.aws_region}
    CFG

    echo "Listing DynamoDB tables..."
    aws dynamodb list-tables || true

    echo "Seeding & scanning table ${aws_dynamodb_table.this.name}"
    aws dynamodb put-item --table-name ${aws_dynamodb_table.this.name} \
      --item '{"ISBN":{"S":"978-0134685991"},"Genre":{"S":"Technology"},"Title":{"S":"Effective Java"}}' || true

    aws dynamodb scan --table-name ${aws_dynamodb_table.this.name} || true

    echo "Done."
  EOT
}

resource "aws_instance" "ec2" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true

  user_data = local.validate_script

  key_name = var.key_name != "" ? var.key_name : null

  tags = merge(var.tags, { Name = "cet11-tssohn-act1-ec2" })
}

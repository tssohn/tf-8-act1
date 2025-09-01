
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "Named profile to use for AWS credentials"
  type        = string
  default     = "sctp"
}

variable "vpc_id" {
  description = "VPC ID that already exists"
  type        = string
  default     = "vpc-0ef1913c07416c2db"
}

variable "subnet_id" {
  description = "Public subnet ID to launch the EC2 instance in"
  type        = string
  default     = "subnet-02229482dcfa654ec"
}

variable "table_name" {
  description = "DynamoDB table name"
  type        = string
  default     = "cet11-tssohn-bookinventory"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name (optional)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags to apply"
  type        = map(string)
  default     = {
    Project   = "Activity1"
    ManagedBy = "Terraform"
  }
}
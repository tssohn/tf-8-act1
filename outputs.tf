
output "table_name" {
  value = aws_dynamodb_table.this.name
}

output "instance_public_ip" {
  value = aws_instance.ec2.public_ip
}

output "instance_id" {
  value = aws_instance.ec2.id
}

output "security_group_id" {
  value = aws_security_group.ec2_sg.id
}

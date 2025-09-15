output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.vpc.public_subnet_id
}

output "security_group_id" {
  description = "ID of the security group for Jenkins"
  value       = module.security_group.security_group_id
}

output "instance_id" {
  description = "ID of the Jenkins EC2 instance"
  value       = module.ec2.instance_id
}

output "jenkins_public_ip" {
  description = "Public IP of the Jenkins EC2 instance"
  value       = module.ec2.public_ip
}

output "jenkins_url" {
  description = "Jenkins URL"
  value       = "http://${module.ec2.public_ip}:8080"
}

output "s3_bucket_id" {
  description = "S3 bucket ID"
  value       = module.s3.bucket_id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = module.s3.bucket_arn
}



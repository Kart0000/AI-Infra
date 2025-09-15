terraform {
  required_version = ">= 1.2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.5"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  common_tags = {
    Project = "jenkins-on-aws"
    Managed = "terraform"
  }
}

# Random suffix for default S3 bucket name if not provided
resource "random_id" "bucket_id" {
  byte_length = 4
}

locals {
  s3_bucket_name_effective = var.s3_bucket_name != "" ? var.s3_bucket_name : "jenkins-artifacts-${random_id.bucket_id.hex}"
}

module "vpc" {
  source              = "./modules/vpc"
  name                = "jenkins"
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  tags                = local.common_tags
}

module "security_group" {
  source      = "./modules/security_group"
  name        = "jenkins-sg"
  description = "Allow SSH and Jenkins"
  vpc_id      = module.vpc.vpc_id
  ingress_rules = [
    {
      description = "SSH"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.allowed_ssh_cidr]
    },
    {
      description = "Jenkins UI"
      from_port   = 8080
      to_port     = 8080
      protocol    = "tcp"
      cidr_blocks = [var.allowed_jenkins_cidr]
    }
  ]
  tags = local.common_tags
}

module "ec2" {
  source              = "./modules/ec2"
  name                = "jenkins-ec2"
  instance_type       = var.instance_type
  subnet_id           = module.vpc.public_subnet_id
  security_group_ids  = [module.security_group.security_group_id]
  key_name            = var.key_name
  user_data           = <<-EOT
    #!/bin/bash
    set -euxo pipefail
    yum update -y
    yum install -y git java-11-amazon-corretto

    rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
    curl -fsSL -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    yum upgrade -y
    yum install -y jenkins

    systemctl enable jenkins
    systemctl start jenkins
  EOT
  tags = local.common_tags
}

module "s3" {
  source             = "./modules/s3"
  bucket_name        = local.s3_bucket_name_effective
  versioning_enabled = true
  sse_algorithm      = "AES256"
  tags               = local.common_tags
}



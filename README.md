## Jenkins on AWS with Terraform (Modular)

This Terraform project provisions a Jenkins-ready environment in AWS using reusable modules:

- VPC with public subnet and internet access
- Security Group with SSH and Jenkins UI access
- EC2 instance (Amazon Linux 2) that installs Jenkins OSS via user data
- S3 bucket for artifacts/backups (versioning + SSE)

### Requirements
- Terraform >= 1.2
- AWS credentials configured (env vars, shared credentials, or SSO)

### Usage (PowerShell)
```powershell
cd "C:\PR\AI Infra"
terraform init
terraform plan -out tfplan `
  -var "region=ap-south-1" `
  -var "instance_type=t3.small" `
  -var "key_name=YOUR_KEYPAIR_NAME" `
  -var "allowed_ssh_cidr=YOUR_IP/32" `
  -var "allowed_jenkins_cidr=YOUR_IP/32"
terraform apply tfplan
```

Wait a couple of minutes after the instance is running, then open Jenkins:

```text
http://<public_ip>:8080
```

The initial admin password is located at:

```bash
/var/lib/jenkins/secrets/initialAdminPassword
```

If you provided a Key Pair, you can SSH to the instance to read it:

```powershell
ssh -i PATH_TO_YOUR_PEM_FILE ec2-user@<public_ip>
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

### Variables
- `region`: AWS region (default: `ap-south-1`)
- `availability_zone`: Optional AZ for subnet, leave null to let AWS choose
- `vpc_cidr`: VPC CIDR (default: `10.0.0.0/16`)
- `public_subnet_cidr`: Public subnet CIDR (default: `10.0.1.0/24`)
- `instance_type`: Instance type for Jenkins (default: `t3.small`)
- `key_name`: Existing EC2 key pair name (empty to skip)
- `allowed_ssh_cidr`: CIDR allowed for SSH (default: `0.0.0.0/0`)
- `allowed_jenkins_cidr`: CIDR allowed for Jenkins (default: `0.0.0.0/0`)
- `s3_bucket_name`: Optional explicit S3 bucket name (autogenerates if empty)

### Modules
- `modules/vpc`: VPC, internet gateway, route table, public subnet
- `modules/security_group`: Generic SG with dynamic ingress rules
- `modules/ec2`: EC2 instance with inputs for subnet, SGs, user data
- `modules/s3`: S3 bucket with versioning and SSE

### Notes
- Consider restricting `allowed_ssh_cidr` and `allowed_jenkins_cidr` to your IP for security.
- Change instance type and add an EBS volume if you need more resources.
- To destroy everything: `terraform destroy`.



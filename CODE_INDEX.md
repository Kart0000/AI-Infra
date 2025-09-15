
## Code Index

### Repository Overview
- **Root**
  - `main.tf`: Root Terraform stack wiring modules `vpc`, `security_group`, `ec2`, `s3`; defines providers, locals, and a `random_id` for S3 bucket suffix.
  - `variables.tf`: Root input variables (region, VPC/subnet CIDRs, instance type, key pair, allowed CIDRs, optional S3 bucket name).
  - `outputs.tf`: Root outputs (VPC/subnet IDs, security group ID, EC2 instance ID and public IP, Jenkins URL, S3 bucket identifiers).
  - `README.md`: How to use the stack, requirements, notes.
  - `modules/`: Reusable Terraform modules.

### Module Topology
- `modules/vpc`
  - Creates VPC, public subnet, internet gateway, route table and association.
  - Inputs: `name`, `vpc_cidr`, `public_subnet_cidr`, `tags`.
  - Outputs: `vpc_id`, `public_subnet_id`.

- `modules/security_group`
  - Creates a security group with dynamic ingress rules; open egress by default.
  - Inputs: `name`, `description`, `vpc_id`, `ingress_rules`, `tags`.
  - Outputs: `security_group_id`.

- `modules/ec2`
  - Looks up latest Amazon Linux 2 AMI (unless `ami_id` provided). Provisions EC2 instance with public IP, optional key pair, and passed `user_data` (installs Jenkins in root stack).
  - Inputs: `name`, `instance_type`, `subnet_id`, `security_group_ids`, `key_name`, `ami_id`, `user_data`, `tags`.
  - Outputs: `instance_id`, `public_ip`.

- `modules/s3`
  - Provisions S3 bucket with optional versioning and SSE.
  - Inputs: `bucket_name`, `versioning_enabled`, `sse_algorithm`, `tags`.
  - Outputs: `bucket_id`, `bucket_arn`.

### Root Wiring and Data Flow
- `module "vpc"` → provides `vpc_id`, `public_subnet_id`.
- `module "security_group"` consumes `module.vpc.vpc_id` and root `ingress_rules` (SSH 22, Jenkins 8080) → outputs `security_group_id`.
- `module "ec2"` consumes `module.vpc.public_subnet_id`, `[module.security_group.security_group_id]`, `key_name`, and `user_data` that installs Jenkins. Outputs `instance_id`, `public_ip`.
- `module "s3"` bucket name resolves via `local.s3_bucket_name_effective` using `random_id.bucket_id.hex` suffix if `var.s3_bucket_name` is empty.

### Providers and Versions
- Terraform `>= 1.2.0`.
- Providers: `hashicorp/aws >= 5.0`, `hashicorp/random >= 3.5`.

### Key Locals
- `local.common_tags`: `{ Project = "jenkins-on-aws", Managed = "terraform" }` applied across modules.
- `local.s3_bucket_name_effective`: uses provided name or auto-generates `jenkins-artifacts-<hex>`.

### Outputs of Interest
- `jenkins_public_ip` and `jenkins_url` constructed from `module.ec2.public_ip`.

### Notes
- Restrict `allowed_ssh_cidr` and `allowed_jenkins_cidr` to your IP in `variables.tf` or via `-var` for security.
- Ensure an EC2 key pair exists if `key_name` is set; otherwise SSH will be disabled.



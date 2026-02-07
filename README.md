# terraform-aws

A modular Terraform infrastructure-as-code project for provisioning AWS resources with support for multiple environments (dev, stage, etc.).

## 📋 Project Overview

This Terraform project automates the deployment of EC2 instances on AWS with the following features:

- **Modular Architecture**: Reusable EC2 module that can be used across multiple environments
- **Multi-Environment Support**: Separate configurations for dev and stage environments
- **Remote State Management**: Uses AWS S3 backend for Terraform state
- **Security Groups**: Automatic configuration of security groups for SSH and HTTP access
- **Auto-Configuration**: Automatically installs and starts Nginx on instances
- **Scalability**: Easy to scale by adjusting instance count

## 📁 Project Structure

```
terraform-aws/
├── README.md                 # This file
├── envs/                    # Environment-specific configurations
│   ├── dev/                 # Development environment
│   │   ├── main.tf          # Provider, backend, and resource configuration
│   │   ├── variables.tf     # Environment-specific variables
│   │   └── outputs.tf       # Environment-specific outputs
│   └── stage/               # Stage environment (similar structure)
└── modules/                 # Reusable Terraform modules
    └── ec2/                 # EC2 module
        ├── data.tf          # Data sources (e.g., AMI lookup)
        ├── main.tf          # EC2 instance resource definition
        ├── outputs.tf       # Module outputs
        └── variables.tf     # Module input variables
```

## 🔧 Prerequisites

Before using this Terraform code, ensure you have the following:

1. **Terraform**: Version 1.0 or higher installed
2. **AWS Account**: With appropriate permissions
3. **AWS CLI**: Configured with your AWS credentials
4. **S3 Bucket**: For Terraform state (specify in `envs/dev/main.tf`)
5. **AWS Key Pair**: Create an EC2 key pair in your AWS account
6. **SSH Private Key**: The private key file for the EC2 key pair

## 🚀 How to Use the Code to Create EC2 Instances

### Step 1: Configure AWS Credentials

```bash
# Option A: Using AWS CLI
aws configure

# Option B: Using environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="ap-south-1"
```

### Step 2: Update Environment Variables

Edit `envs/dev/variables.tf` and provide the required variables:

```hcl
variable "aws_region" { 
  type = string 
  default = "ap-south-1"  # Change if needed
}

variable "private_key_path" { 
  type = string
  # Provide the path to your EC2 private key file
}
```

### Step 3: Initialize Terraform

Navigate to the environment directory and initialize Terraform:

```bash
cd envs/dev

# Initialize Terraform (downloads providers and sets up backend)
terraform init
```

### Step 4: Review the Execution Plan

Preview what resources will be created:

```bash
terraform plan -var="private_key_path=/path/to/your/private/key.pem"
```

### Step 5: Apply the Configuration

Create the EC2 instances:

```bash
terraform apply -var="private_key_path=/path/to/your/private/key.pem"
```

When prompted, type `yes` to confirm the resource creation.

### Step 6: Access Your EC2 Instances

After deployment completes, get the instance details:

```bash
# Show all outputs including public IPs
terraform output

# Get only public IPs
terraform output public_ips
```

Connect to your instance via SSH:

```bash
ssh -i /path/to/your/private/key.pem ec2-user@<public-ip>
```

Access Nginx web server:

```
http://<public-ip>
```

## 📝 Configuration Details

### EC2 Module Variables

| Variable | Description | Type | Example |
|----------|-------------|------|---------|
| `instance_type` | EC2 instance type | string | `t3.medium` |
| `instance_count` | Number of instances to create | number | `2` |
| `name_prefix` | Prefix for instance naming | string | `dev-web` |
| `environment` | Environment name | string | `dev` |
| `common_tags` | Tags to apply to all resources | map(string) | `{Environment = "dev"}` |
| `private_key_path` | Path to SSH private key | string | `/path/to/key.pem` |
| `depends_on_resource` | Resource dependencies | any | `aws_security_group.allow_ssh_http` |

### Default Configuration (Dev Environment)

- **Instance Type**: `t3.medium`
- **Instance Count**: `2`
- **AMI**: Amazon Linux 2 (latest)
- **Region**: `ap-south-1` (Mumbai)
- **Security Group Rules**:
  - SSH access (port 22): Open to 0.0.0.0/0
  - HTTP access (port 80): Open to 0.0.0.0/0
  - All outbound traffic allowed
- **Auto-Configuration**: Nginx web server installed and started

## 📤 Outputs

After successful deployment, the following outputs are available:

| Output | Description |
|--------|-------------|
| `instance_ids` | List of EC2 instance IDs |
| `public_ips` | List of public IP addresses |

Access outputs:

```bash
# View all outputs
terraform output

# Get specific output
terraform output instance_ids
terraform output public_ips
```

## 🔒 Security Notes

⚠️ **Important**:
- The current configuration allows SSH and HTTP from anywhere (`0.0.0.0/0`). Restrict this to your IP address in production.
- Modify the security group CIDR blocks in `envs/dev/main.tf`:

```hcl
ingress { 
  from_port   = 22 
  to_port     = 22 
  protocol    = "tcp" 
  cidr_blocks = ["YOUR_IP/32"]  # Replace with your IP
}
```

## 🗑️ Cleanup

To destroy all created resources and avoid AWS charges:

```bash
cd envs/dev
terraform destroy -var="private_key_path=/path/to/your/private/key.pem"
```

## 📚 Module Details

### EC2 Module (`modules/ec2/`)

**What it does**:
- Queries the latest Amazon Linux 2 AMI
- Creates EC2 instances based on the count parameter
- Configures instances with a name tag
- Installs and starts Nginx via remote execution
- Returns instance IDs and public IPs

**Key Features**:
- Automatic AMI lookup (always uses latest Amazon Linux 2)
- SSH access for provisioning
- Inline provisioning script for Nginx setup
- Flexible naming with count-based suffixes

## 🔄 Creating Additional Environments

To create a stage environment:

1. Copy the `envs/dev/` directory to `envs/stage/`
2. Update values in `envs/stage/main.tf`:
   - Change bucket key to `stage/terraform.tfstate`
   - Adjust instance count or type as needed
   - Update name prefix and tags
3. Follow deployment steps for the stage environment

## 🤝 Contributing

When modifying the code:
- Keep modules reusable and abstracted
- Update variables.tf with descriptions
- Document changes in this README
- Test in dev environment before stage

## 📞 Support

For issues or questions:
- Check the [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest)
- Review AWS EC2 best practices

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket = "my-terraform-state-bucket"
    key    = "stage/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" { region = var.aws_region }

locals {
  name_prefix = "stage-web"
  common_tags = { Environment = "stage", Owner = "devops" }
}

resource "aws_security_group" "allow_ssh_http" {
  name = "stage-allow-ssh-http"

  ingress { from_port = 22 to_port = 22 protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 80 to_port = 80 protocol = "tcp" cidr_blocks = ["0.0.0.0/0"] }
  egress  { from_port = 0  to_port = 0  protocol = "-1"  cidr_blocks = ["0.0.0.0/0"] }
}

module "ec2" {
  source              = "../../modules/ec2"
  instance_type       = "t3.medium"
  instance_count      = 2
  name_prefix         = local.name_prefix
  environment         = "stage"
  common_tags         = local.common_tags
  private_key_path    = var.private_key_path
  depends_on_resource = aws_security_group.allow_ssh_http
}

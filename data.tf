data "aws_ami" "ami_id" {
  most_recent      = true
  owners           = ["973714476881"]

  filter {
    name   = "name"
    values = ["RHEL-9-DevOps-Practice"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_ssm_parameter" "sg_id" {
  name = "/${var.project}/${var.environment}/${var.component}_sg_id"
}

data "aws_ssm_parameter" "private_subnet_ids" {
  name = "${local.common_name_prefix}-private-subnets"
}

data "aws_ssm_parameter" "vpc_id" {
  name = "${local.common_name_prefix}-vpc_id"
}

data "aws_ssm_parameter" "backend_alb_arn" {
  name = "${local.common_name_prefix}_backend_alb_arn"
}

data "aws_ssm_parameter" "frontend_alb_arn" {
  name = "${local.common_name_prefix}_frontend_alb_arn"
}




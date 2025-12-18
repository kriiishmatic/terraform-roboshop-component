locals {
    common_tags = {
    project = var.project
    envinronment = var.environment
    terraform = true
    purpose = "component-module-created-roboshop"
  }
  common_name_prefix ="${var.project}-${var.environment}"
    ami_id = data.aws_ami.ami_id
    sg_id = data.aws_ssm_parameter.sg_id.value
    private_subnet_ids_1a= split(",", data.aws_ssm_parameter.private_subnet_ids.value)[0]
    private_subnet_ids_1b= split(",", data.aws_ssm_parameter.private_subnet_ids.value)[1]
    ##TG
    port_number = "${var.component}" == "frontend" ? 80 : 8080
    protocol = "${var.component}" == "frontend" ? HTTPS : HTTP
    vpc_id = data.aws_ssm_parameter.vpc_id.value
    health_check_path = "${var.component}" == "frontend" ? "/" : "/health"
    # private_subnet_ids = split(",", data.aws_ssm_parameter.private_subnet_ids.value)
    listener_arn = "${var.component}" == "frontend" ? data.frontend_alb_arn.value : data.backend_alb_arn.value
    host_header = "${var.component}" == "frontend" ? "${var.project}-${var.environment}.${var.domain_name}" : "${var.component}.backend-alb-${var.environment}.${var.domain_name}"
   
}
# resource "aws_instance" "main" {
#   ami = local.ami_id
#   instance_type = "t3.micro"
#   vpc_security_group_ids = [local.sg_id]
#   subnet_id = local.private_subnet_id
#   tags = merge(
#     local.common_tags,
#     {
#       Name = "${var.project}-${var.environment}-${var.component}"
#        # roboshop-dev-component"
#     }
#   )
# }

# resource "terraform_data" "main" {
#   triggers_replace = [
#     aws_instance.main.id
#   ]
#   connection {
#     type       = "ssh"
#       user     = "ec2-user"
#       password = "DevOps321" #// Use with caution, consider private_key for SSH
#       host     = "aws_instance.${var.component}.private_ip" # // Or self.private_ip depending on network
#       port     = 22
#   }

#   provisioner "file" {
#       source      = "component.sh" # Path to your local file
#       destination = "/tmp/component.sh"
# }
#   provisioner "remote-exec" {
#     inline = [ 
#       "chmod +x /tmp/component.sh",
#       "sudo sh /tmp/component.sh ${var.component} ${var.environment}"
#      ]
    
#   }
# }

# resource "aws_ec2_instance_state" "stop_my_instance" {
#     instance_id = "aws_instance.${var.component}.id"
#     state       = "stopped"
#     depends_on = [ terraform_data.main ]
# }

# resource "aws_ami_from_instance" "main" {
#   name          = "roboshop-${var.component}-ami"
#   source_instance_id = "aws_instance.${var.component}.id"
#   description   = "AMI created for ASG template"
#   depends_on = [ aws_ec2_instance_state.stop_my_instance ]

#   tags = merge(
#     local.common_tags,
#     {
#       Name = "${var.project}-${var.environment}-${var.component}-ami"
#     }
#   )  
# }

# resource "aws_lb_target_group" "main" {
#   name        = "${local.common_name_prefix}-${var.component}"
#   port        = local.port_number
#   protocol    = local.protocol
#   vpc_id      = local.vpc_id
#   deregistration_delay = 60
#   health_check {
#     healthy_threshold = 2
#     interval = 10
#     matcher = "200-299"
#     path = local.health_check_path
#     port = local.port_number
#     timeout = 2
#     unhealthy_threshold = 2
#     protocol = local.protocol
#   }
# }

# resource "aws_launch_template" "main" {
#   name = "${local.common_name_prefix}-${var.component}"
#   image_id = local.ami_id
#   instance_initiated_shutdown_behavior = "terminate"
#   instance_type = "t3.micro"
#   vpc_security_group_ids = [local.sg_id]
#   update_default_version = true # gets latest ami id available

#   placement {
#     availability_zone = "us-east-1a"
#   }
#  # Tags for instance created through asg
#   tag_specifications {
#     resource_type = "instance"

#     tags = merge(
#       local.common_tags,
#       {
#         Name = "${local.common_name_prefix}-${var.component}"
#       }
#     )
#   }
#  # tags for volumes created by ec2 instances
#   tag_specifications {
#     resource_type = "volume"

#     tags = merge(
#       local.common_tags,
#       {
#         Name = "${local.common_name_prefix}-${var.component}"
#       }
#     )
#   }
#   tags = merge(
#       local.common_tags,
#       {
#         Name = "${local.common_name_prefix}-${var.component}"
#       }
#     )
# }

# resource "aws_autoscaling_group" "main" {
#   name                      = "${local.common_name_prefix}-${var.component}"
#   max_size                  = 10
#   min_size                  = 1
#   health_check_grace_period = 100
#   health_check_type         = "ELB"
#   desired_capacity          = 1
#   force_delete              = false
#   vpc_zone_identifier       = [local.private_subnet_ids]
#   target_group_arns         = [aws_lb_target_group.main.arn]

#   launch_template {
#     id = aws_launch_template.main.id
#     version = aws_launch_template.main.latest_version 
#      }
#   instance_refresh {
#     strategy = "Rolling"
#     preferences {
#       min_healthy_percentage = 50 # atleast 50% of instances are heaalthy and present then it starts Rolling new LT
#     }
#     triggers = ["launch_template"] # on changes made to launch template in this case AMI changes due to new updates
#   }

#   dynamic tag {
#     for_each = merge( #using map to loop key and values
#       local.common_tags,
#       {
#         Name = "${local.common_name_prefix}-${var.component}"
#       }
#     )
#     content {
#       key                 = tag.key
#      value               = tag.value
#      propagate_at_launch = true
#    }
#   }

#   timeouts {
#     delete = "15m"
#   }
# }

# resource "aws_lb_listener_rule" "main" {
#   listener_arn = local.listener_arn
#   priority     = var.priority_order

#   action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.main.arn
#   }

#   condition {
#     host_header {
#       values = [local.host_header]
#     }
#   }
# }

# resource "aws_autoscaling_policy" "main" {
#   name                   = "${local.common_name_prefix}-${var.component}"
#   autoscaling_group_name = aws_autoscaling_group.main.name
#   policy_type            = "TargetTrackingScaling"

#   target_tracking_configuration {
#     predefined_metric_specification {
#       predefined_metric_type = "ASGAverageCPUUtilization"
#     }
#     target_value = 75.0 # Target average CPU utilization of 50%
#   }
# }

# resource "terraform_data" "Terminating_catalogue" {
#   triggers_replace = [
#     aws_instance.main.id
#   ]

#   depends_on = [
#     aws_autoscaling_policy.main-asg-policy
#   ]

#   provisioner "local-exec" {
#     command = "aws ec2 terminate-instances --instance-ids ${aws_instance.main.id}"
#   }
# }
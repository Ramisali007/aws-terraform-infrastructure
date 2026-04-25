# ──────────────────────────────────────────────────────────────────────────────
# Blue-Green Deployment Infrastructure – Task 7
# Two ASGs (blue/green) behind a single ALB with two target groups
# ──────────────────────────────────────────────────────────────────────────────

# ── IAM Role for Agent EC2 (ECR pull without long-lived keys) ─────────────────
resource "aws_iam_role" "jenkins_agent" {
  name = "${local.name}-jenkins-agent-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.tags
}

resource "aws_iam_role_policy" "jenkins_agent_ecr" {
  name = "${local.name}-agent-ecr-policy"
  role = aws_iam_role.jenkins_agent.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ECRAuth"
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Resource = "*"
      },
      {
        Sid    = "ALBDescribe"
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:Describe*",
          "elasticloadbalancing:ModifyListener",
          "autoscaling:Describe*",
          "autoscaling:StartInstanceRefresh",
          "ec2:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3DeployLog"
        Effect = "Allow"
        Action = ["s3:GetObject", "s3:PutObject"]
        Resource = "${aws_s3_bucket.deploy_log.arn}/*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "jenkins_agent" {
  name = "${local.name}-jenkins-agent-profile"
  role = aws_iam_role.jenkins_agent.name
}

# ── Security Groups ────────────────────────────────────────────────────────────

resource "aws_security_group" "alb" {
  name        = "${local.name}-alb-sg"
  description = "ALB: allow HTTP from anywhere"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "Smoke-test listener port"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "${local.name}-alb-sg" })
}

resource "aws_security_group" "app" {
  name        = "${local.name}-app-sg"
  description = "App instances: allow from ALB only"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "${local.name}-app-sg" })
}

resource "aws_security_group" "jenkins_agent" {
  name        = "${local.name}-jenkins-agent-sg"
  description = "Jenkins agent in private subnet"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "SSH from Jenkins controller"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins_controller.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "${local.name}-agent-sg" })
}

resource "aws_security_group" "jenkins_controller" {
  name        = "${local.name}-jenkins-ctrl-sg"
  description = "Jenkins controller"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Jenkins UI"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "${local.name}-ctrl-sg" })
}

# ── ALB ───────────────────────────────────────────────────────────────────────
resource "aws_lb" "main" {
  name               = "${local.name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_a.id, aws_subnet.public_b.id]
  tags               = merge(local.tags, { Name = "${local.name}-alb" })
}

# ── Target Groups ─────────────────────────────────────────────────────────────
resource "aws_lb_target_group" "blue" {
  name        = "tg-blue"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  health_check {
    path                = "/health"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
  tags = merge(local.tags, { Name = "tg-blue" })
}

resource "aws_lb_target_group" "green" {
  name        = "tg-green"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  health_check {
    path                = "/health"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
  tags = merge(local.tags, { Name = "tg-green" })
}

# ── ALB Listeners ─────────────────────────────────────────────────────────────
# Primary listener – initially forwards to blue
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.blue.arn
  }
}

# Smoke-test listener (port 8080, restricted to my IP via SG)
resource "aws_lb_listener" "smoke" {
  load_balancer_arn = aws_lb.main.arn
  port              = 8080
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.green.arn
  }
}

# ── Launch Templates ──────────────────────────────────────────────────────────
resource "aws_launch_template" "blue" {
  name_prefix   = "${local.name}-blue-"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = var.instance_type_app
  key_name      = var.key_pair_name

  iam_instance_profile { arn = aws_iam_instance_profile.jenkins_agent.arn }

  network_interfaces {
    security_groups = [aws_security_group.app.id]
    subnet_id       = aws_subnet.private_a.id
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash
    amazon-linux-extras install docker -y
    systemctl enable docker && systemctl start docker
    $(aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.app.repository_url})
    docker run -d --restart unless-stopped -p 3000:3000 ${aws_ecr_repository.app.repository_url}:${var.app_image_tag}
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.tags, { Name = "${local.name}-blue", Color = "blue" })
  }
}

resource "aws_launch_template" "green" {
  name_prefix   = "${local.name}-green-"
  image_id      = data.aws_ami.amazon_linux_2.id
  instance_type = var.instance_type_app
  key_name      = var.key_pair_name

  iam_instance_profile { arn = aws_iam_instance_profile.jenkins_agent.arn }

  network_interfaces {
    security_groups = [aws_security_group.app.id]
    subnet_id       = aws_subnet.private_b.id
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash
    amazon-linux-extras install docker -y
    systemctl enable docker && systemctl start docker
    $(aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${aws_ecr_repository.app.repository_url})
    docker run -d --restart unless-stopped -p 3000:3000 ${aws_ecr_repository.app.repository_url}:${var.app_image_tag}
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags          = merge(local.tags, { Name = "${local.name}-green", Color = "green" })
  }
}

# ── Auto Scaling Groups ───────────────────────────────────────────────────────
resource "aws_autoscaling_group" "blue" {
  name                = "asg-blue"
  desired_capacity    = 1
  min_size            = 1
  max_size            = 3
  vpc_zone_identifier = [aws_subnet.private_a.id]
  target_group_arns   = [aws_lb_target_group.blue.arn]

  launch_template {
    id      = aws_launch_template.blue.id
    version = "$Latest"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 120

  tag {
    key                 = "Name"
    value               = "${local.name}-blue"
    propagate_at_launch = true
  }
  tag {
    key                 = "Color"
    value               = "blue"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_group" "green" {
  name                = "asg-green"
  desired_capacity    = 0
  min_size            = 0
  max_size            = 3
  vpc_zone_identifier = [aws_subnet.private_b.id]
  target_group_arns   = [aws_lb_target_group.green.arn]

  launch_template {
    id      = aws_launch_template.green.id
    version = "$Latest"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 120

  tag {
    key                 = "Name"
    value               = "${local.name}-green"
    propagate_at_launch = true
  }
  tag {
    key                 = "Color"
    value               = "green"
    propagate_at_launch = true
  }
}

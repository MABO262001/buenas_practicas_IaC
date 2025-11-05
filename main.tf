# main.tf
provider "aws" {
  region = var.aws_region
}

# Data source para obtener AMI más reciente
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Parámetro SSM para contraseña segura
resource "aws_ssm_parameter" "db_password" {
  name  = "/webserver/${var.environment}/db_password"
  type  = "SecureString"
  value = var.db_password # Necesitarás añadir esta variable
}

# Security Group
resource "aws_security_group" "webserver_sg" {
  name = "${var.project_name}-${var.environment}-sg"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Instancias EC2 (sin duplicación)
resource "aws_instance" "webserver" {
  count = var.instance_count

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.webserver_sg.id]


  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    db_password = aws_ssm_parameter.db_password.value
  }))

  tags = {
    Name        = "${var.project_name}-${var.environment}-${count.index + 1}"
    Environment = var.environment
    Project     = var.project_name
  }

  root_block_device {
    encrypted = true
  }
}

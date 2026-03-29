terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_instance" "app" {
  ami           = "ami-05d2d839d4f73aafb" 
  instance_type = "t2.micro"
  key_name      = "Course-name"

  security_groups = [aws_security_group.app_sg.name]

  user_data = file("userdata.sh")

  tags = {
    Name = "flask-express-single"
  }
}

resource "aws_security_group" "app_sg" {
  name = "app-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#Create 2 Instances
resource "aws_instance" "flask" {
  ami           = "ami-05d2d839d4f73aafb"
  instance_type = "t2.micro"
  user_data     = file("flask.sh")
  security_groups = [aws_security_group.sg.name]
}

resource "aws_instance" "express" {
  ami           = "ami-05d2d839d4f73aafb"
  instance_type = "t2.micro"
  user_data     = file("express.sh")
  security_groups = [aws_security_group.sg.name]
}

resource "aws_security_group" "sg" {
  name = "multi-app-sg"

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow internal communication
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }
}

#ECR Repositories
resource "aws_ecr_repository" "flask" {
  name = "flask-repo"
}

resource "aws_ecr_repository" "express" {
  name = "express-repo"
}

#ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "app-cluster"
}

resource "aws_ecs_task_definition" "flask" {
  family                   = "flask-task"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"

  container_definitions = jsonencode([
    {
      name  = "flask"
      image = aws_ecr_repository.flask.repository_url
      portMappings = [{
        containerPort = 5000
      }]
    }
  ])
}

#Load Balancer
resource "aws_lb" "alb" {
  name               = "app-alb"
  load_balancer_type = "application"
  subnets            = ["subnet-0f4f36bc01d144844"]
}
provider "aws" {
  region = var.aws_region
}

resource "aws_security_group" "app_sg" {
  name        = "project2-sg"
  description = "Allow HTTP, API, and SSH"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app_server" {
  ami                    = var.ami_id
  instance_type          = "t3.micro"
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io docker-compose git
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ubuntu

    git clone https://github.com/Arva5/project2.git /home/ubuntu/app
    cd /home/ubuntu/app
    echo "DB_USER=postgres" >> .env
    echo "DB_PASS=yourpassword" >> .env
    echo "DB_NAME=notesdb" >> .env
    docker-compose up -d --build
  EOF

  tags = {
    Name = "project2-server"
  }
}
# 1. Configure the AWS Provider
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# 2. Create an SSH keypair to access our instances
# This generates a new 2048-bit RSA key
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

# This uploads the public part of the key to AWS
resource "aws_key_pair" "generated_key" {
  key_name   = "terraform-key" # Name of the key in AWS
  public_key = tls_private_key.ssh_key.public_key_openssh
}

# This saves the private part of the key to our local disk
# Fulfills assignment: "Save the private key (PEM) locally via Terraform"
resource "local_file" "ssh_private_key_pem" {
  content         = tls_private_key.ssh_key.private_key_pem
  filename        = "terraform-key.pem"
  file_permission = "0400" # Read-only for the user
}

# 3. Create a Security Group (Firewall)
# Fulfills assignment: "allows required ports (HTTP/HTTPS/SSH and any custom ports)"
resource "aws_security_group" "app_sg" {
  name        = "app-sg"
  description = "Allow SSH, HTTP, HTTPS, and Docker Swarm ports"

  # Allow SSH from anywhere (for us to connect)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP from anywhere (for users)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTPS (if we added it)
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # These ports are for Docker Swarm to communicate internally
  ingress {
    from_port   = 2377 # Swarm manager
    to_port     = 2377
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 7946 # Swarm node discovery (TCP)
    to_port     = 7946
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 7946 # Swarm node discovery (UDP)
    to_port     = 7946
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 4789 # Swarm overlay network
    to_port     = 4789
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Create the EC2 Instances (Servers)

# Instance 1: Controller
resource "aws_instance" "controller" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro" # Free-tier eligible
  key_name      = aws_key_pair.generated_key.key_name
  security_groups = [aws_security_group.app_sg.name]

  tags = {
    Name = "Controller"
  }
}

# Instance 2: Swarm Manager
resource "aws_instance" "swarm_manager" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.generated_key.key_name
  security_groups = [aws_security_group.app_sg.name]

  tags = {
    Name = "Swarm Manager"
  }
}

# Instance 3: Swarm Worker A
resource "aws_instance" "swarm_worker_a" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.generated_key.key_name
  security_groups = [aws_security_group.app_sg.name]

  tags = {
    Name = "Swarm Worker A"
  }
}

# Instance 4: Swarm Worker B
resource "aws_instance" "swarm_worker_b" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.generated_key.key_name
  security_groups = [aws_security_group.app_sg.name]

  tags = {
    Name = "Swarm Worker B"
  }
}


# 5. Create and Associate Elastic IPs (Static IPs)
# Fulfills assignment: "attach Elastic IPs (EIPs)"

resource "aws_eip" "manager_eip" {
  instance = aws_instance.swarm_manager.id
}

resource "aws_eip" "worker_a_eip" {
  instance = aws_instance.swarm_worker_a.id
}

resource "aws_eip" "worker_b_eip" {
  instance = aws_instance.swarm_worker_b.id
}
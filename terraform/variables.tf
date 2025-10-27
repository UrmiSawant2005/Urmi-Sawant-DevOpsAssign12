variable "aws_region" {
  description = "The AWS region to deploy infrastructure"
  type        = string
  default     = "us-east-1"
}

# This "data" block isn't a variable, but it's where we look up
# the correct AMI (Amazon Machine Image) to use.
# This finds the most recent, free-tier eligible Ubuntu 20.04 LTS image.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # This is the official Canonical (Ubuntu) owner ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
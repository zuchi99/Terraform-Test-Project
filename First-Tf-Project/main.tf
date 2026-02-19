terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1"
  access_key = var.access_key
  secret_key = var.secret_key
}

resource "aws_vpc" "vpc" {
  cidr_block       = "10.0.0.0/16"

  tags = {
    Name = "test-vpc"
  }
}

resource "aws_subnet" "t-subnet" {
    vpc_id = aws_vpc.vpc.id
    cidr_block = "10.0.1.0/24"

    tags = {
        Name = "test-subnet"
    }
}

resource "aws_instance" "Ec2-1" {
  ami           = "ami-0c1fe732b5494dc14"
  instance_type = "t2.nano"

  tags = {
    Name = "HelloWorld 1"
  }
}

resource "aws_instance" "Ec2-2" {
  ami           = "ami-0c1fe732b5494dc14"
  instance_type = "t2.nano"

  tags = {
    Name = "HelloWorld 2"
  }
}


resource "aws_elb" "bar" {
  name               = "foobar-terraform-elb"
  availability_zones = ["us-east-1a"]

  access_logs {
    bucket        = "foo"
    bucket_prefix = "bar"
    interval      = 60
  }

  listener {
    instance_port     = 8000
    instance_protocol = "http"
    lb_port           = 80
    lb_protocol       = "http"
  }

  listener {
    instance_port      = 8000
    instance_protocol  = "http"
    lb_port            = 443
    lb_protocol        = "https"
  }

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    target              = "HTTP:8000/"
    interval            = 30
  }

  instances                   = [aws_instance.Ec2-2.id, aws_instance.Ec2-1.id]
  cross_zone_load_balancing   = true
  idle_timeout                = 200
  connection_draining         = true
  connection_draining_timeout = 400

  tags = {
    Name = "demo-terraform-elb"
  }
}

resource "aws_s3_bucket" "S3" {
  bucket = "demo-bucket"
}

resource "aws_s3_bucket_acl" "example" {
  bucket = aws_s3_bucket.S3.id
  acl    = "private"
}

resource "aws_s3_bucket_versioning" "versioning_example" {
  bucket = aws_s3_bucket.S3.id

  versioning_configuration {
    status = "Disabled"
  }
}

resource "aws_db_instance" "demo-db" {
  allocated_storage    = 10
  db_name              = "mydb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "foo"
  password             = "foobarbaz"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true
}
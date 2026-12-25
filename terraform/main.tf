provider "aws" {
    region = "eu-central-1"
}

resource "aws_vpc" "myapp-vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name: "${var.env_prefix}-vpc"
  }
}

module "myapp-subnet" {
    source = "./modules/subnet"
    subnet_cidr_block = var.subnet_cidr_block
    avail_zone = var.avail_zone
    env_prefix = var.env_prefix
    vpc_id = aws_vpc.myapp-vpc.id
}

resource "aws_route_table_association" "myapp-route-table-association" {
    subnet_id = module.myapp-subnet.subnet.id
    route_table_id = module.myapp-subnet.route_table.id
}

module "myapp-server" {
    source = "./modules/webserver"
    subnet_id = module.myapp-subnet.subnet.id
    public_key_location = var.public_key_location
    avail_zone = var.avail_zone
    env_prefix = var.env_prefix
    my_ip = var.my_ip
    instance_type = var.instance_type
    vpc_id = aws_vpc.myapp-vpc.id
    image_name = var.image_name
}
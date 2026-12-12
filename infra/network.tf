resource "aws_vpc" "main" {
  cidr_block = "10.42.0.0/16"
  tags       = { Name = "apps-vpc" }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.42.1.0/24"
  availability_zone = local.az
  tags              = { Name = "apps-private-a" }
}

resource "aws_security_group" "app" {
  name        = "apps-internal"
  description = "Application servers, no inbound access"
  vpc_id      = aws_vpc.main.id
  tags        = { Name = "apps-internal" }
}

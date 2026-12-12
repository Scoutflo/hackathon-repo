data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

locals {
  instances = {
    s03 = { scenario = "S03", name = "reports-worker-dev", type = "t3.large", env = "dev", root_gb = 8, extra = {} }
    s04 = { scenario = "S04", name = "orders-api-prod", type = "t3.large", env = "prod", root_gb = 8, extra = {} }
    s05 = { scenario = "S05", name = "legacy-batch-dev", type = "t3.medium", env = "dev", root_gb = 30, extra = {} }
    s11 = { scenario = "S11", name = "qa-env-dev", type = "t3.medium", env = "dev", root_gb = 8, extra = {} }
    s12 = { scenario = "S12", name = "orders-dr-standby", type = "t3.small", env = "prod", root_gb = 8, extra = { Role = "dr-standby" } }
  }
}

resource "aws_instance" "this" {
  for_each = local.instances

  ami                         = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type               = each.value.type
  subnet_id                   = aws_subnet.private.id
  vpc_security_group_ids      = [aws_security_group.app.id]
  associate_public_ip_address = false

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = each.value.root_gb
    encrypted   = true
    tags = merge(
      { Name = "${each.value.name}-root", Env = each.value.env },
      each.key == "s05" ? { Scenario = "S05" } : {}
    )
  }

  tags = merge(
    { Name = each.value.name, Scenario = each.value.scenario, Env = each.value.env },
    each.value.extra
  )

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_ec2_instance_state" "s05" {
  instance_id = aws_instance.this["s05"].id
  state       = "stopped"
}

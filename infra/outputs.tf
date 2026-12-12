output "region" {
  value = var.region
}

output "s08_bucket" {
  value = aws_s3_bucket.s08.id
}

output "s09_log_group" {
  value = aws_cloudwatch_log_group.s09.name
}

output "scenarios" {
  value = {
    S01 = { resource_id = aws_ebs_volume.s01.id, type = "ebs-volume", size = "gp3 100 GiB", env = "dev" }
    S02 = { resource_id = aws_ebs_volume.s02.id, type = "ebs-volume", size = "gp2 50 GiB", env = "dev" }
    S03 = { resource_id = aws_instance.this["s03"].id, type = "ec2-instance", size = "t3.large", env = "dev" }
    S04 = { resource_id = aws_instance.this["s04"].id, type = "ec2-instance", size = "t3.large", env = "prod" }
    S05 = { resource_id = aws_instance.this["s05"].id, type = "ec2-instance", size = "t3.medium", env = "dev", root_volume_id = aws_instance.this["s05"].root_block_device[0].volume_id }
    S06 = { resource_id = aws_eip.s06.allocation_id, type = "elastic-ip", size = "1 IPv4", env = "" }
    S07 = { resource_id = aws_ebs_snapshot.s07.id, type = "ebs-snapshot", size = "60 GiB source", env = "" }
    S08 = { resource_id = aws_s3_bucket.s08.id, type = "s3-bucket", size = "versioned", env = "prod" }
    S09 = { resource_id = aws_cloudwatch_log_group.s09.name, type = "log-group", size = "never expire", env = "prod" }
    S10 = { resource_id = aws_ebs_volume.s10.id, type = "ebs-volume", size = "gp3 20 GiB 6000 IOPS 500 MB/s", env = "dev" }
    S11 = { resource_id = aws_instance.this["s11"].id, type = "ec2-instance", size = "t3.medium", env = "dev" }
    S12 = { resource_id = aws_instance.this["s12"].id, type = "ec2-instance", size = "t3.small", env = "prod" }
  }
}

output "other_volumes" {
  value = { for k, i in aws_instance.this : k => i.root_block_device[0].volume_id if k != "s05" }
}

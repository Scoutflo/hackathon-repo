resource "aws_ebs_volume" "s01" {
  availability_zone = local.az
  size              = 100
  type              = "gp3"
  encrypted         = true
  tags              = { Name = "data-scratch-dev", Scenario = "S01", Env = "dev" }
}

resource "aws_ebs_volume" "s02" {
  availability_zone = local.az
  size              = 50
  type              = "gp2"
  encrypted         = true
  tags              = { Name = "reports-worker-data", Scenario = "S02", Env = "dev" }
}

resource "aws_volume_attachment" "s02" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.s02.id
  instance_id = aws_instance.this["s03"].id
}

resource "aws_ebs_volume" "s10" {
  availability_zone = local.az
  size              = 20
  type              = "gp3"
  iops              = 6000
  throughput        = 500
  encrypted         = true
  tags              = { Name = "reports-worker-scratch", Scenario = "S10", Env = "dev" }
}

resource "aws_volume_attachment" "s10" {
  device_name = "/dev/sdg"
  volume_id   = aws_ebs_volume.s10.id
  instance_id = aws_instance.this["s03"].id
}

resource "aws_eip" "s06" {
  domain = "vpc"
  tags   = { Name = "legacy-endpoint-ip", Scenario = "S06" }
}

resource "aws_ebs_volume" "s07_seed" {
  count             = var.s07_seed_volume ? 1 : 0
  availability_zone = local.az
  size              = 60
  type              = "gp3"
  encrypted         = true
  tags              = { Name = "migration-source" }
}

resource "aws_ebs_snapshot" "s07" {
  volume_id = coalesce(one(aws_ebs_volume.s07_seed[*].id), "vol-ffffffff")
  tags      = { Name = "pre-migration-backup", Purpose = "old-migration", Scenario = "S07" }

  lifecycle {
    ignore_changes = [volume_id]
  }
}

resource "aws_s3_bucket" "s08" {
  bucket = "build-artifacts-${var.account_id}-${var.region}"
  tags   = { Name = "build-artifacts", Scenario = "S08", Env = "prod" }
}

resource "aws_s3_bucket_versioning" "s08" {
  bucket = aws_s3_bucket.s08.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "s08" {
  bucket                  = aws_s3_bucket.s08.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

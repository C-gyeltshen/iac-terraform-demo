# INTENTIONALLY INSECURE TERRAFORM CONFIGURATION
# This file demonstrates common security misconfigurations
# DO NOT use this in production!

resource "aws_s3_bucket" "insecure_example" {
  bucket = "insecure-example-bucket"

  tags = {
    Name        = "Insecure Example"
    Environment = "dev"
  }
}

# FIXED: Encryption enabled with KMS
resource "aws_kms_key" "s3_key" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true

  tags = {
    Name        = "S3 Encryption Key"
    Environment = "dev"
  }
}

resource "aws_kms_alias" "s3_key_alias" {
  name          = "alias/s3-bucket-key"
  target_key_id = aws_kms_key.s3_key.key_id
}

resource "aws_s3_bucket_server_side_encryption_configuration" "insecure_example" {
  bucket = aws_s3_bucket.insecure_example.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3_key.arn
    }
    bucket_key_enabled = true
  }
}

# FIXED: Versioning enabled for data recovery
resource "aws_s3_bucket_versioning" "insecure_example" {
  bucket = aws_s3_bucket.insecure_example.id
  
  versioning_configuration {
    status = "Enabled"
  }
}

# FIXED: Logging enabled for compliance and audit
resource "aws_s3_bucket_logging" "insecure_example" {
  bucket = aws_s3_bucket.insecure_example.id

  target_bucket = aws_s3_bucket.insecure_example.id
  target_prefix = "log/"
}

# FIXED: Block all public access
resource "aws_s3_bucket_public_access_block" "insecure_example" {
  bucket = aws_s3_bucket.insecure_example.id

  # FIXED: All public access blocked
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ISSUE 5: Overly permissive bucket policy
resource "aws_s3_bucket_policy" "insecure_example" {
  bucket = aws_s3_bucket.insecure_example.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadWriteAccess"
        Effect    = "Allow"
        Principal = "*"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"  # DANGEROUS: Anyone can delete objects!
        ]
        Resource = "${aws_s3_bucket.insecure_example.arn}/*"
      }
    ]
  })
}

# Another bucket - now secured
resource "aws_s3_bucket" "backup_insecure" {
  bucket = "backup-insecure-bucket"

  tags = {
    Name        = "Backup Bucket"
    Environment = "dev"
  }
}

# FIXED: Encryption enabled for backup bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "backup_insecure" {
  bucket = aws_s3_bucket.backup_insecure.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3_key.arn
    }
    bucket_key_enabled = true
  }
}

# FIXED: Block all public access for backup bucket
resource "aws_s3_bucket_public_access_block" "backup_insecure" {
  bucket = aws_s3_bucket.backup_insecure.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# FIXED: Versioning enabled for backup bucket
resource "aws_s3_bucket_versioning" "backup_insecure" {
  bucket = aws_s3_bucket.backup_insecure.id
  
  versioning_configuration {
    status = "Enabled"
  }
}

# FIXED: Logging enabled for backup bucket
resource "aws_s3_bucket_logging" "backup_insecure" {
  bucket = aws_s3_bucket.backup_insecure.id

  target_bucket = aws_s3_bucket.backup_insecure.id
  target_prefix = "log/"
}

# ISSUE 7: No lifecycle policies to manage costs
# ISSUE 8: No MFA delete protection for versioned buckets

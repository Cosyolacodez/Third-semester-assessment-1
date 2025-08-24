terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.8.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  #   access_key = var.access_key
  #   secret_key = var.secret_key
}


resource "aws_s3_bucket" "static-site" {
 bucket = "cosyola-public-bucket"
 force_destroy = true
 region = var.aws_region 
  tags = {
    Name        = "Cosyola-public-bucket"
    Environment = "Dev"
  }
} 


resource "aws_s3_bucket_website_configuration" "static_site_website" {
  bucket = aws_s3_bucket.static-site.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.static-site.id

  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}


resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.static-site.id
  key          = "index.html"
  source       = "${path.module}/index.html"
  content_type = "text/html"
}

resource "aws_s3_object" "error" {
  bucket       = aws_s3_bucket.static-site.id
  key          = "error.html"
  source       = "${path.module}/error.html"
  content_type = "text/html"
}
resource "aws_s3_bucket_policy" "public_read_policy" {
  bucket = aws_s3_bucket.static-site.id
  depends_on = [aws_s3_bucket_public_access_block.public_access]

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid       = "PublicReadGetObject",
        Effect    = "Allow",
        Principal = "*",
        Action    = "s3:GetObject",
        Resource  = "${aws_s3_bucket.static-site.arn}/*"
      }
    ]
  })
}
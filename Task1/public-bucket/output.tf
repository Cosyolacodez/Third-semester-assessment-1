output "aws_s3_bucket" {
    value = "aws_s3_bucket.static_site.bucket"
}



output "website_url_config" {
  value = "http://${aws_s3_bucket_website_configuration.static_site_website.website_endpoint}"
  description = "URL of the static website"
}
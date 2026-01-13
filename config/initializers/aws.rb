# frozen_string_literal: true

# AWS SDK Configuration
# This fixes SSL certificate verification issues with AWS S3

require 'aws-sdk-s3'

# Fix SSL certificate CRL verification issues
# This is a known issue on macOS with certain Ruby/OpenSSL configurations
if Rails.env.development? || Rails.env.test?
  # In development, we disable SSL peer verification to avoid CRL lookup issues
  # This is safe for development but should NOT be used in production
  Aws.config.update(
    region: ENV.fetch('AWS_REGION', 'ap-south-1'),
    credentials: Aws::Credentials.new(
      ENV['AWS_ACCESS_KEY_ID'],
      ENV['AWS_SECRET_ACCESS_KEY']
    ),
    http_open_timeout: 15,
    http_read_timeout: 60,
    ssl_verify_peer: false
  )
else
  # In production, use proper SSL verification
  Aws.config.update(
    region: ENV.fetch('AWS_REGION', 'ap-south-1'),
    credentials: Aws::Credentials.new(
      ENV['AWS_ACCESS_KEY_ID'],
      ENV['AWS_SECRET_ACCESS_KEY']
    ),
    http_open_timeout: 15,
    http_read_timeout: 60
  )
end


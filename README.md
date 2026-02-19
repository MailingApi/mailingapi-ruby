# MailingAPI Ruby SDK

Official Ruby SDK for [MailingAPI](https://mailingapi.com) - Transactional Email Service.

[![Gem Version](https://badge.fury.io/rb/mailingapi.svg)](https://badge.fury.io/rb/mailingapi)
[![Ruby](https://github.com/mailingapi/mailingapi-ruby/workflows/Ruby/badge.svg)](https://github.com/mailingapi/mailingapi-ruby/actions)

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'mailingapi'
```

And then execute:

```bash
bundle install
```

Or install it yourself:

```bash
gem install mailingapi
```

## Requirements

- Ruby 3.0 or higher
- Faraday 1.0 or higher

## Quick Start

```ruby
require 'mailingapi'

# Configure the client
Mailingapi.configure do |config|
  config.api_key = 'ob_live_your_api_key'
end

# Create a client instance
client = Mailingapi.client

# Send an email
response = client.messages.send(
  from: 'sender@yourdomain.com',
  to: 'recipient@example.com',
  subject: 'Hello from MailingAPI!',
  html: '<h1>Hello World</h1><p>This is a test email.</p>'
)

puts "Message sent! ID: #{response['id']}"
```

## Configuration

### Global Configuration

```ruby
Mailingapi.configure do |config|
  config.api_key = 'ob_live_xxx'           # Required: Your API key
  config.base_url = 'https://api.mailingapi.com'  # Optional: API base URL
  config.timeout = 30                       # Optional: Request timeout (seconds)
  config.open_timeout = 10                  # Optional: Connection timeout (seconds)
  config.max_retries = 3                    # Optional: Max retry attempts
  config.retry_delay = 1                    # Optional: Delay between retries (seconds)
  config.debug = false                      # Optional: Enable debug logging
  config.logger = Logger.new(STDOUT)        # Optional: Custom logger
end
```

### Per-Request Configuration

```ruby
# Override API key for specific client
client = Mailingapi.client('ob_test_different_key')

# Override multiple options
client = Mailingapi.client('ob_live_xxx', timeout: 60, debug: true)
```

### Rails Integration

Create an initializer `config/initializers/mailingapi.rb`:

```ruby
Mailingapi.configure do |config|
  config.api_key = Rails.application.credentials.mailingapi_api_key
  config.logger = Rails.logger
  config.debug = Rails.env.development?
end
```

## Sending Emails

### Simple Email

```ruby
client.messages.send(
  from: 'sender@yourdomain.com',
  to: 'recipient@example.com',
  subject: 'Hello!',
  html: '<p>Hello World</p>',
  text: 'Hello World'  # Optional plain text version
)
```

### Email with All Options

```ruby
client.messages.send(
  from: 'sender@yourdomain.com',
  to: ['user1@example.com', 'user2@example.com'],
  subject: 'Important Update',
  html: '<h1>Update</h1><p>Content here...</p>',
  text: 'Update\n\nContent here...',
  from_name: 'Your Company',
  cc: 'cc@example.com',
  bcc: ['bcc1@example.com', 'bcc2@example.com'],
  reply_to: 'support@yourdomain.com',
  headers: {
    'X-Custom-Header' => 'value'
  },
  metadata: {
    order_id: '12345',
    user_id: 'u_abc'
  },
  tags: ['transactional', 'order-confirmation']
)
```

### Using Templates

```ruby
client.messages.send(
  from: 'sender@yourdomain.com',
  to: 'recipient@example.com',
  subject: 'Welcome!',
  template_id: 'tmpl_welcome_email',
  template_data: {
    name: 'John Doe',
    company: 'Acme Inc',
    activation_link: 'https://example.com/activate'
  }
)
```

### Batch Sending

```ruby
client.messages.batch([
  {
    from: 'sender@yourdomain.com',
    to: 'user1@example.com',
    subject: 'Hello User 1',
    html: '<p>Hello User 1</p>'
  },
  {
    from: 'sender@yourdomain.com',
    to: 'user2@example.com',
    subject: 'Hello User 2',
    html: '<p>Hello User 2</p>'
  }
])
```

### Scheduled Emails

```ruby
client.messages.send(
  from: 'sender@yourdomain.com',
  to: 'recipient@example.com',
  subject: 'Scheduled Email',
  html: '<p>This email was scheduled</p>',
  scheduled_at: Time.now + 3600  # Send in 1 hour
)
```

### List Messages

```ruby
# List all messages
messages = client.messages.list

# With pagination
messages = client.messages.list(page: 1, per_page: 50)

# With filters
messages = client.messages.list(
  status: 'delivered',
  from_date: Date.today - 7,
  to_date: Date.today,
  tags: ['transactional']
)

# Get specific message
message = client.messages.get('msg_xxx')

# Cancel scheduled message
client.messages.cancel('msg_xxx')
```

## Managing Domains

### List and Create Domains

```ruby
# List all domains
domains = client.domains.list

# Create a new domain
domain = client.domains.create('yourdomain.com')

# Get domain details (includes DNS records)
domain = client.domains.get('dom_xxx')

# Verify domain (after DNS setup)
result = client.domains.verify('dom_xxx')
```

### Domain Settings

```ruby
# Update domain settings
client.domains.update('dom_xxx',
  click_tracking: true,
  open_tracking: true
)

# Get DNS records
dns_records = client.domains.dns_records('dom_xxx')

# Get domain statistics
stats = client.domains.stats('dom_xxx', from_date: Date.today - 30)

# Delete domain
client.domains.delete('dom_xxx')
```

## Email Templates

### Managing Templates

```ruby
# List templates
templates = client.templates.list
templates = client.templates.list(status: 'active', search: 'welcome')

# Create template
template = client.templates.create(
  'Welcome Email',
  subject: 'Welcome to {{company}}, {{name}}!',
  html: '<h1>Welcome {{name}}</h1><p>Thanks for joining {{company}}!</p>',
  text: 'Welcome {{name}}!\n\nThanks for joining {{company}}!',
  default_data: { company: 'Our Company' }
)

# Get template
template = client.templates.get('tmpl_xxx')

# Update template
client.templates.update('tmpl_xxx',
  html: '<h1>Updated content</h1>'
)

# Preview/render template
preview = client.templates.render('tmpl_xxx', {
  name: 'John',
  company: 'Acme Inc'
})

# Duplicate template
new_template = client.templates.duplicate('tmpl_xxx', 'Welcome Email v2')

# Delete template
client.templates.delete('tmpl_xxx')
```

## Webhooks

### Managing Webhooks

```ruby
# List webhooks
webhooks = client.webhooks.list

# Create webhook
webhook = client.webhooks.create(
  'https://yourapp.com/webhooks/mailingapi',
  ['message.delivered', 'message.bounced', 'message.opened'],
  description: 'Production webhook'
)

# Get webhook
webhook = client.webhooks.get('wh_xxx')

# Update webhook
client.webhooks.update('wh_xxx',
  events: ['message.delivered', 'message.bounced'],
  active: true
)

# Test webhook
client.webhooks.test('wh_xxx', 'message.delivered')

# View delivery history
deliveries = client.webhooks.deliveries('wh_xxx')
deliveries = client.webhooks.deliveries('wh_xxx', status: 'failed')

# Retry failed delivery
client.webhooks.retry_delivery('wh_xxx', 'del_xxx')

# Rotate signing secret
client.webhooks.rotate_secret('wh_xxx')

# Delete webhook
client.webhooks.delete('wh_xxx')
```

### Webhook Events

Available webhook events:
- `message.sent` - Email sent to mail server
- `message.delivered` - Email delivered to recipient
- `message.bounced` - Email bounced
- `message.failed` - Email failed to send
- `message.opened` - Email opened by recipient
- `message.clicked` - Link clicked in email
- `message.complained` - Recipient marked as spam
- `message.unsubscribed` - Recipient unsubscribed
- `domain.verified` - Domain verification successful
- `domain.failed` - Domain verification failed

### Verifying Webhook Signatures

```ruby
# In your Rails controller
class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def mailingapi
    payload = request.raw_post
    signature = request.headers['X-Mailingapi-Signature']
    secret = ENV['MAILINGAPI_WEBHOOK_SECRET']

    unless Mailingapi.client.webhooks.verify_signature(payload, signature, secret)
      head :unauthorized
      return
    end

    event = JSON.parse(payload)

    case event['type']
    when 'message.delivered'
      handle_delivered(event)
    when 'message.bounced'
      handle_bounced(event)
    end

    head :ok
  end

  private

  def handle_delivered(event)
    # Handle delivery confirmation
  end

  def handle_bounced(event)
    # Handle bounce
  end
end
```

## Error Handling

The SDK raises specific errors for different HTTP status codes:

```ruby
begin
  client.messages.send(
    from: 'sender@example.com',
    to: 'recipient@example.com',
    subject: 'Test',
    html: '<p>Test</p>'
  )
rescue Mailingapi::AuthenticationError => e
  # Invalid API key (401)
  puts "Authentication failed: #{e.message}"
rescue Mailingapi::ValidationError => e
  # Invalid request data (422)
  puts "Validation error: #{e.message}"
  puts "Details: #{e.details}"
rescue Mailingapi::RateLimitError => e
  # Too many requests (429)
  puts "Rate limited. Retry after: #{e.retry_after} seconds"
rescue Mailingapi::NotFoundError => e
  # Resource not found (404)
  puts "Not found: #{e.message}"
rescue Mailingapi::ServerError => e
  # Server error (500+)
  puts "Server error: #{e.message}"
rescue Mailingapi::ConnectionError => e
  # Network issues
  puts "Connection error: #{e.message}"
rescue Mailingapi::TimeoutError => e
  # Request timeout
  puts "Timeout: #{e.message}"
rescue Mailingapi::Error => e
  # Generic error
  puts "Error: #{e.message}"
  puts "HTTP Status: #{e.http_status}"
  puts "Error Code: #{e.error_code}"
end
```

## Test Mode

Use test API keys (starting with `ob_test_`) for development:

```ruby
client = Mailingapi.client('ob_test_xxx')

# Check mode
client.test_mode?  # => true
client.live_mode?  # => false
```

Test mode emails are not actually sent but behave identically to live mode.

## Development

After checking out the repo:

```bash
# Install dependencies
bundle install

# Run tests
bundle exec rspec

# Run linter
bundle exec rubocop

# Generate documentation
bundle exec yard doc
```

## Contributing

1. Fork it (https://github.com/mailingapi/mailingapi-ruby/fork)
2. Create your feature branch (`git checkout -b feature/my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin feature/my-new-feature`)
5. Create a new Pull Request

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Support

- Documentation: https://docs.mailingapi.com
- API Reference: https://docs.mailingapi.com/api-reference
- Email: support@mailingapi.com

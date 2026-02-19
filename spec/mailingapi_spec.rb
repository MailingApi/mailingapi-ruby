# frozen_string_literal: true

RSpec.describe Mailingapi do
  it "has a version number" do
    expect(Mailingapi::VERSION).not_to be_nil
  end

  describe ".configure" do
    it "yields configuration object" do
      expect { |b| described_class.configure(&b) }.to yield_with_args(Mailingapi::Configuration)
    end

    it "stores configuration" do
      described_class.configure do |config|
        config.api_key = "ob_test_abc123"
        config.timeout = 60
      end

      expect(described_class.configuration.api_key).to eq("ob_test_abc123")
      expect(described_class.configuration.timeout).to eq(60)
    end
  end

  describe ".client" do
    before do
      described_class.configure do |config|
        config.api_key = "ob_test_abc123"
      end
    end

    it "creates API instance" do
      expect(described_class.client).to be_a(Mailingapi::API)
    end

    it "allows overriding api_key" do
      client = described_class.client("ob_live_xyz789")
      expect(client.config.api_key).to eq("ob_live_xyz789")
    end

    it "allows overriding options" do
      client = described_class.client(nil, timeout: 120)
      expect(client.config.timeout).to eq(120)
    end
  end

  describe ".reset_configuration!" do
    it "resets to defaults" do
      described_class.configure do |config|
        config.api_key = "ob_test_abc123"
        config.timeout = 120
      end

      described_class.reset_configuration!

      expect(described_class.configuration.api_key).to be_nil
      expect(described_class.configuration.timeout).to eq(30)
    end
  end
end

RSpec.describe Mailingapi::Configuration do
  subject(:config) { described_class.new }

  describe "default values" do
    it "has correct defaults" do
      expect(config.api_key).to be_nil
      expect(config.base_url).to eq("https://api.mailingapi.com")
      expect(config.timeout).to eq(30)
      expect(config.open_timeout).to eq(10)
      expect(config.debug).to be(false)
      expect(config.max_retries).to eq(3)
      expect(config.retry_delay).to eq(1)
    end
  end

  describe "#validate!" do
    it "raises error when api_key is missing" do
      expect { config.validate! }.to raise_error(Mailingapi::ConfigurationError, "API key is required")
    end

    it "raises error when api_key is empty" do
      config.api_key = ""
      expect { config.validate! }.to raise_error(Mailingapi::ConfigurationError, "API key is required")
    end

    it "raises error for invalid api_key format" do
      config.api_key = "invalid_key"
      expect { config.validate! }.to raise_error(Mailingapi::ConfigurationError, /Invalid API key format/)
    end

    it "accepts valid test key" do
      config.api_key = "ob_test_abc123"
      expect { config.validate! }.not_to raise_error
    end

    it "accepts valid live key" do
      config.api_key = "ob_live_xyz789"
      expect { config.validate! }.not_to raise_error
    end
  end

  describe "#test_mode?" do
    it "returns true for test key" do
      config.api_key = "ob_test_abc123"
      expect(config.test_mode?).to be(true)
    end

    it "returns false for live key" do
      config.api_key = "ob_live_xyz789"
      expect(config.test_mode?).to be(false)
    end
  end

  describe "#live_mode?" do
    it "returns true for live key" do
      config.api_key = "ob_live_xyz789"
      expect(config.live_mode?).to be(true)
    end

    it "returns false for test key" do
      config.api_key = "ob_test_abc123"
      expect(config.live_mode?).to be(false)
    end
  end
end

RSpec.describe Mailingapi::API do
  let(:client) { create_client }

  describe "#messages" do
    it "returns Messages resource" do
      expect(client.messages).to be_a(Mailingapi::Resources::Messages)
    end

    it "memoizes the resource" do
      expect(client.messages).to be(client.messages)
    end
  end

  describe "#domains" do
    it "returns Domains resource" do
      expect(client.domains).to be_a(Mailingapi::Resources::Domains)
    end
  end

  describe "#templates" do
    it "returns Templates resource" do
      expect(client.templates).to be_a(Mailingapi::Resources::Templates)
    end
  end

  describe "#webhooks" do
    it "returns Webhooks resource" do
      expect(client.webhooks).to be_a(Mailingapi::Resources::Webhooks)
    end
  end

  describe "#test_mode?" do
    it "delegates to config" do
      expect(client.test_mode?).to be(true)
    end
  end

  describe "#live_mode?" do
    it "delegates to config" do
      expect(client.live_mode?).to be(false)
    end
  end
end

RSpec.describe Mailingapi::Client do
  let(:config) do
    c = Mailingapi::Configuration.new
    c.api_key = "ob_test_abc123"
    c
  end
  let(:client) { described_class.new(config) }

  describe "error handling" do
    it "raises BadRequestError on 400" do
      stub_mailingapi_request(:get, "/v1/test", status: 400, response_body: { message: "Bad request" })

      expect { client.get("/v1/test") }.to raise_error(Mailingapi::BadRequestError) do |error|
        expect(error.http_status).to eq(400)
        expect(error.message).to eq("Bad request")
      end
    end

    it "raises AuthenticationError on 401" do
      stub_mailingapi_request(:get, "/v1/test", status: 401, response_body: { message: "Unauthorized" })

      expect { client.get("/v1/test") }.to raise_error(Mailingapi::AuthenticationError)
    end

    it "raises ForbiddenError on 403" do
      stub_mailingapi_request(:get, "/v1/test", status: 403, response_body: { message: "Forbidden" })

      expect { client.get("/v1/test") }.to raise_error(Mailingapi::ForbiddenError)
    end

    it "raises NotFoundError on 404" do
      stub_mailingapi_request(:get, "/v1/test", status: 404, response_body: { message: "Not found" })

      expect { client.get("/v1/test") }.to raise_error(Mailingapi::NotFoundError)
    end

    it "raises ValidationError on 422" do
      stub_mailingapi_request(:post, "/v1/test", status: 422, response_body: {
                                message: "Validation failed",
                                errors: { email: ["is invalid"] }
                              })

      expect { client.post("/v1/test", {}) }.to raise_error(Mailingapi::ValidationError) do |error|
        expect(error.details).to eq({ "email" => ["is invalid"] })
      end
    end

    it "raises RateLimitError on 429" do
      stub_request(:get, "https://api.mailingapi.com/v1/test")
        .to_return(
          status: 429,
          body: { message: "Rate limit exceeded" }.to_json,
          headers: { "Content-Type" => "application/json", "Retry-After" => "60" }
        )

      # Disable retries for this test
      config.max_retries = 0

      expect { client.get("/v1/test") }.to raise_error(Mailingapi::RateLimitError) do |error|
        expect(error.retry_after).to eq(60)
      end
    end

    it "raises ServerError on 500" do
      stub_mailingapi_request(:get, "/v1/test", status: 500, response_body: { message: "Server error" })

      config.max_retries = 0

      expect { client.get("/v1/test") }.to raise_error(Mailingapi::ServerError)
    end
  end

  describe "successful requests" do
    it "returns parsed JSON for GET request" do
      stub_mailingapi_request(:get, "/v1/test", response_body: { data: "value" })

      result = client.get("/v1/test")
      expect(result).to eq({ "data" => "value" })
    end

    it "returns parsed JSON for POST request" do
      stub_mailingapi_request(:post, "/v1/test", response_body: { id: "123" })

      result = client.post("/v1/test", { name: "test" })
      expect(result).to eq({ "id" => "123" })
    end
  end
end

RSpec.describe Mailingapi::Resources::Messages do
  let(:client) { create_client }
  let(:messages) { client.messages }

  describe "#send" do
    it "sends a message successfully" do
      stub_mailingapi_request(:post, "/v1/messages/send", response_body: {
                                id: "msg_123",
                                status: "queued"
                              })

      result = messages.send(
        from: "sender@example.com",
        to: "recipient@example.com",
        subject: "Test",
        html: "<p>Hello</p>"
      )

      expect(result["id"]).to eq("msg_123")
      expect(result["status"]).to eq("queued")
    end

    it "converts single recipient to array" do
      stub = stub_mailingapi_request(:post, "/v1/messages/send", response_body: { id: "msg_123" })

      messages.send(
        from: "sender@example.com",
        to: "recipient@example.com",
        subject: "Test",
        html: "<p>Hello</p>"
      )

      expect(stub).to have_been_requested
    end

    it "supports all optional parameters" do
      stub_mailingapi_request(:post, "/v1/messages/send", response_body: { id: "msg_123" })

      result = messages.send(
        from: "sender@example.com",
        to: ["user1@example.com", "user2@example.com"],
        subject: "Test",
        html: "<p>Hello</p>",
        text: "Hello",
        from_name: "Test Sender",
        cc: "cc@example.com",
        bcc: ["bcc1@example.com", "bcc2@example.com"],
        reply_to: "reply@example.com",
        headers: { "X-Custom" => "value" },
        metadata: { order_id: "123" },
        tags: ["transactional", "welcome"],
        template_id: "tmpl_123",
        template_data: { name: "John" }
      )

      expect(result["id"]).to eq("msg_123")
    end
  end

  describe "#batch" do
    it "sends batch messages" do
      stub_mailingapi_request(:post, "/v1/messages/batch", response_body: {
                                batch_id: "batch_123",
                                message_ids: %w[msg_1 msg_2]
                              })

      result = messages.batch([
                                { from: "sender@example.com", to: "user1@example.com", subject: "Test 1",
                                  html: "<p>1</p>" },
                                { from: "sender@example.com", to: "user2@example.com", subject: "Test 2",
                                  html: "<p>2</p>" }
                              ])

      expect(result["batch_id"]).to eq("batch_123")
      expect(result["message_ids"]).to eq(%w[msg_1 msg_2])
    end
  end

  describe "#list" do
    it "lists messages with pagination" do
      stub_mailingapi_request(:get, "/v1/messages", response_body: {
                                data: [{ id: "msg_1" }, { id: "msg_2" }],
                                meta: { page: 1, total: 100 }
                              })

      result = messages.list(page: 1, per_page: 50)

      expect(result["data"].length).to eq(2)
    end

    it "supports filtering" do
      stub_mailingapi_request(:get, "/v1/messages", response_body: { data: [] })

      messages.list(status: "delivered", to: "user@example.com")
    end
  end

  describe "#get" do
    it "retrieves a message by ID" do
      stub_mailingapi_request(:get, "/v1/messages/msg_123", response_body: {
                                id: "msg_123",
                                status: "delivered"
                              })

      result = messages.get("msg_123")

      expect(result["id"]).to eq("msg_123")
    end
  end

  describe "#cancel" do
    it "cancels a scheduled message" do
      stub_mailingapi_request(:post, "/v1/messages/msg_123/cancel", response_body: {
                                id: "msg_123",
                                status: "cancelled"
                              })

      result = messages.cancel("msg_123")

      expect(result["status"]).to eq("cancelled")
    end
  end
end

RSpec.describe Mailingapi::Resources::Domains do
  let(:client) { create_client }
  let(:domains) { client.domains }

  describe "#list" do
    it "lists domains" do
      stub_mailingapi_request(:get, "/v1/domains", response_body: {
                                data: [{ id: "dom_1", name: "example.com" }]
                              })

      result = domains.list

      expect(result["data"].first["name"]).to eq("example.com")
    end
  end

  describe "#create" do
    it "creates a domain" do
      stub_mailingapi_request(:post, "/v1/domains", response_body: {
                                id: "dom_123",
                                name: "example.com",
                                status: "pending"
                              })

      result = domains.create("example.com")

      expect(result["id"]).to eq("dom_123")
      expect(result["status"]).to eq("pending")
    end
  end

  describe "#verify" do
    it "triggers verification" do
      stub_mailingapi_request(:post, "/v1/domains/dom_123/verify", response_body: {
                                id: "dom_123",
                                status: "verified"
                              })

      result = domains.verify("dom_123")

      expect(result["status"]).to eq("verified")
    end
  end

  describe "#delete" do
    it "deletes a domain" do
      stub_mailingapi_request(:delete, "/v1/domains/dom_123", response_body: {
                                deleted: true
                              })

      result = domains.delete("dom_123")

      expect(result["deleted"]).to be(true)
    end
  end
end

RSpec.describe Mailingapi::Resources::Templates do
  let(:client) { create_client }
  let(:templates) { client.templates }

  describe "#create" do
    it "creates a template" do
      stub_mailingapi_request(:post, "/v1/templates", response_body: {
                                id: "tmpl_123",
                                name: "Welcome Email"
                              })

      result = templates.create("Welcome Email", subject: "Welcome!", html: "<p>Hello</p>")

      expect(result["id"]).to eq("tmpl_123")
    end
  end

  describe "#render" do
    it "renders template preview" do
      stub_mailingapi_request(:post, "/v1/templates/tmpl_123/render", response_body: {
                                html: "<p>Hello John</p>",
                                subject: "Welcome, John!"
                              })

      result = templates.render("tmpl_123", { name: "John" })

      expect(result["html"]).to include("John")
    end
  end
end

RSpec.describe Mailingapi::Resources::Webhooks do
  let(:client) { create_client }
  let(:webhooks) { client.webhooks }

  describe "#create" do
    it "creates a webhook" do
      stub_mailingapi_request(:post, "/v1/webhooks", response_body: {
                                id: "wh_123",
                                url: "https://example.com/webhook",
                                events: ["message.delivered"]
                              })

      result = webhooks.create("https://example.com/webhook", ["message.delivered"])

      expect(result["id"]).to eq("wh_123")
    end
  end

  describe "#verify_signature" do
    let(:secret) { "whsec_test123" }
    let(:payload) { '{"event":"message.delivered"}' }
    let(:timestamp) { Time.now.to_i }

    it "verifies valid signature" do
      signed_payload = "#{timestamp}.#{payload}"
      signature = OpenSSL::HMAC.hexdigest("SHA256", secret, signed_payload)
      header = "t=#{timestamp},v1=#{signature}"

      expect(webhooks.verify_signature(payload, header, secret)).to be(true)
    end

    it "rejects invalid signature" do
      header = "t=#{timestamp},v1=invalid_signature"

      expect(webhooks.verify_signature(payload, header, secret)).to be(false)
    end

    it "rejects expired timestamp" do
      old_timestamp = Time.now.to_i - 400
      signed_payload = "#{old_timestamp}.#{payload}"
      signature = OpenSSL::HMAC.hexdigest("SHA256", secret, signed_payload)
      header = "t=#{old_timestamp},v1=#{signature}"

      expect(webhooks.verify_signature(payload, header, secret, tolerance: 300)).to be(false)
    end

    it "returns false for nil values" do
      expect(webhooks.verify_signature(nil, "header", secret)).to be(false)
      expect(webhooks.verify_signature(payload, nil, secret)).to be(false)
      expect(webhooks.verify_signature(payload, "header", nil)).to be(false)
    end
  end

  describe "#test" do
    it "sends test webhook" do
      stub_mailingapi_request(:post, "/v1/webhooks/wh_123/test", response_body: {
                                success: true
                              })

      result = webhooks.test("wh_123")

      expect(result["success"]).to be(true)
    end
  end
end

# frozen_string_literal: true

module Mailingapi
  module Resources
    class Webhooks
      # Available webhook event types
      EVENTS = %w[
        message.sent
        message.delivered
        message.bounced
        message.failed
        message.opened
        message.clicked
        message.complained
        message.unsubscribed
        domain.verified
        domain.failed
      ].freeze

      def initialize(client)
        @client = client
      end

      # List all webhooks
      #
      # @param options [Hash] Pagination options
      # @option options [Integer] :page Page number (default: 1)
      # @option options [Integer] :per_page Items per page (default: 20, max: 100)
      # @option options [Boolean] :active Filter by active status
      # @return [Hash] Paginated list of webhooks
      #
      # @example List all webhooks
      #   client.webhooks.list
      #
      # @example List active webhooks only
      #   client.webhooks.list(active: true)
      def list(**options)
        params = {}

        params[:page] = options[:page] if options[:page]
        params[:per_page] = options[:per_page] if options[:per_page]
        params[:active] = options[:active] if options.key?(:active)

        @client.get("/v1/webhooks", params)
      end

      # Get a specific webhook by ID
      #
      # @param id [String] Webhook ID
      # @return [Hash] Webhook details
      #
      # @example Get webhook details
      #   client.webhooks.get("wh_xxx")
      def get(id)
        @client.get("/v1/webhooks/#{id}")
      end

      # Create a new webhook
      #
      # @param url [String] Webhook endpoint URL
      # @param events [Array<String>] Event types to subscribe to
      # @param options [Hash] Additional options
      # @option options [String] :description Webhook description
      # @option options [String] :secret Signing secret for payload verification
      # @option options [Boolean] :active Whether webhook is active (default: true)
      # @option options [Hash] :headers Custom headers to include in webhook requests
      # @return [Hash] Created webhook with signing secret
      #
      # @example Create a webhook for delivery events
      #   client.webhooks.create(
      #     "https://myapp.com/webhooks/mailingapi",
      #     ["message.delivered", "message.bounced"]
      #   )
      #
      # @example Create with custom headers
      #   client.webhooks.create(
      #     "https://myapp.com/webhooks/mailingapi",
      #     ["message.delivered"],
      #     headers: { "X-Custom-Header" => "value" }
      #   )
      def create(url, events, **options)
        body = {
          url: url,
          events: Array(events)
        }

        body[:description] = options[:description] if options[:description]
        body[:secret] = options[:secret] if options[:secret]
        body[:active] = options[:active] if options.key?(:active)
        body[:headers] = options[:headers] if options[:headers]

        @client.post("/v1/webhooks", body)
      end

      # Update a webhook
      #
      # @param id [String] Webhook ID
      # @param options [Hash] Fields to update
      # @option options [String] :url Webhook endpoint URL
      # @option options [Array<String>] :events Event types to subscribe to
      # @option options [String] :description Webhook description
      # @option options [Boolean] :active Whether webhook is active
      # @option options [Hash] :headers Custom headers
      # @return [Hash] Updated webhook
      #
      # @example Update webhook URL
      #   client.webhooks.update("wh_xxx", url: "https://newurl.com/webhook")
      #
      # @example Disable webhook
      #   client.webhooks.update("wh_xxx", active: false)
      def update(id, **options)
        body = {}

        body[:url] = options[:url] if options[:url]
        body[:events] = Array(options[:events]) if options[:events]
        body[:description] = options[:description] if options[:description]
        body[:active] = options[:active] if options.key?(:active)
        body[:headers] = options[:headers] if options[:headers]

        @client.patch("/v1/webhooks/#{id}", body)
      end

      # Delete a webhook
      #
      # @param id [String] Webhook ID
      # @return [Hash] Deletion confirmation
      #
      # @example Delete webhook
      #   client.webhooks.delete("wh_xxx")
      def delete(id)
        @client.delete("/v1/webhooks/#{id}")
      end

      # Rotate webhook signing secret
      #
      # @param id [String] Webhook ID
      # @return [Hash] Webhook with new signing secret
      #
      # @example Rotate secret
      #   client.webhooks.rotate_secret("wh_xxx")
      def rotate_secret(id)
        @client.post("/v1/webhooks/#{id}/rotate-secret")
      end

      # Test a webhook by sending a test event
      #
      # @param id [String] Webhook ID
      # @param event_type [String] Event type to test (default: "message.delivered")
      # @return [Hash] Test result
      #
      # @example Test webhook
      #   client.webhooks.test("wh_xxx")
      #
      # @example Test with specific event
      #   client.webhooks.test("wh_xxx", "message.bounced")
      def test(id, event_type = "message.delivered")
        @client.post("/v1/webhooks/#{id}/test", { event_type: event_type })
      end

      # Get webhook delivery history
      #
      # @param id [String] Webhook ID
      # @param options [Hash] Pagination options
      # @option options [Integer] :page Page number (default: 1)
      # @option options [Integer] :per_page Items per page (default: 20, max: 100)
      # @option options [String] :status Filter by status (success, failed)
      # @return [Hash] Paginated list of webhook deliveries
      #
      # @example Get delivery history
      #   client.webhooks.deliveries("wh_xxx")
      #
      # @example Get failed deliveries
      #   client.webhooks.deliveries("wh_xxx", status: "failed")
      def deliveries(id, **options)
        params = {}

        params[:page] = options[:page] if options[:page]
        params[:per_page] = options[:per_page] if options[:per_page]
        params[:status] = options[:status] if options[:status]

        @client.get("/v1/webhooks/#{id}/deliveries", params)
      end

      # Retry a failed webhook delivery
      #
      # @param webhook_id [String] Webhook ID
      # @param delivery_id [String] Delivery ID
      # @return [Hash] Retry result
      #
      # @example Retry failed delivery
      #   client.webhooks.retry_delivery("wh_xxx", "del_xxx")
      def retry_delivery(webhook_id, delivery_id)
        @client.post("/v1/webhooks/#{webhook_id}/deliveries/#{delivery_id}/retry")
      end

      # Verify webhook signature
      #
      # @param payload [String] Raw request body
      # @param signature [String] Signature from X-Mailingapi-Signature header
      # @param secret [String] Webhook signing secret
      # @param tolerance [Integer] Maximum age of signature in seconds (default: 300)
      # @return [Boolean] True if signature is valid
      #
      # @example Verify webhook in Rails controller
      #   def webhook
      #     payload = request.raw_post
      #     signature = request.headers["X-Mailingapi-Signature"]
      #
      #     if Mailingapi.webhooks.verify_signature(payload, signature, ENV["WEBHOOK_SECRET"])
      #       # Process webhook
      #     else
      #       head :unauthorized
      #     end
      #   end
      def verify_signature(payload, signature, secret, tolerance: 300)
        return false if payload.nil? || signature.nil? || secret.nil?

        # Parse signature header (format: t=timestamp,v1=signature)
        parts = signature.split(",").map { |p| p.split("=", 2) }.to_h
        timestamp = parts["t"]&.to_i
        expected_sig = parts["v1"]

        return false if timestamp.nil? || expected_sig.nil?

        # Check timestamp tolerance
        return false if (Time.now.to_i - timestamp).abs > tolerance

        # Compute expected signature
        signed_payload = "#{timestamp}.#{payload}"
        computed_sig = OpenSSL::HMAC.hexdigest("SHA256", secret, signed_payload)

        # Constant-time comparison
        secure_compare(computed_sig, expected_sig)
      end

      private

      def secure_compare(a, b)
        return false unless a.bytesize == b.bytesize

        l = a.unpack("C*")
        res = 0
        b.each_byte { |byte| res |= byte ^ l.shift }
        res.zero?
      end
    end
  end
end

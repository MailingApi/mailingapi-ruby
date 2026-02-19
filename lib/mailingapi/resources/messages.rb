# frozen_string_literal: true

module Mailingapi
  module Resources
    class Messages
      def initialize(client)
        @client = client
      end

      # Send a single email message
      #
      # @param from [String] Sender email address
      # @param to [String, Array<String>] Recipient email address(es)
      # @param subject [String] Email subject
      # @param options [Hash] Additional options
      # @option options [String] :html HTML body content
      # @option options [String] :text Plain text body content
      # @option options [String] :from_name Sender display name
      # @option options [Array<String>] :cc CC recipients
      # @option options [Array<String>] :bcc BCC recipients
      # @option options [String] :reply_to Reply-to email address
      # @option options [Hash] :headers Custom email headers
      # @option options [Array<Hash>] :attachments File attachments
      # @option options [Hash] :metadata Custom metadata
      # @option options [Array<String>] :tags Message tags
      # @option options [String] :template_id Template ID to use
      # @option options [Hash] :template_data Template variables
      # @option options [DateTime] :scheduled_at Schedule send time
      # @return [Hash] API response with message ID
      #
      # @example Send a simple email
      #   client.messages.send(
      #     from: "sender@example.com",
      #     to: "recipient@example.com",
      #     subject: "Hello",
      #     html: "<h1>Hello World</h1>"
      #   )
      #
      # @example Send with template
      #   client.messages.send(
      #     from: "sender@example.com",
      #     to: "recipient@example.com",
      #     subject: "Welcome!",
      #     template_id: "tmpl_xxx",
      #     template_data: { name: "John" }
      #   )
      def send(from:, to:, subject:, **options)
        body = {
          from: from,
          to: Array(to),
          subject: subject
        }

        # Add optional fields
        body[:html] = options[:html] if options[:html]
        body[:text] = options[:text] if options[:text]
        body[:from_name] = options[:from_name] if options[:from_name]
        body[:cc] = Array(options[:cc]) if options[:cc]
        body[:bcc] = Array(options[:bcc]) if options[:bcc]
        body[:reply_to] = options[:reply_to] if options[:reply_to]
        body[:headers] = options[:headers] if options[:headers]
        body[:attachments] = options[:attachments] if options[:attachments]
        body[:metadata] = options[:metadata] if options[:metadata]
        body[:tags] = Array(options[:tags]) if options[:tags]
        body[:template_id] = options[:template_id] if options[:template_id]
        body[:template_data] = options[:template_data] if options[:template_data]
        body[:scheduled_at] = format_datetime(options[:scheduled_at]) if options[:scheduled_at]

        @client.post("/v1/messages/send", body)
      end

      # Send multiple emails in a batch
      #
      # @param messages [Array<Hash>] Array of message objects
      # @return [Hash] API response with batch ID and message IDs
      #
      # @example Send batch emails
      #   client.messages.batch([
      #     { from: "sender@example.com", to: "user1@example.com", subject: "Hello 1", html: "<p>Hi</p>" },
      #     { from: "sender@example.com", to: "user2@example.com", subject: "Hello 2", html: "<p>Hi</p>" }
      #   ])
      def batch(messages)
        formatted_messages = messages.map do |msg|
          formatted = {
            from: msg[:from],
            to: Array(msg[:to]),
            subject: msg[:subject]
          }

          formatted[:html] = msg[:html] if msg[:html]
          formatted[:text] = msg[:text] if msg[:text]
          formatted[:from_name] = msg[:from_name] if msg[:from_name]
          formatted[:cc] = Array(msg[:cc]) if msg[:cc]
          formatted[:bcc] = Array(msg[:bcc]) if msg[:bcc]
          formatted[:reply_to] = msg[:reply_to] if msg[:reply_to]
          formatted[:headers] = msg[:headers] if msg[:headers]
          formatted[:attachments] = msg[:attachments] if msg[:attachments]
          formatted[:metadata] = msg[:metadata] if msg[:metadata]
          formatted[:tags] = Array(msg[:tags]) if msg[:tags]
          formatted[:template_id] = msg[:template_id] if msg[:template_id]
          formatted[:template_data] = msg[:template_data] if msg[:template_data]
          formatted[:scheduled_at] = format_datetime(msg[:scheduled_at]) if msg[:scheduled_at]

          formatted
        end

        @client.post("/v1/messages/batch", { messages: formatted_messages })
      end

      # List sent messages with pagination and filtering
      #
      # @param options [Hash] Filter and pagination options
      # @option options [Integer] :page Page number (default: 1)
      # @option options [Integer] :per_page Items per page (default: 20, max: 100)
      # @option options [String] :status Filter by status (queued, sent, delivered, bounced, failed)
      # @option options [String] :to Filter by recipient email
      # @option options [String] :from Filter by sender email
      # @option options [String] :domain_id Filter by domain ID
      # @option options [DateTime] :from_date Filter by date range start
      # @option options [DateTime] :to_date Filter by date range end
      # @option options [Array<String>] :tags Filter by tags
      # @return [Hash] Paginated list of messages
      #
      # @example List recent messages
      #   client.messages.list(page: 1, per_page: 50)
      #
      # @example Filter by status
      #   client.messages.list(status: "delivered", from_date: Date.today - 7)
      def list(**options)
        params = {}

        params[:page] = options[:page] if options[:page]
        params[:per_page] = options[:per_page] if options[:per_page]
        params[:status] = options[:status] if options[:status]
        params[:to] = options[:to] if options[:to]
        params[:from] = options[:from] if options[:from]
        params[:domain_id] = options[:domain_id] if options[:domain_id]
        params[:from_date] = format_datetime(options[:from_date]) if options[:from_date]
        params[:to_date] = format_datetime(options[:to_date]) if options[:to_date]
        params[:tags] = Array(options[:tags]).join(",") if options[:tags]

        @client.get("/v1/messages", params)
      end

      # Get a specific message by ID
      #
      # @param id [String] Message ID
      # @return [Hash] Message details
      #
      # @example Get message details
      #   client.messages.get("msg_xxx")
      def get(id)
        @client.get("/v1/messages/#{id}")
      end

      # Cancel a scheduled message
      #
      # @param id [String] Message ID
      # @return [Hash] Cancellation result
      #
      # @example Cancel a scheduled message
      #   client.messages.cancel("msg_xxx")
      def cancel(id)
        @client.post("/v1/messages/#{id}/cancel")
      end

      private

      def format_datetime(value)
        return nil if value.nil?
        return value if value.is_a?(String)

        value.respond_to?(:iso8601) ? value.iso8601 : value.to_s
      end
    end
  end
end

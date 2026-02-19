# frozen_string_literal: true

module Mailingapi
  module Resources
    class Domains
      def initialize(client)
        @client = client
      end

      # List all domains
      #
      # @param options [Hash] Pagination options
      # @option options [Integer] :page Page number (default: 1)
      # @option options [Integer] :per_page Items per page (default: 20, max: 100)
      # @option options [String] :status Filter by status (pending, verified, failed)
      # @return [Hash] Paginated list of domains
      #
      # @example List all domains
      #   client.domains.list
      #
      # @example List verified domains
      #   client.domains.list(status: "verified")
      def list(**options)
        params = {}

        params[:page] = options[:page] if options[:page]
        params[:per_page] = options[:per_page] if options[:per_page]
        params[:status] = options[:status] if options[:status]

        @client.get("/v1/domains", params)
      end

      # Get a specific domain by ID
      #
      # @param id [String] Domain ID
      # @return [Hash] Domain details including DNS records
      #
      # @example Get domain details
      #   client.domains.get("dom_xxx")
      def get(id)
        @client.get("/v1/domains/#{id}")
      end

      # Create a new domain
      #
      # @param name [String] Domain name (e.g., "example.com")
      # @param options [Hash] Additional options
      # @option options [String] :return_path Custom return path subdomain
      # @option options [Hash] :settings Domain settings
      # @return [Hash] Created domain with DNS records to configure
      #
      # @example Create a domain
      #   client.domains.create("example.com")
      #
      # @example Create with custom return path
      #   client.domains.create("example.com", return_path: "bounce")
      def create(name, **options)
        body = { name: name }

        body[:return_path] = options[:return_path] if options[:return_path]
        body[:settings] = options[:settings] if options[:settings]

        @client.post("/v1/domains", body)
      end

      # Verify domain DNS configuration
      #
      # @param id [String] Domain ID
      # @return [Hash] Verification result with DNS status
      #
      # @example Verify domain
      #   client.domains.verify("dom_xxx")
      def verify(id)
        @client.post("/v1/domains/#{id}/verify")
      end

      # Update domain settings
      #
      # @param id [String] Domain ID
      # @param options [Hash] Settings to update
      # @option options [String] :return_path Custom return path subdomain
      # @option options [Hash] :settings Domain settings
      # @option options [Boolean] :click_tracking Enable click tracking
      # @option options [Boolean] :open_tracking Enable open tracking
      # @return [Hash] Updated domain
      #
      # @example Update domain settings
      #   client.domains.update("dom_xxx", click_tracking: true, open_tracking: true)
      def update(id, **options)
        body = {}

        body[:return_path] = options[:return_path] if options[:return_path]
        body[:settings] = options[:settings] if options[:settings]
        body[:click_tracking] = options[:click_tracking] if options.key?(:click_tracking)
        body[:open_tracking] = options[:open_tracking] if options.key?(:open_tracking)

        @client.patch("/v1/domains/#{id}", body)
      end

      # Delete a domain
      #
      # @param id [String] Domain ID
      # @return [Hash] Deletion confirmation
      #
      # @example Delete domain
      #   client.domains.delete("dom_xxx")
      def delete(id)
        @client.delete("/v1/domains/#{id}")
      end

      # Get domain DNS records
      #
      # @param id [String] Domain ID
      # @return [Hash] DNS records configuration
      #
      # @example Get DNS records
      #   client.domains.dns_records("dom_xxx")
      def dns_records(id)
        @client.get("/v1/domains/#{id}/dns-records")
      end

      # Get domain statistics
      #
      # @param id [String] Domain ID
      # @param options [Hash] Filter options
      # @option options [DateTime] :from_date Start date
      # @option options [DateTime] :to_date End date
      # @return [Hash] Domain statistics
      #
      # @example Get domain stats
      #   client.domains.stats("dom_xxx", from_date: Date.today - 30)
      def stats(id, **options)
        params = {}

        params[:from_date] = format_datetime(options[:from_date]) if options[:from_date]
        params[:to_date] = format_datetime(options[:to_date]) if options[:to_date]

        @client.get("/v1/domains/#{id}/stats", params)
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

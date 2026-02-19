# frozen_string_literal: true

require "openssl"

require_relative "mailingapi/version"
require_relative "mailingapi/errors"
require_relative "mailingapi/configuration"
require_relative "mailingapi/client"
require_relative "mailingapi/resources/messages"
require_relative "mailingapi/resources/domains"
require_relative "mailingapi/resources/templates"
require_relative "mailingapi/resources/webhooks"

module Mailingapi
  class << self
    attr_accessor :configuration

    # Configure the Mailingapi SDK
    #
    # @yield [Configuration] configuration object
    #
    # @example Configure with API key
    #   Mailingapi.configure do |config|
    #     config.api_key = "ob_live_xxx"
    #   end
    #
    # @example Full configuration
    #   Mailingapi.configure do |config|
    #     config.api_key = "ob_live_xxx"
    #     config.timeout = 60
    #     config.debug = true
    #     config.logger = Rails.logger
    #   end
    def configure
      self.configuration ||= Configuration.new
      yield(configuration) if block_given?
      configuration
    end

    # Create a new Mailingapi client
    #
    # @param api_key [String] API key (optional if configured globally)
    # @param options [Hash] Additional configuration options
    # @return [Mailingapi::API] API client instance
    #
    # @example Using global configuration
    #   client = Mailingapi.client
    #
    # @example With inline API key
    #   client = Mailingapi.client("ob_live_xxx")
    #
    # @example With options
    #   client = Mailingapi.client("ob_live_xxx", timeout: 60)
    def client(api_key = nil, **options)
      API.new(api_key, **options)
    end

    # Reset configuration to defaults
    def reset_configuration!
      self.configuration = Configuration.new
    end
  end

  # Main API client class providing access to all resources
  class API
    attr_reader :config, :http_client

    # Initialize a new API client
    #
    # @param api_key [String] API key (optional if configured globally)
    # @param options [Hash] Configuration options to override
    def initialize(api_key = nil, **options)
      @config = build_config(api_key, options)
      @http_client = Client.new(@config)
    end

    # Access Messages resource
    # @return [Resources::Messages]
    def messages
      @messages ||= Resources::Messages.new(@http_client)
    end

    # Access Domains resource
    # @return [Resources::Domains]
    def domains
      @domains ||= Resources::Domains.new(@http_client)
    end

    # Access Templates resource
    # @return [Resources::Templates]
    def templates
      @templates ||= Resources::Templates.new(@http_client)
    end

    # Access Webhooks resource
    # @return [Resources::Webhooks]
    def webhooks
      @webhooks ||= Resources::Webhooks.new(@http_client)
    end

    # Check if using test mode
    # @return [Boolean]
    def test_mode?
      @config.test_mode?
    end

    # Check if using live mode
    # @return [Boolean]
    def live_mode?
      @config.live_mode?
    end

    private

    def build_config(api_key, options)
      config = Mailingapi.configuration&.dup || Configuration.new

      config.api_key = api_key if api_key
      options.each { |key, value| config.send("#{key}=", value) if config.respond_to?("#{key}=") }

      config
    end
  end
end

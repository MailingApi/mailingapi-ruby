# frozen_string_literal: true

module Mailingapi
  class Configuration
    # API key for authentication (format: ob_live_xxx or ob_test_xxx)
    attr_accessor :api_key

    # Base URL for API requests
    attr_accessor :base_url

    # Request timeout in seconds
    attr_accessor :timeout

    # Open timeout in seconds
    attr_accessor :open_timeout

    # Custom logger instance
    attr_accessor :logger

    # Enable debug logging
    attr_accessor :debug

    # Custom Faraday adapter
    attr_accessor :adapter

    # Retry configuration
    attr_accessor :max_retries
    attr_accessor :retry_delay

    def initialize
      @api_key = nil
      @base_url = "https://api.mailingapi.com"
      @timeout = 30
      @open_timeout = 10
      @logger = nil
      @debug = false
      @adapter = Faraday.default_adapter
      @max_retries = 3
      @retry_delay = 1
    end

    # Validates the configuration
    # @raise [ConfigurationError] if configuration is invalid
    def validate!
      raise ConfigurationError, "API key is required" if api_key.nil? || api_key.empty?
      raise ConfigurationError, "Base URL is required" if base_url.nil? || base_url.empty?

      unless api_key.match?(/\Aob_(live|test)_[a-zA-Z0-9]+\z/)
        raise ConfigurationError, "Invalid API key format. Expected: ob_live_xxx or ob_test_xxx"
      end

      true
    end

    # Returns true if using test API key
    def test_mode?
      api_key&.start_with?("ob_test_")
    end

    # Returns true if using live API key
    def live_mode?
      api_key&.start_with?("ob_live_")
    end
  end
end

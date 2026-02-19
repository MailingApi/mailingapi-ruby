# frozen_string_literal: true

require "faraday"
require "json"

module Mailingapi
  class Client
    attr_reader :config

    def initialize(config)
      @config = config
      @config.validate!
    end

    # Performs a GET request
    # @param path [String] API endpoint path
    # @param params [Hash] Query parameters
    # @return [Hash] Parsed JSON response
    def get(path, params = {})
      request(:get, path, params)
    end

    # Performs a POST request
    # @param path [String] API endpoint path
    # @param body [Hash] Request body
    # @return [Hash] Parsed JSON response
    def post(path, body = {})
      request(:post, path, body)
    end

    # Performs a PUT request
    # @param path [String] API endpoint path
    # @param body [Hash] Request body
    # @return [Hash] Parsed JSON response
    def put(path, body = {})
      request(:put, path, body)
    end

    # Performs a PATCH request
    # @param path [String] API endpoint path
    # @param body [Hash] Request body
    # @return [Hash] Parsed JSON response
    def patch(path, body = {})
      request(:patch, path, body)
    end

    # Performs a DELETE request
    # @param path [String] API endpoint path
    # @param params [Hash] Query parameters
    # @return [Hash] Parsed JSON response
    def delete(path, params = {})
      request(:delete, path, params)
    end

    private

    def connection
      @connection ||= Faraday.new(url: config.base_url) do |conn|
        conn.headers["Authorization"] = "Bearer #{config.api_key}"
        conn.headers["Content-Type"] = "application/json"
        conn.headers["Accept"] = "application/json"
        conn.headers["User-Agent"] = "mailingapi-ruby/#{Mailingapi::VERSION}"

        conn.options.timeout = config.timeout
        conn.options.open_timeout = config.open_timeout

        conn.request :json
        conn.response :json, content_type: /\bjson$/
        conn.response :logger, config.logger, bodies: true if config.debug && config.logger

        conn.adapter config.adapter
      end
    end

    def request(method, path, data = {})
      retries = 0

      begin
        response = case method
                   when :get, :delete
                     connection.send(method, path, data)
                   when :post, :put, :patch
                     connection.send(method, path, data)
                   end

        handle_response(response)
      rescue Faraday::TimeoutError => e
        raise TimeoutError, "Request timed out: #{e.message}"
      rescue Faraday::ConnectionFailed => e
        raise ConnectionError, "Connection failed: #{e.message}"
      rescue RateLimitError, ServerError => e
        retries += 1
        if retries <= config.max_retries
          sleep_time = e.is_a?(RateLimitError) && e.retry_after ? e.retry_after : config.retry_delay * retries
          sleep(sleep_time)
          retry
        end
        raise
      end
    end

    def handle_response(response)
      case response.status
      when 200..299
        response.body
      when 400
        raise_error(BadRequestError, response)
      when 401
        raise_error(AuthenticationError, response)
      when 403
        raise_error(ForbiddenError, response)
      when 404
        raise_error(NotFoundError, response)
      when 422
        raise_error(ValidationError, response)
      when 429
        raise_rate_limit_error(response)
      when 500..599
        raise_error(ServerError, response)
      else
        raise_error(Error, response)
      end
    end

    def raise_error(error_class, response)
      body = response.body || {}
      message = body["message"] || body["error"] || "Unknown error"
      error_code = body["code"] || body["error_code"]
      details = body["details"] || body["errors"]

      raise error_class.new(
        message,
        http_status: response.status,
        error_code: error_code,
        details: details
      )
    end

    def raise_rate_limit_error(response)
      body = response.body || {}
      message = body["message"] || "Rate limit exceeded"
      retry_after = response.headers["Retry-After"]&.to_i

      raise RateLimitError.new(
        message,
        http_status: response.status,
        error_code: body["code"],
        details: body["details"],
        retry_after: retry_after
      )
    end
  end
end

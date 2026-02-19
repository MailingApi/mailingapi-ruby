# frozen_string_literal: true

module Mailingapi
  # Base error class for all Mailingapi errors
  class Error < StandardError
    attr_reader :http_status, :error_code, :details

    def initialize(message = nil, http_status: nil, error_code: nil, details: nil)
      @http_status = http_status
      @error_code = error_code
      @details = details
      super(message)
    end
  end

  # Raised when API returns 400 Bad Request
  class BadRequestError < Error; end

  # Raised when API returns 401 Unauthorized
  class AuthenticationError < Error; end

  # Raised when API returns 403 Forbidden
  class ForbiddenError < Error; end

  # Raised when API returns 404 Not Found
  class NotFoundError < Error; end

  # Raised when API returns 422 Unprocessable Entity
  class ValidationError < Error; end

  # Raised when API returns 429 Too Many Requests
  class RateLimitError < Error
    attr_reader :retry_after

    def initialize(message = nil, http_status: nil, error_code: nil, details: nil, retry_after: nil)
      @retry_after = retry_after
      super(message, http_status: http_status, error_code: error_code, details: details)
    end
  end

  # Raised when API returns 500+ Server Error
  class ServerError < Error; end

  # Raised when there's a network/connection issue
  class ConnectionError < Error; end

  # Raised when request times out
  class TimeoutError < Error; end

  # Raised when configuration is invalid
  class ConfigurationError < Error; end
end

# frozen_string_literal: true

require "simplecov"
SimpleCov.start do
  add_filter "/spec/"
  add_group "Resources", "lib/mailingapi/resources"
  add_group "Core", "lib/mailingapi"
end

require "mailingapi"
require "webmock/rspec"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.filter_run_when_matching :focus
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!
  config.warnings = true

  config.default_formatter = "doc" if config.files_to_run.one?

  config.order = :random
  Kernel.srand config.seed

  config.before(:each) do
    Mailingapi.reset_configuration!
  end
end

# Helper to stub API requests
def stub_mailingapi_request(method, path, response_body: {}, status: 200, request_body: nil)
  stub = stub_request(method, "https://api.mailingapi.com#{path}")
  stub = stub.with(body: request_body) if request_body
  stub.to_return(
    status: status,
    body: response_body.to_json,
    headers: { "Content-Type" => "application/json" }
  )
end

# Helper to create configured client
def create_client(api_key: "ob_test_abc123")
  Mailingapi.configure do |config|
    config.api_key = api_key
  end
  Mailingapi.client
end

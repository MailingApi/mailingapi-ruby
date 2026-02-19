# frozen_string_literal: true

require_relative "lib/mailingapi/version"

Gem::Specification.new do |spec|
  spec.name = "mailingapi"
  spec.version = Mailingapi::VERSION
  spec.authors = ["MailingAPI"]
  spec.email = ["support@mailingapi.com"]

  spec.summary = "Ruby SDK for MailingAPI - Transactional Email Service"
  spec.description = "Official Ruby SDK for MailingAPI. Send transactional emails, manage domains, templates, and webhooks with a simple, intuitive API."
  spec.homepage = "https://github.com/mailingapi/mailingapi-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/mailingapi/mailingapi-ruby"
  spec.metadata["changelog_uri"] = "https://github.com/mailingapi/mailingapi-ruby/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "https://docs.mailingapi.com/sdks/ruby"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 1.0", "< 3.0"
  spec.add_dependency "faraday-multipart", "~> 1.0"
end

# frozen_string_literal: true

require_relative "lib/arquivix_notas/version"

Gem::Specification.new do |spec|
  spec.name = "arquivix-notas"
  spec.version = ArquivixNotas::VERSION
  spec.authors = ["Arquivix"]
  spec.email = ["support@notas.arquivix.com"]

  spec.summary = "Ruby SDK for the Arquivix NFS-e API: issue Brazilian service invoices."
  spec.description = "A stdlib-only (net/http) Ruby client for the Arquivix NFS-e " \
                     "electronic invoicing API: companies, certificates, invoices, " \
                     "webhooks, credits and billing, with result-style [data, error] " \
                     "returns and HMAC webhook verification."
  spec.homepage = "https://notas.arquivix.com"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2" # Data.define requires Ruby 3.2+

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/chapzin/arquivix-notas-ruby"
  spec.metadata["documentation_uri"] = "https://notas.arquivix.com/en/docs"
  spec.metadata["bug_tracker_uri"] = "https://github.com/chapzin/arquivix-notas-ruby/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb"] + %w[LICENSE README.md]
  spec.require_paths = ["lib"]

  # Runtime dependencies: none (stdlib only).
  spec.add_development_dependency "rake", "~> 13.2"
  spec.add_development_dependency "rspec", "~> 3.13"
  spec.add_development_dependency "rubocop", "~> 1.75"
  spec.add_development_dependency "webmock", "~> 3.23"
end

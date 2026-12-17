# frozen_string_literal: true

RSpec.describe "smoke" do
  it "loads the SDK and exposes the public surface" do
    expect(ArquivixNotas::VERSION).to eq("0.9.0")
    expect(ArquivixNotas::Client).to be_a(Class)
    expect(ArquivixNotas::ArquivixApiError).to be_a(Class)
    expect(ArquivixNotas::Webhooks).to respond_to(:verify_signature)
    expect(ArquivixNotas::Webhooks).to respond_to(:verify_signature_v1)
    expect(ArquivixNotas::Webhooks::SIGNATURE_PATTERN).to be_a(Regexp)
    expect(ArquivixNotas::Types::Company.members).to include(:taxId, :taxRegime)
  end
end

# frozen_string_literal: true

# Live contract tests against a real Arquivix environment. They run only when both
# ARQUIVIX_API_KEY and ARQUIVIX_BASE_URL are set (e.g. in a gated CI job); otherwise
# every example is skipped so the default suite stays hermetic.
RSpec.describe "contract", :contract do
  before do
    unless ENV["ARQUIVIX_API_KEY"] && ENV["ARQUIVIX_BASE_URL"]
      skip "set ARQUIVIX_API_KEY and ARQUIVIX_BASE_URL to run contract tests"
    end
  end

  let(:client) do
    ArquivixNotas::Client.new(api_key: ENV["ARQUIVIX_API_KEY"], base_url: ENV["ARQUIVIX_BASE_URL"])
  end

  it "reports live health" do
    data, error = client.health.live
    expect(error).to be_nil
    expect(data).not_to be_nil
  end

  it "reports ready health" do
    data, error = client.health.ready
    expect(error).to be_nil
    expect(data).not_to be_nil
  end

  it "lists companies (limit 1)" do
    page, error = client.companies.list(limit: 1)
    expect(error).to be_nil
    expect(page.data).to be_an(Array)
  end

  it "reads billing usage" do
    data, error = client.billing.usage
    expect(error).to be_nil
    expect(data).to be_a(ArquivixNotas::Types::QuotaStatus)
  end

  it "reads credit balance" do
    data, error = client.credits.balance
    expect(error).to be_nil
    expect(data).to be_a(ArquivixNotas::Types::CreditBalance)
  end
end

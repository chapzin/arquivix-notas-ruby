# frozen_string_literal: true

# A payment marks the invoice as paid: what a connection does, payments without
# a note and the pick (request shape is covered by spec/contract/operations_spec.rb).
RSpec.describe "resources added in SDK 0.8.0" do
  let(:client) { build_client }

  def body_of(data)
    { data: data }.to_json
  end

  it "sends issueOnPayment and reads the credential hints" do
    stub = stub_request(:patch, "#{BASE_URL}/v1/integrations/connections/k_1")
           .with(body: { issueOnPayment: false }.to_json)
           .to_return(status: 200,
                      body: body_of({ id: "k_1", issueOnPayment: false,
                                      credentialHints: { access_token: "9f3a", webhookToken: nil } }),
                      headers: json_headers)
    data, error = client.integration_connections.update("k_1", issue_on_payment: false)
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data.issueOnPayment).to be(false)
    expect(data.credentialHints).to eq({ "access_token" => "9f3a", "webhookToken" => nil })
  end

  it "reports ERROR_INTEGRATION_ISSUE_ON_PAYMENT_LOCKED in live" do
    body = { statusCode: 409, code: "ERROR_INTEGRATION_ISSUE_ON_PAYMENT_LOCKED", message: "x", requestId: "r1" }.to_json
    stub_request(:patch, "#{BASE_URL}/v1/integrations/connections/k_1")
      .to_return(status: 409, body: body, headers: json_headers)
    _data, error = client.integration_connections.update("k_1", issue_on_payment: true)
    expect(error.status).to eq(409)
    expect(error.code).to eq("ERROR_INTEGRATION_ISSUE_ON_PAYMENT_LOCKED")
  end

  it "lists unmatched payments with typed candidates" do
    payment = { id: "o_1", paymentMatch: "ambiguous", paidInvoiceId: nil,
                candidates: [{ invoiceId: "i_1", nfseNumber: "7", amountCents: 100_000,
                               issuedAt: "2026-12-01T00:00:00.000Z", paidAt: nil }] }
    stub = stub_request(:get, "#{BASE_URL}/v1/integrations/payments/unmatched")
           .with(query: { environment: "test", limit: "20" })
           .to_return(status: 200, body: body_of([payment]), headers: json_headers)
    data, error = client.integration_payments.list_unmatched(environment: "test", limit: 20)
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data.first.paymentMatch).to eq("ambiguous")
    expect(data.first.candidates.first.invoiceId).to eq("i_1")
    expect(data.first.candidates.first.nfseNumber).to eq("7")
  end

  it "posts the chosen invoice and reads the match" do
    stub = stub_request(:post, "#{BASE_URL}/v1/integrations/operations/o_1/match")
           .with(body: { invoiceId: "i_1" }.to_json)
           .to_return(status: 200, body: body_of({ id: "o_1", paymentMatch: "matched", paidInvoiceId: "i_1" }),
                      headers: json_headers)
    data, error = client.integration_operations.match_payment("o_1", invoice_id: "i_1")
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data.paymentMatch).to eq("matched")
    expect(data.paidInvoiceId).to eq("i_1")
  end

  it "passes an unknown paymentMatch through" do
    stub_request(:post, "#{BASE_URL}/v1/integrations/operations/o_1/match")
      .to_return(status: 200, body: body_of({ id: "o_1", paymentMatch: "something_new" }), headers: json_headers)
    data, _error = client.integration_operations.match_payment("o_1", invoice_id: "i_1")
    expect(data.paymentMatch).to eq("something_new")
  end
end

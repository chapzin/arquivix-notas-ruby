# frozen_string_literal: true

# Due date and reminder per note, the receivable filter and the Pix that is not
# available (request shape is covered by spec/contract/operations_spec.rb).
RSpec.describe "resources added in SDK 0.7.0" do
  let(:client) { build_client }

  def body_of(data)
    { data: data }.to_json
  end

  it "sends both payment terms and reads them on the invoice" do
    stub = stub_request(:put, "#{BASE_URL}/v1/invoices/i_1/payment-terms")
           .with(body: { dueDate: "2026-12-20", reminder: true }.to_json)
           .to_return(status: 200, body: body_of({ id: "i_1", paymentDueDate: "2026-12-20", paymentReminder: true }),
                      headers: json_headers)
    data, error = client.invoices.set_payment_terms("i_1", due_date: "2026-12-20", reminder: true)
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data.paymentDueDate).to eq("2026-12-20")
    expect(data.paymentReminder).to be(true)
  end

  it "sends null to remove the date and follow the company reminder" do
    stub = stub_request(:put, "#{BASE_URL}/v1/invoices/i_1/payment-terms")
           .with(body: { dueDate: nil, reminder: nil }.to_json)
           .to_return(status: 200, body: body_of({ id: "i_1" }), headers: json_headers)
    client.invoices.set_payment_terms("i_1", due_date: nil, reminder: nil)
    expect(stub).to have_been_requested
  end

  it "reports ERROR_PAYMENT_DUE_DATE_INVALID" do
    body = { statusCode: 422, code: "ERROR_PAYMENT_DUE_DATE_INVALID", message: "x", requestId: "r1" }.to_json
    stub_request(:put, "#{BASE_URL}/v1/invoices/i_1/payment-terms")
      .to_return(status: 422, body: body, headers: json_headers)
    _data, error = client.invoices.set_payment_terms("i_1", due_date: "2020-01-01", reminder: nil)
    expect(error.status).to eq(422)
    expect(error.code).to eq("ERROR_PAYMENT_DUE_DATE_INVALID")
  end

  it "filters the list by payment" do
    stub = stub_request(:get, "#{BASE_URL}/v1/invoices?payment=receivable")
           .to_return(status: 200, body: { data: [], pagination: { nextCursor: nil } }.to_json, headers: json_headers)
    _page, error = client.invoices.list(payment: "receivable")
    expect(error).to be_nil
    expect(stub).to have_been_requested
  end

  it "says why a note goes without a Pix" do
    pix = { invoiceId: "i_1", copiaECola: nil, amount: nil,
            unavailable: { code: "ISS_WITHHELD_WITHOUT_AMOUNT", message: "ISS retido sem o valor retido." } }
    stub_request(:get, "#{BASE_URL}/v1/invoices/i_1/pix")
      .to_return(status: 200, body: body_of(pix), headers: json_headers)
    data, = client.invoices.pix("i_1")
    expect(data["copiaECola"]).to be_nil
    expect(data["unavailable"]["code"]).to eq("ISS_WITHHELD_WITHOUT_AMOUNT")
  end
end

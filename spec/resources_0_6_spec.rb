# frozen_string_literal: true

# Payment reminder, NFS-e issued elsewhere, devices and push preferences
# (request shape is covered by spec/contract/operations_spec.rb).
RSpec.describe "resources added in SDK 0.6.0" do
  let(:client) { build_client }

  def body_of(data)
    { data: data }.to_json
  end

  def error_body(status, code)
    { statusCode: status, code: code, message: code, requestId: "r1" }.to_json
  end

  it "turns the payment reminder on and leaves replyTo out when not given" do
    reminder = { enabled: true, daysAfterIssue: 5, maxReminders: 2, replyTo: nil,
                 enabledAt: "2026-12-03T12:00:00.000Z", updatedAt: "2026-12-03T12:00:00.000Z" }
    stub = stub_request(:put, "#{BASE_URL}/v1/companies/c_1/payment-reminder")
           .with(body: { enabled: true, daysAfterIssue: 5 }.to_json)
           .to_return(status: 200, body: body_of(reminder), headers: json_headers)
    data, error = client.companies.set_payment_reminder("c_1", enabled: true, days_after_issue: 5)
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data["maxReminders"]).to eq(2)
  end

  it "sends replyTo null to fall back to the account owner" do
    stub = stub_request(:put, "#{BASE_URL}/v1/companies/c_1/payment-reminder")
           .with(body: { replyTo: nil }.to_json)
           .to_return(status: 200, body: body_of({}), headers: json_headers)
    client.companies.set_payment_reminder("c_1", reply_to: nil)
    expect(stub).to have_been_requested
  end

  it "reports ERROR_PAYMENT_REMINDER_DAYS_INVALID" do
    stub_request(:put, "#{BASE_URL}/v1/companies/c_1/payment-reminder")
      .to_return(status: 422, body: error_body(422, "ERROR_PAYMENT_REMINDER_DAYS_INVALID"), headers: json_headers)
    _data, error = client.companies.set_payment_reminder("c_1", days_after_issue: 40)
    expect(error.status).to eq(422)
    expect(error.code).to eq("ERROR_PAYMENT_REMINDER_DAYS_INVALID")
  end

  it "lists external invoices typed and refuses to cancel one" do
    note = { id: "x_1", type: "nfse", source: "external", readOnly: true, notice: nil, companyId: "c_1",
             environment: "live", direction: "issued", status: "authorized", accessKey: "2304400",
             nfseNumber: "12", issuedAt: "2026-11-24T13:00:00Z", competenceDate: "2026-11-24", amount: 150.0,
             providerTaxId: "11222333000181", providerName: "Barbearia", takerTaxId: nil, takerName: nil,
             serviceCode: "060101", serviceDescription: "Corte", cancelledAt: nil,
             importedAt: "2026-11-25T03:00:00Z" }
    stub_request(:get, "#{BASE_URL}/v1/external-invoices?direction=issued")
      .to_return(status: 200, body: { data: [note], pagination: { limit: 50, hasMore: false, nextCursor: nil } }.to_json,
                 headers: json_headers)
    stub_request(:post, "#{BASE_URL}/v1/invoices/x_1/cancel")
      .to_return(status: 409, body: error_body(409, "ERROR_EXTERNAL_INVOICE_READ_ONLY"), headers: json_headers)

    page, error = client.external_invoices.list(direction: "issued")
    expect(error).to be_nil
    expect(page.data.first).to be_a(ArquivixNotas::Types::ExternalInvoice)
    expect(page.data.first.readOnly).to be(true)

    _data, cancel_error = client.invoices.cancel("x_1", reason: "erro na emissao")
    expect(cancel_error.status).to eq(409)
    expect(cancel_error.code).to eq("ERROR_EXTERNAL_INVOICE_READ_ONLY")
  end

  it "types an external line of the overview apart from an invoice" do
    overview = { period: "7d", source: "all", from: "2026-11-27", to: "2026-12-03", timezone: "America/Sao_Paulo",
                 counts: {}, dailyActivity: [],
                 recentInvoices: [{ id: "x_1", type: "nfse", source: "external", readOnly: true, amount: "150.00" },
                                  { id: "i_1", status: "authorized" }] }
    stub_request(:get, "#{BASE_URL}/v1/invoices/overview?source=all")
      .to_return(status: 200, body: body_of(overview), headers: json_headers)
    data, error = client.invoices.overview(source: "all")
    expect(error).to be_nil
    expect(data.source).to eq("all")
    expect(data.recentInvoices[0]).to be_a(ArquivixNotas::Types::OverviewExternalItem)
    expect(data.recentInvoices[1]).to be_a(ArquivixNotas::Types::Invoice)
  end

  it "reads the revenue of each origin" do
    stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary?origem=externa&year=2026")
      .to_return(status: 200, body: body_of(origem: "externa", faturado_por_origem: { arquivix: 1200, externa: 300 },
                                            limite_base: "producao"),
                 headers: json_headers)
    data, = client.companies.revenue_summary("c_1", year: 2026, origem: "externa")
    expect(data["faturado_por_origem"]).to eq("arquivix" => 1200, "externa" => 300)
    expect(data["limite_base"]).to eq("producao")
  end

  it "explains a rejection with the screen where it is fixed" do
    explained = { codigo: "E0014", mensagem_leiga: "Número já usado", campo: "numeracao",
                  tela: "empresa.numeracao", onde_corrigir: "Empresa > Numeração", acao: "falar_com_suporte",
                  reconhecido: true, mensagem_original: nil }
    stub_request(:get, "#{BASE_URL}/v1/invoices/i_1")
      .to_return(status: 200, body: body_of(id: "i_1", status: "rejected", explainedError: explained),
                 headers: json_headers)
    invoice, error = client.invoices.get("i_1")
    expect(error).to be_nil
    expect(invoice.explainedError["tela"]).to eq("empresa.numeracao")
    expect(invoice.explainedError["onde_corrigir"]).to eq("Empresa > Numeração")
    expect(invoice.explainedError["acao"]).to eq("falar_com_suporte")
  end

  it "registers a device, updates push preferences and needs a person" do
    stub_request(:post, "#{BASE_URL}/v1/devices")
      .with(body: { token: "fcm-token", platform: "ios" }.to_json)
      .to_return(status: 403, body: error_body(403, "ERROR_USER_REQUIRED"), headers: json_headers)
    pref = stub_request(:put, "#{BASE_URL}/v1/notification-preferences")
           .with(body: { push: { invoiceViewed: false } }.to_json)
           .to_return(status: 200, body: body_of(push: { invoiceViewed: false }), headers: json_headers)

    _data, error = client.devices.register(token: "fcm-token", platform: "ios")
    expect(error.code).to eq("ERROR_USER_REQUIRED")
    data, = client.notification_preferences.update(invoiceViewed: false)
    expect(pref).to have_been_requested
    expect(data["push"]["invoiceViewed"]).to be(false)
  end
end

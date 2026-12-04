# frozen_string_literal: true

# Pix of the company and of the note, the manual payment mark and the e-mail
# preferences (request shape is covered by spec/contract/operations_spec.rb).
RSpec.describe "resources added in SDK 0.5.0" do
  let(:client) { build_client }

  def body_of(data)
    { data: data }.to_json
  end

  it "sets the Pix key with the owner declaration" do
    key = { type: "email", key: "financeiro@example.com", declaredByOwner: true, matchesCompanyTaxId: false,
            warning: "Quem paga vê o nome do titular.", updatedAt: "2026-12-01T12:00:00.000Z" }
    stub = stub_request(:put, "#{BASE_URL}/v1/companies/c_1/pix-key")
           .with(body: { type: "email", key: "financeiro@example.com", declaredByOwner: true }.to_json)
           .to_return(status: 200, body: body_of(key), headers: json_headers)
    data, error = client.companies.set_pix_key("c_1", type: "email", key: "financeiro@example.com",
                                                      declared_by_owner: true)
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data["matchesCompanyTaxId"]).to be(false)
  end

  it "returns nil when the company has no Pix key" do
    stub_request(:get, "#{BASE_URL}/v1/companies/c_1/pix-key")
      .to_return(status: 200, body: body_of(nil), headers: json_headers)
    data, error = client.companies.get_pix_key("c_1")
    expect(error).to be_nil
    expect(data).to be_nil
  end

  it "reads the Pix of a note and marks it paid by hand" do
    stub_request(:get, "#{BASE_URL}/v1/invoices/i_1/pix")
      .to_return(status: 200, body: body_of(invoiceId: "i_1", copiaECola: "000201...6304ABCD", amount: 950.5),
                 headers: json_headers)
    paid = stub_request(:post, "#{BASE_URL}/v1/invoices/i_1/paid")
           .to_return(status: 200, body: body_of(id: "i_1", paidAt: "2026-12-02T10:00:00Z", viewedAt: nil),
                      headers: json_headers)
    pix, = client.invoices.pix("i_1")
    expect(pix["amount"]).to eq(950.5)
    invoice, error = client.invoices.mark_paid("i_1")
    expect(error).to be_nil
    expect(paid).to have_been_requested
    expect(invoice.paidAt).to eq("2026-12-02T10:00:00Z")
    expect(invoice.viewedAt).to be_nil
  end

  it "turns the DAS-MEI reminder off" do
    stub = stub_request(:put, "#{BASE_URL}/v1/email-preferences")
           .with(body: { dasMeiReminder: false }.to_json)
           .to_return(status: 200, body: body_of(dasMeiReminder: false), headers: json_headers)
    data, error = client.email_preferences.update(das_mei_reminder: false)
    expect(error).to be_nil
    expect(stub).to have_been_requested
    expect(data["dasMeiReminder"]).to be(false)
  end

  it "lists the nfse.invoice.viewed event" do
    expect(ArquivixNotas::Webhooks::EVENTS).to include("nfse.invoice.viewed")
  end

  def revenue_summary(overrides = {})
    { company_id: "c_1", year: 2026, regime: "MEI", faturado_ano: 64_800, por_mes: [5400] * 12,
      limite_vigente: 81_000, limite_regra: "MEI: R$ 81.000,00", percentual_usado: 80, projecao_ano: 64_800,
      faixa: "atencao", excesso: nil, excesso_efeito: nil, aviso_ano_anterior: nil,
      top_clientes: [], top_servicos: [] }.merge(overrides)
  end

  it "returns the excess of a MEI above the limit" do
    efeito = "Acima de 20% do limite: a empresa deixa de ser MEI desde 1º de janeiro (LC 123/2006, art. 18-A, §7º, III)."
    aviso = "Em 2025 o faturamento passou do limite do MEI: a empresa pode não ser mais MEI em 2026."
    body = revenue_summary(faturado_ano: 102_000, percentual_usado: 125.93, faixa: "passou",
                           excesso: "acima_20", excesso_efeito: efeito, aviso_ano_anterior: aviso)
    stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary?year=2026")
      .to_return(status: 200, body: body_of(body), headers: json_headers)
    data, error = client.companies.revenue_summary("c_1", year: 2026)
    expect(error).to be_nil
    expect(data["excesso"]).to eq("acima_20")
    expect(data["excesso_efeito"]).to eq(efeito)
    expect(data["aviso_ano_anterior"]).to eq(aviso)
  end

  it "returns no excess outside the MEI" do
    body = revenue_summary(regime: "Simples Nacional", limite_vigente: 4_800_000, percentual_usado: 1.35, faixa: "ok")
    stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary")
      .to_return(status: 200, body: body_of(body), headers: json_headers)
    data, = client.companies.revenue_summary("c_1")
    expect(data["regime"]).to eq("Simples Nacional")
    expect(data.values_at("excesso", "excesso_efeito", "aviso_ano_anterior")).to eq([nil, nil, nil])
  end

  it "returns the next DAS of a MEI" do
    das = { "vencimento" => "2026-12-21", "competencia" => "2026-11", "adiado_por" => "domingo" }
    stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary")
      .to_return(status: 200, body: body_of(revenue_summary(proximo_das: das)), headers: json_headers)
    data, error = client.companies.revenue_summary("c_1")
    expect(error).to be_nil
    expect(data["proximo_das"]).to eq(das)
  end

  it "returns no next DAS outside the MEI" do
    body = revenue_summary(regime: "Lucro Presumido", proximo_das: nil)
    stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary")
      .to_return(status: 200, body: body_of(body), headers: json_headers)
    data, = client.companies.revenue_summary("c_1")
    expect(data["proximo_das"]).to be_nil
  end
end

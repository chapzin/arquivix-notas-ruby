# frozen_string_literal: true

# Behavior of what came in API contract 0.4.0: revenue summary, the NF-e
# helpers, CT-e and the service code suggestion (preview).
RSpec.describe "resources added in API contract 0.4.0" do
  let(:client) { build_client }

  def body_of(data)
    { data: data }.to_json
  end

  describe "companies.revenue_summary" do
    let(:summary) do
      { company_id: "c_1", year: 2026, regime: "MEI", faturado_ano: 70_000.5, por_mes: Array.new(12, 1),
        limite_vigente: 81_000, limite_regra: "MEI: R$ 81.000,00", percentual_usado: 86.42,
        projecao_ano: 76_000, faixa: "atencao", top_clientes: [{ nome: "Cliente A", total: 30_000 }],
        top_servicos: [{ codigo: nil, descricao: "Site", total: 70_000.5 }] }
    end

    it "sends the year and returns the summary" do
      stub = stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary?year=2026")
             .to_return(status: 200, body: body_of(summary), headers: json_headers)
      data, error = client.companies.revenue_summary("c_1", year: 2026)
      expect(error).to be_nil
      expect(stub).to have_been_requested
      expect(data["faixa"]).to eq("atencao")
      expect(data["por_mes"].length).to eq(12)
      expect(data["top_servicos"].first["codigo"]).to be_nil
    end

    it "omits the year when not given" do
      stub = stub_request(:get, "#{BASE_URL}/v1/companies/c_1/revenue-summary")
             .to_return(status: 200, body: body_of(summary.merge(faixa: nil)), headers: json_headers)
      data, error = client.companies.revenue_summary("c_1")
      expect(error).to be_nil
      expect(stub).to have_been_requested
      expect(data["faixa"]).to be_nil
    end
  end

  describe "service_codes.suggest (preview)" do
    it "returns the candidates" do
      stub = stub_request(:get, "#{BASE_URL}/v1/service-codes/suggest")
             .with(query: { q: "criação de sites", company_id: "c_1" })
             .to_return(status: 200, body: body_of({
               candidatos: [{ cTribNac: "010701", item_lc116: "1.07", descricao: "Suporte", motivo: "profissão",
                              confianca: "alta" }],
               aviso_mei: nil
             }), headers: json_headers)
      data, error = client.service_codes.suggest("criação de sites", company_id: "c_1")
      expect(error).to be_nil
      expect(stub).to have_been_requested
      expect(data["candidatos"].first["cTribNac"]).to eq("010701")
    end

    it "answers 404 as an error until the route ships" do
      stub_request(:get, /service-codes/)
        .to_return(status: 404, body: { error: { code: "NOT_FOUND", message: "Not found" } }.to_json,
                   headers: json_headers)
      data, error = client.service_codes.suggest("site")
      expect(data).to be_nil
      expect(error.status).to eq(404)
    end
  end

  describe "NF-e helpers and CT-e" do
    it "number_gaps sends the type" do
      stub = stub_request(:get, "#{BASE_URL}/v1/invoices/number-gaps?type=nfe&companyId=c_1")
             .to_return(status: 200, body: body_of([{ companyId: "c_1", series: 1, start: 10, end: 12 }]),
                        headers: json_headers)
      data, error = client.invoices.number_gaps(type: "nfe", companyId: "c_1")
      expect(error).to be_nil
      expect(stub).to have_been_requested
      expect(data.first["end"]).to eq(12)
    end

    it "cte.readiness sends the company" do
      stub = stub_request(:get, "#{BASE_URL}/v1/cte/readiness?companyId=c_1")
             .to_return(status: 200, body: body_of({ status: "ready", message: "ok", credential: "yes",
                                                     checkedAt: "2026-12-03T10:00:00Z" }), headers: json_headers)
      data, error = client.cte.readiness("c_1")
      expect(error).to be_nil
      expect(stub).to have_been_requested
      expect(data["status"]).to eq("ready")
    end
  end
end

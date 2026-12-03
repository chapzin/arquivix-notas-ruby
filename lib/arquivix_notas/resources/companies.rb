# frozen_string_literal: true

module ArquivixNotas
  module Resources
    # Companies — create, get, update, remove, list, iterate.
    class Companies < Base
      def create(**params)
        @t.request("POST", "/companies", json: params, type: Types::Company)
      end

      def list(limit: nil, cursor: nil)
        @t.list_page(
          "/companies",
          { limit: limit, cursor: cursor },
          mapper: ->(item) { Types::Company.from_wire(item) }
        )
      end

      def iterate(limit: nil, cursor: nil, &block)
        @t.iterate(
          "/companies",
          { limit: limit, cursor: cursor },
          mapper: ->(item) { Types::Company.from_wire(item) },
          &block
        )
      end

      def get(id)
        @t.request("GET", "/companies/#{Util.enc(id)}", type: Types::Company)
      end

      # The CNPJ (+taxId+) cannot be changed, so it is not sent.
      def update(id, **params)
        params = params.reject { |key, _| key.to_s == "taxId" }
        @t.request("PATCH", "/companies/#{Util.enc(id)}", json: params, type: Types::Company)
      end

      def remove(id)
        @t.request("DELETE", "/companies/#{Util.enc(id)}")
      end

      # Revenue of the year against the limit of the regime (MEI or Simples
      # Nacional), month by month, with top customers and services. Without
      # +year+, the current year. Returns a Hash with the snake_case fields of
      # the contract (faturado_ano, limite_vigente, percentual_usado, faixa, ...).
      # For a MEI above the limit, excesso ("ate_20" or "acima_20"),
      # excesso_efeito and aviso_ano_anterior (Portuguese text); all three are
      # nil outside the MEI.
      def revenue_summary(id, year: nil)
        @t.request("GET", "/companies/#{Util.enc(id)}/revenue-summary", query: { year: year })
      end

      # Pix key of the company, or nil when it has none. The Pix is static (key
      # plus amount): there is no automatic reconciliation.
      def get_pix_key(id)
        @t.request("GET", "/companies/#{Util.enc(id)}/pix-key")
      end

      # Saves the key printed on the notes. +type+ is cpf, cnpj, email, phone
      # or random; a key that is not the CNPJ of the company needs
      # +declared_by_owner: true+.
      def set_pix_key(id, type:, key:, declared_by_owner: nil)
        body = { type: type, key: key }
        body[:declaredByOwner] = declared_by_owner unless declared_by_owner.nil?
        @t.request("PUT", "/companies/#{Util.enc(id)}/pix-key", json: body)
      end

      # Removes the Pix key; the notes stop carrying the Pix code.
      def delete_pix_key(id)
        @t.request("DELETE", "/companies/#{Util.enc(id)}/pix-key")
      end

      # NF-e and NFC-e settings of the company. +check: "sefaz"+ asks the SEFAZ
      # for the state registration.
      def get_nfe_settings(id, check: nil)
        @t.request("GET", "/companies/#{Util.enc(id)}/nfe-settings", query: { check: check })
      end

      def update_nfe_settings(id, **params)
        @t.request("PUT", "/companies/#{Util.enc(id)}/nfe-settings", json: params)
      end
    end
  end
end

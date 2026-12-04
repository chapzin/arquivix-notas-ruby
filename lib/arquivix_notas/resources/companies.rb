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
      # nil outside the MEI. +origem+ is "todas" (default), "arquivix" (NFS-e
      # issued here) or "externa" (issued elsewhere, imported from the national
      # portal): it filters faturado_ano, por_mes and the tops; the limit fields
      # always add both origins, and faturado_por_origem brings both totals.
      # proximo_das is the next DAS-MEI of a MEI (vencimento YYYY-MM-DD,
      # competencia YYYY-MM, adiado_por "sábado", "domingo", "feriado nacional"
      # or nil); nil outside the MEI.
      def revenue_summary(id, year: nil, origem: nil)
        @t.request("GET", "/companies/#{Util.enc(id)}/revenue-summary", query: { year: year, origem: origem })
      end

      # Payment reminder of the customers by e-mail. Returns a Hash with
      # "enabled", "daysAfterIssue", "maxReminders" (2), "replyTo", "enabledAt"
      # and "updatedAt".
      def get_payment_reminder(id)
        @t.request("GET", "/companies/#{Util.enc(id)}/payment-reminder")
      end

      # Off by default. When on, the customer of each NFS-e issued from then on
      # gets at most 2 e-mails with the Pix QR Code, the copia e cola and the
      # link of the note, while it is authorized and not marked paid and the
      # company has a Pix key. +days_after_issue+ is 1 to 30
      # (422 ERROR_PAYMENT_REMINDER_DAYS_INVALID); +reply_to: nil+ sends the replies
      # to the account owner (422 ERROR_PAYMENT_REMINDER_REPLY_TO_INVALID).
      def set_payment_reminder(id, enabled: nil, days_after_issue: nil, reply_to: :unset)
        body = {}
        body[:enabled] = enabled unless enabled.nil?
        body[:daysAfterIssue] = days_after_issue unless days_after_issue.nil?
        body[:replyTo] = reply_to unless reply_to == :unset
        @t.request("PUT", "/companies/#{Util.enc(id)}/payment-reminder", json: body)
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

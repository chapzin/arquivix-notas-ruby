# frozen_string_literal: true

module ArquivixNotas
  module Resources
    # NFS-e Arquivix Notas did not issue, imported read only from the national
    # portal. +invoices.cancel+ or +substitute+ with their id answers
    # 409 ERROR_EXTERNAL_INVOICE_READ_ONLY.
    class ExternalInvoices < Base
      MAPPER = ->(item) { Types::ExternalInvoice.from_wire(item) }

      # +direction+ is "issued" or "received"; +year+ is the competence year.
      def list(company_id: nil, direction: nil, year: nil, limit: nil, cursor: nil)
        @t.list_page("/external-invoices", query(company_id, direction, year, limit, cursor), mapper: MAPPER)
      end

      def iterate(company_id: nil, direction: nil, year: nil, limit: nil, cursor: nil, &block)
        @t.iterate("/external-invoices", query(company_id, direction, year, limit, cursor), mapper: MAPPER, &block)
      end

      def get(id)
        @t.request("GET", "/external-invoices/#{Util.enc(id)}", type: Types::ExternalInvoice)
      end

      private

      def query(company_id, direction, year, limit, cursor)
        { company_id: company_id, direction: direction, year: year, limit: limit, cursor: cursor }
      end
    end
  end
end

# frozen_string_literal: true

module ArquivixNotas
  module Resources
    # Certificates — upload (multipart), list, remove.
    class Certificates < Base
      # Upload a PKCS#12 certificate (max 50 KiB). The SDK builds the form.
      def upload(company_id, file, password, file_name: "certificate.p12")
        fields = [
          ["file", file, "application/x-pkcs12", file_name],
          ["password", password]
        ]
        @t.request_form(
          "POST",
          "/companies/#{Util.enc(company_id)}/certificates",
          fields,
          type: Types::Certificate
        )
      end

      def list(company_id, limit: nil, cursor: nil)
        @t.list_page(
          "/companies/#{Util.enc(company_id)}/certificates",
          { limit: limit, cursor: cursor },
          mapper: ->(item) { Types::Certificate.from_wire(item) }
        )
      end

      # Whether a procurador certificate can sign for the company
      # ({ "available", "taxId", "companyProxy" }).
      def procurador(company_id)
        @t.request("GET", "/companies/#{Util.enc(company_id)}/certificates/procurador")
      end

      def remove(company_id, certificate_id)
        @t.request(
          "DELETE",
          "/companies/#{Util.enc(company_id)}/certificates/#{Util.enc(certificate_id)}"
        )
      end
    end
  end
end

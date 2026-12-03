# frozen_string_literal: true

module ArquivixNotas
  module Resources
    # CT-e (road freight, model 57), homologação only for now: a live key
    # answers NFE_PRODUCTION_DISABLED. Bodies and results are Hashes with the
    # fields of the contract (CteRequest, Cte, CteEvent).
    class Cte < Base
      # Whether the carrier is credentialed at the SVRS.
      def readiness(company_id)
        @t.request("GET", "/cte/readiness", query: { companyId: company_id })
      end

      def create(params, idempotency_key: nil)
        @t.request("POST", "/cte", json: params, idempotency_key: idempotency_key)
      end

      def list(companyId: nil, status: nil, limit: nil, cursor: nil)
        @t.list_page("/cte", { companyId: companyId, status: status, limit: limit, cursor: cursor })
      end

      def iterate(companyId: nil, status: nil, limit: nil, cursor: nil, &block)
        @t.iterate("/cte", { companyId: companyId, status: status, limit: limit, cursor: cursor }, &block)
      end

      def get(id)
        @t.request("GET", path(id))
      end

      # Send the corrected body of a rejected CT-e.
      def resubmit(id, params)
        @t.request("PUT", path(id), json: params)
      end

      # Cancel an authorized CT-e (+justification+ of 15 to 255 characters).
      def cancel(id, justification:)
        @t.request("POST", "#{path(id)}/cancel", json: { justification: justification })
      end

      # Correction letter: +corrections+ is an Array of CteCorrection Hashes.
      def correct(id, corrections)
        @t.request("POST", "#{path(id)}/correction", json: { corrections: corrections })
      end

      def discard(id)
        @t.request("POST", "#{path(id)}/discard")
      end

      # Ask the SEFAZ for the final answer.
      def sync(id)
        @t.request("POST", "#{path(id)}/sync")
      end

      # Events of the CT-e (a plain Array).
      def events(id)
        @t.request("GET", "#{path(id)}/events")
      end

      def event_xml(id, event_id)
        @t.request_raw("GET", "#{path(id)}/events/#{Util.enc(event_id)}/xml")
      end

      def pdf(id)
        @t.request_raw("GET", "#{path(id)}/pdf")
      end

      def xml(id)
        @t.request_raw("GET", "#{path(id)}/xml")
      end

      private

      def path(id)
        "/cte/#{Util.enc(id)}"
      end
    end

    # Suggestion of national service codes (cTribNac) for a description.
    class ServiceCodes < Base
      # Up to 5 candidates for +q+ (1 to 200 characters). Returns a Hash with
      # "candidatos" and "aviso_mei".
      def suggest(q, company_id: nil)
        @t.request("GET", "/service-codes/suggest", query: { q: q, company_id: company_id })
      end
    end

    # E-mail preferences of the account (today, the monthly DAS-MEI reminder).
    class EmailPreferences < Base
      # Returns a Hash with "dasMeiReminder".
      def get
        @t.request("GET", "/email-preferences")
      end

      def update(das_mei_reminder:)
        @t.request("PUT", "/email-preferences", json: { dasMeiReminder: das_mei_reminder })
      end
    end
  end
end

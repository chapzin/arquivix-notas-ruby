# frozen_string_literal: true

module ArquivixNotas
  module Types
    # An NFS-e invoice through its lifecycle.
    Invoice = define_data(
      :id, :companyId, :tenantId, :environment,
      :emailSnapshot, :externalId, :idempotencyKey, :status, :customerSnapshot,
      :serviceSnapshot, :taxSnapshot, :amount, :currency, :competenceDate,
      :dpsId, :dpsSeries, :dpsNumber, :accessKey, :nfseNumber, :fiscalProvider,
      :fiscalSchemaVersion, :issuedAt, :authorizedAt, :lastErrorCode,
      :lastErrorMessage, :lastErrorProvider, :documentsReadyAt, :lastEmailStatus,
      :lastEmailSentAt, :createdAt, :updatedAt, :documentsStatus, :emailStatus,
      :stage, :scheduledFor,
      # Set only when declared on the invoice (BRL).
      :discount, :deduction,
      # Nil until a cancellation is requested.
      :cancellationReason, :cancellationDescription, :cancelledAt,
      :cancellationRequestedAt,
      # Set on a substitute invoice / by the national portal.
      :substitutesInvoiceId, :substitutionDescription, :portalFlag,
      # Customer opened the public link / issuer marked it paid by hand (no
      # automatic Pix reconciliation) / last error in plain Portuguese.
      :viewedAt, :paidAt, :explainedError,
      # Due date told by the issuer (YYYY-MM-DD) and the reminder of this note
      # (true/false overrides the company setting, nil follows it).
      :paymentDueDate, :paymentReminder
    )

    # The ten invoice statuses of the contract. Treat +status+ as an open string
    # anyway: new values can appear.
    INVOICE_STATUSES = %w[
      queued processing authorized rejected retry_pending
      reconciliation_required manual_review failed cancelling cancelled
    ].freeze

    # Outcome of one item of +invoices.create_batch+. +index+ is the item's
    # position in the request (from 0); +status+ is "accepted" (+invoice+ set)
    # or "rejected" (+error+ set: a Hash with "code", "message" and "details";
    # the item was not saved). +replayed+ is true when the item repeated an
    # +idempotencyKey+ already saved with the same content.
    InvoiceBatchResult = define_data(:index, :status, :replayed, :invoice, :error) do
      def self.from_wire(hash)
        return nil if hash.nil?

        src = hash.transform_keys(&:to_sym)
        new(
          index: src[:index], status: src[:status], replayed: src[:replayed],
          invoice: Invoice.from_wire(src[:invoice]), error: src[:error]
        )
      end
    end

    # Result of +invoices.create_batch+: one +results+ entry per item, in the
    # order sent.
    InvoiceBatchSummary = define_data(:total, :accepted, :rejected, :results) do
      def self.from_wire(hash)
        return nil if hash.nil?

        src = hash.transform_keys(&:to_sym)
        new(
          total: src[:total], accepted: src[:accepted], rejected: src[:rejected],
          results: (src[:results] || []).map { |item| InvoiceBatchResult.from_wire(item) }
        )
      end
    end

    # A status transition recorded for an invoice.
    InvoiceEvent = define_data(
      :id, :invoiceId, :fromStatus, :toStatus, :reason, :source, :portalEvent,
      :portalNsu, :createdAt
    )

    # Invoice counters of +GET /invoices/overview+. +counts+ and +dailyActivity+
    # stay raw wire hashes; +recentInvoices+ are typed.
    # +source+ is the one asked (+arquivix+, +all+ or +external+). An NFS-e
    # issued outside Arquivix Notas comes in +recentInvoices+ as an
    # +OverviewExternalItem+ (read only short line, +source: "external"+).
    InvoiceOverview = define_data(
      :period, :source, :from, :to, :timezone, :counts, :dailyActivity, :recentInvoices
    ) do
      def self.from_wire(hash)
        return nil if hash.nil?

        src = hash.transform_keys(&:to_sym)
        recent = (src[:recentInvoices] || []).map do |item|
          next item unless item.is_a?(Hash)

          item["source"] == "external" ? OverviewExternalItem.from_wire(item) : Invoice.from_wire(item)
        end
        new(**members.to_h { |m| [m, src[m]] }, recentInvoices: recent)
      end
    end

    # An NFS-e issued outside Arquivix Notas, imported read only from the
    # national portal, as listed in +GET /invoices/overview+ with
    # +source=all+ or +external+. +amount+ is a decimal text.
    OverviewExternalItem = define_data(
      :id, :type, :source, :readOnly, :companyId, :environment, :status, :number,
      :accessKey, :amount, :recipientName, :authorizedAt, :createdAt
    )

    # An NFS-e Arquivix Notas did not issue, imported read only from the
    # national portal: +direction+ is "issued" (the company is the provider)
    # or "received" (the company is the taker; +notice+ says it does not count
    # in the revenue). It cannot be cancelled nor replaced here.
    ExternalInvoice = define_data(
      :id, :type, :source, :readOnly, :notice, :companyId, :environment, :direction,
      :status, :accessKey, :nfseNumber, :issuedAt, :competenceDate, :amount,
      :providerTaxId, :providerName, :takerTaxId, :takerName, :serviceCode,
      :serviceDescription, :cancelledAt, :importedAt
    )

    # Result of +invoices.review+: +results+ is a list of raw hashes
    # (+id+, +outcome+ and, when skipped, +reason+).
    InvoiceReviewResult = define_data(:results)

    # Whether the national NFS-e portal is answering for this environment.
    PortalStatus = define_data(:available, :environment, :since, :retryAt)

    # A time-limited signed download URL for a generated document.
    InvoiceDownloadUrl = define_data(
      :downloadUrl, :expiresAt, :fileName, :mimeType
    )

    # Result of triggering an invoice e-mail send.
    InvoiceEmailResult = define_data(:emailId, :status)
  end
end

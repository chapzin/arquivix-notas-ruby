# frozen_string_literal: true

module ArquivixNotas
  module Types
    # A payment platform Arquivix can connect to. +credentialFields+ and
    # +webhookInstructions+ stay raw wire values.
    IntegrationProvider = define_data(
      :id, :name, :version, :supportedFlows, :credentialFields, :webhookInstructions
    )

    # A connection to a payment platform. +state+: draft, active, paused,
    # reauth_required or disconnected. +issueOnPayment+ true issues an invoice
    # per paid sale; false marks as paid the invoice already issued.
    # +credentialHints+ (a Hash) has the last 4 characters of each secret you
    # gave (nil when shorter than 12); a secret is never returned whole.
    IntegrationConnection = define_data(
      :id, :companyId, :provider, :environment, :state, :activeFrom,
      :externalAccountId, :webhookUrl, :createdAt, :issueOnPayment, :credentialHints
    )

    # A connection as returned once at creation: +secrets+ (a Hash) holds the
    # credentials the platform needs, shown only in this response.
    IntegrationConnectionCreated = define_data(
      :id, :companyId, :provider, :environment, :state, :activeFrom,
      :externalAccountId, :webhookUrl, :createdAt, :issueOnPayment, :credentialHints,
      :secrets
    )

    # A rule that turns sales into invoices. +service+ is the raw service body.
    IntegrationRule = define_data(
      :id, :externalProductId, :service, :sendEmail, :cancelOnRefund,
      :allowAnonymousCustomer
    )

    # An event received for a connection. +state+: received, processing,
    # retry_pending, processed, ignored, needs_attention or dead.
    IntegrationEvent = define_data(
      :id, :deliveryId, :externalType, :state, :attempts, :lastError,
      :operationId, :createdAt
    )

    # A sale and the status of its invoice. +customer+ is a raw hash (or nil).
    # +paymentMatch+ (open string): matched, already_paid, ambiguous,
    # unmatched, undone, or nil for a sale that issues; +paidInvoiceId+ is the
    # invoice the payment marked as paid.
    IntegrationOperation = define_data(
      :id, :operationKey, :commercialState, :fiscalStatus, :blockReason,
      :amountCents, :currency, :customer, :invoiceId, :paidAt, :createdAt,
      :updatedAt, :paymentMatch, :paidInvoiceId
    )

    # An invoice an unmatched payment could be for.
    IntegrationPaymentCandidate = define_data(
      :invoiceId, :nfseNumber, :amountCents, :issuedAt, :paidAt
    )

    # A payment that marked no invoice as paid, with the invoices it could be
    # for (+candidates+, empty when none was found).
    IntegrationUnmatchedPayment = define_data(
      :id, :operationKey, :commercialState, :fiscalStatus, :blockReason,
      :amountCents, :currency, :customer, :invoiceId, :paidAt, :createdAt,
      :updatedAt, :paymentMatch, :paidInvoiceId, :candidates
    ) do
      nested candidates: IntegrationPaymentCandidate
    end

    # Answer of +integration_operations.retry+. +state+: processed, ignored or
    # needs_attention.
    IntegrationOperationRetry = define_data(:operationId, :state, :lastError)
  end
end

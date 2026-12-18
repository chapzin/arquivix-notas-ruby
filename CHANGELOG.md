# Changelog

## Unreleased

### Docs

- README (en/pt-BR), AI agents (MCP) section: 24 tools now return a preview with `confirmation_token` first; `schedule_update`, `schedule_cancel`, `nfe_correct` and `nfe_settings_update` joined the list. Another token or changed arguments return `CONFIRMATION_INVALID`. Third-party text in MCP results is listed in `_meta["arquivix/untrusted_fields"]`; treat it as data. MCP-only change: REST contract and SDK code unchanged.
- README (en/pt-BR): "First invoice in 5 steps" block for MCP agents. Call `company_fiscal_status` first and follow its new `next_step` (`{ code, message, tools }`, `null` only when nothing is pending; codes `company_blocked`, `company_setup_incomplete`, `certificate_missing`, `certificate_expired`, `invoice_in_review`, `service_code_missing`, `ready_first_invoice`; not in `company_list`/`company_get`; NFS-e only). Also fixes a missing comma in the confirmation paragraph.

## 0.9.0 (2026-12-17)

REST contract unchanged (0.8.0, 150 operations).

### Added

- Webhook signature with timestamp, `ArquivixNotas::Webhooks.verify_signature_v1(raw_body, timestamp, signature, secret, tolerance: 300, now: Time.now)`. The verifier checks `X-Arquivix-Timestamp` and `X-Arquivix-Signature-V1: v1=<hex>`, the HMAC-SHA256 of `<timestamp>.<raw body>`. It rejects a timestamp more than 5 minutes (300 s, adjustable) away from the clock in either direction, a header outside `v1=` + 64 lowercase hex, and compares in constant time. Tested with the shared vector (`whsec_test_123`, timestamp `1797528000`).

### Deprecated

- `ArquivixNotas::Webhooks.verify_signature` (`@deprecated`, warning in the `:deprecated` category): `X-Arquivix-Signature: sha256=<hex>` signs the body only, with no timestamp, so it does not stop replays. The API keeps sending it until 2027-06-30; move to the v1 verifier.

### Docs

- README (en and pt-BR): the AI agents (MCP) section now covers the three ways to connect: sign in with the account (OAuth), the API key in the `Authorization: Bearer` or `X-API-Key` header (never in the URL; start with the test key) and the local program `npx -y arquivix-notas-mcp`. Server name `arquivix`; config for each assistant at <https://notas.arquivix.com/en/connect>.
- README (en and pt-BR): the AI agents (MCP) section now says the agent confirms an action with `confirm: true` plus the `confirmation_token` from the preview, after the person's yes (MCP server change of 2026-12-17; REST contract 0.8.0 and types unchanged).
- README (en and pt-BR): the webhook verification example uses the v1 verifier; the pt-BR README gains that section.

## 0.8.0 (2026-12-04)

Follows the public API contract of `spec/openapi.json` (150 operations; `info.version` 0.8.0). Every change is additive.

### Added

- `integration_connections.update(id, issue_on_payment:)` (`PATCH /integrations/connections/{id}`): `false` (the default for a new connection) marks as paid the authorized NFS-e already issued and never issues; `true` issues an invoice per paid sale. Turning it on in live answers `409 ERROR_INTEGRATION_ISSUE_ON_PAYMENT_LOCKED` (Test only for now, Production coming soon). `integration_connections.create` takes `issueOnPayment` too.
- `IntegrationConnection#issueOnPayment` and `#credentialHints` (last 4 characters of each secret you gave, nil when shorter than 12; a secret is never returned whole).
- `IntegrationOperation#paymentMatch` (`matched`, `already_paid`, `ambiguous`, `unmatched`, `undone` or nil; an open string) and `#paidInvoiceId`.
- `integration_payments.list_unmatched(environment:, limit:)` (`GET /integrations/payments/unmatched`): payments that marked no invoice, typed `IntegrationUnmatchedPayment` with `candidates` (`IntegrationPaymentCandidate`).
- `integration_operations.match_payment(id, invoice_id:)` (`POST /integrations/operations/{id}/match`). Errors `409 ERROR_PAYMENT_NOT_PENDING`, `ERROR_PAYMENT_INVOICE_INVALID`, `ERROR_PAYMENT_INVOICE_ALREADY_PAID`; `resolve` and `complete_customer` of a payment answer `409 ERROR_OPERATION_IS_PAYMENT`.

### Changed

- `spec/openapi.json` follows the API contract 0.8.0.

## 0.7.0 (2026-12-04)

Follows the public API contract of `spec/openapi.json` (147 operations; `info.version` 0.7.0). Every change is additive.

### Added

- Due date and reminder per NFS-e: `invoices.set_payment_terms(id, due_date:, reminder:)` (`PUT /invoices/{id}/payment-terms`, body `{dueDate, reminder}`, both required and nullable: null removes the date or follows the company reminder). Errors `409 ERROR_INVOICE_NOT_PAYABLE` and `422 ERROR_PAYMENT_DUE_DATE_INVALID`.
- `Types::Invoice` carries `paymentDueDate` and `paymentReminder`.
- `invoices.list` and `iterate` take `payment:` (`receivable`, `viewed`, `paid`); the overview `counts` carry `receivable`.
- `invoices.pix` carries `unavailable` (`{code, message}` or nil): why a note goes without a Pix when the amount is in doubt.
- Service tax profiles carry the INSS withholding of the Simples Nacional Anexo IV (`inssWithholding`, `inssWithholdingService`, `inssWithholdingWaiver`) and the applicability `inssWithholding`; they travel as hashes, unchanged.
- `companies.revenue_summary` documents `proximo_das`: the next DAS-MEI of a MEI (`vencimento` YYYY-MM-DD, `competencia` YYYY-MM, `adiado_por` `sábado` | `domingo` | `feriado nacional` | nil). Nil outside the MEI.

### Changed

- The vendored contract follows the API again (`info.version` 0.7.0, 147 operations): `MunicipalityAgreement` status may be `no_national_issuer` (the municipality is not set up for the national issuers, E0039), and the descriptions of the calculation `pendencias` and of the agreement status were updated. The SDK keeps any status it does not know yet as it came. The contract notes `spec/CHANGELOG.md` and `spec/README.md` were added, and the README states the contract 0.7.0 with 147 operations.

## Unreleased

### Docs

- README: "AI agents (MCP)" section with the one-line connection for Claude Code and Cursor, a sample prompt and the link to the prompt recipes.

## 0.6.0 (2026-12-03)

Follows the public API contract of `spec/openapi.json` (146 operations; `info.version` 0.6.0). Every change is additive.

### Added

- Payment reminder: `companies.get_payment_reminder` / `set_payment_reminder` (`/companies/{id}/payment-reminder`). Errors `ERROR_PAYMENT_REMINDER_DAYS_INVALID` and `ERROR_PAYMENT_REMINDER_REPLY_TO_INVALID`.
- NFS-e issued elsewhere, read only: `external_invoices.list` / `iterate` / `get` (`/external-invoices`), typed `Types::ExternalInvoice`. Cancelling or replacing one answers `409 ERROR_EXTERNAL_INVOICE_READ_ONLY`.
- `invoices.overview(source:)` (`arquivix`, `all`, `external`); `Types::InvoiceOverview#source`, and an external line of `recentInvoices` comes as `Types::OverviewExternalItem`.
- `companies.revenue_summary(origem:)` (`todas`, `arquivix`, `externa`); the answer brings `origem`, `faturado_por_origem` and `limite_base` (`"producao"`: the limit fields count only production notes).
- `explainedError` of an invoice brings `tela` (the panel screen where the field is fixed) and `onde_corrigir`; `acao` may be `falar_com_suporte`.
- Push: `devices.register` / `delete` (`/devices`) and `notification_preferences.get` / `update` (`/notification-preferences`). A signed-in person only: an API key answers `403 ERROR_USER_REQUIRED`.

## 0.5.0 (2026-12-03)

Follows the public API contract of `spec/openapi.json` (138 operations, 51 webhook events; `info.version` 0.5.0).

### Added

- Revenue summary: `excesso` (`ate_20`, `acima_20` or null), `excesso_efeito` and `aviso_ano_anterior` (Portuguese text or null) for a MEI above the limit (LC 123/2006, art. 18-A, §7º); all three are null outside the MEI.
- Pix, static by the company key, with no automatic reconciliation (a note is marked paid by hand): `companies.get_pix_key|set_pix_key|delete_pix_key` (`/companies/{id}/pix-key`), `invoices.pix|mark_paid|unmark_paid` (`GET /invoices/{id}/pix`, `POST` and `DELETE /invoices/{id}/paid`).
- E-mail preferences (`GET`/`PUT /email-preferences`, `dasMeiReminder`): `client.email_preferences.get|update`.
- Invoice fields: `Types::Invoice#viewedAt|paidAt|explainedError`.
- Webhook event `nfse.invoice.viewed`.

### Changed

- `service_codes.suggest` is part of the contract now; it is no longer a preview.

## 0.4.0 (2026-12-03)

Follows the public API contract 0.4.0 (`spec/openapi.json`, 129 operations, 50 webhook events).

### Added

- `companies.revenue_summary(id, year: nil)` (`GET /companies/{id}/revenue-summary`): revenue of the year against the limit of the regime, month by month, with top customers and services.
- NF-e and NFC-e (homologação only for now): `invoices.get_by_external_id`, `validate`, `resubmit`, `correct`, `discard`, `sync`, `event_xml`, `numbering`, `number_gaps`, `create_inutilization`, `list_inutilizations`, `inutilization_xml`; `companies.get_nfe_settings` / `update_nfe_settings`. `invoices.create` takes the NF-e body (`type: "nfe" | "nfce"`).
- CT-e (homologação only for now): new `client.cte` with `readiness`, `create`, `list`, `iterate`, `get`, `resubmit`, `cancel`, `correct`, `discard`, `sync`, `events`, `event_xml`, `pdf`, `xml`.
- `dps_sequence.check` / `confirm`, `certificates.procurador`, `integration_operations.list_pending|get|resolve|ignore`.
- New filters: `invoices.list|iterate(type:, origin:)`, `invoices.pdf(id, layout:)`, `schedules.list|iterate|runs|iterate_runs(type:)`, `service_favorites.list(id, kind:)`, `webhooks.deliveries.list|iterate(invoice_id:, document_id:, event_type:, status:)`.
- `Webhooks::EVENTS` has the 50 events of the contract (`nfe.*`, `nfce.*`, `cte.*`).
- Preview, outside the contract: `client.service_codes.suggest(q, company_id: nil)` for `GET /service-codes/suggest`. The route is not published yet and may answer `404` until it is.
- `README.pt-BR.md`.

### Changed

- `API_CONTRACT_VERSION` is `0.4.0`. In the contract, `CustomerAddress` lost `country` and `municipalityCode` and gained `cityCode`, `complement`, `district` and `number` (every field but `complement` is required).
- The new NF-e, NFC-e, CT-e and revenue results are Hashes for now.

## 0.3.0 (2026-11-24)

Updates the SDK to the public API contract 0.3.0 (94 operations, `spec/openapi.json`).

### Breaking

- **`invoice_package.summary`**: `total` is now a decimal string such as `"1234.50"`, not a number.
- **`companies.update`** no longer sends `taxId` (the CNPJ is immutable; the contract removed it).
- **Nullable fields.** Company (`tradeName`, address fields, `municipalReg`, `defaultServiceCode`, tax rates) and invoice (`emailStatus`, `lastEmailStatus`, `cancellationReason`, `portalFlag`) fields can be `nil`; `invoices.calculate` `classification`, `applicability` and `calculation` can be `nil`. `nfseNumber`, `dpsNumber` and `DpsSequence#lastNumber` are integers. `error.details` in a batch result can be an Array of issues or a Hash. `billing.plan` `stripe_subscription` is a boolean and `pix_subscription` a Hash or `nil`.
- `invoices.send_email` and `imports.emit` send no body when called without parameters.

- **Plan slugs.** `developer`, `growth`, `scale` and `volume` no longer exist: the slugs are `free`, `solo`, `equipe`, `empresa` and `escala`. Read `slug` as an open string; docs and tests changed.
- **`invoices.create` with `options.type` `SCHEDULE`** no longer returns an invoice: it returns a `Types::Schedule` (snake_case fields). `RECURRING` (with `options.recurrence`) behaves the same way. `IMMEDIATE` still returns a `Types::Invoice`.
- **`credits.balance`**: `Types::CreditBalance` lost `tenantId`, `overageUnits` and `overageAmountCents`; it now has `balance`, `planRemaining`, `avulsoBalance` and `hardLimit`.
- **`billing.plan`**: `usage.overage_units` and `usage.overage_amount_cents` are gone; `usage.avulso_balance` is new, and `subscription` has `stripe_portal_available`, `stripe_subscription` and `pix_subscription`. A workspace without a plan answers 404 with `code` `ERROR_NO_PLAN_ASSIGNED`.
- **Purchase preview** is `GET /credits/purchase/preview?units=N`: use `credits.preview_purchase(units:)`.
- **Types follow the contract exactly.** `Types::Invoice` lost `documentKeyVersion` and gained `substitutesInvoiceId`, `substitutionDescription` and `portalFlag`; `Types::Company` lost `deletedAt` and gained `simplesIssRate`, `simplesRate`, `municipalityAgreement` and `warnings`; `Types::InvoiceEvent` gained `source`, `portalEvent` and `portalNsu`; `Types::Webhook` gained `environment`.
- **Webhooks and environments.** A `arquivix_test_` key can no longer see or reach live webhooks, deliveries and integration connections: use a `arquivix_live_` key to manage live ones. Webhook URLs that resolve to private networks are refused by the API. `Webhooks::EVENTS` has 12 events (`nfse.invoice.taker_rejected` added).

### Added (53 operations)

- **Public plans endpoints** (no API key): `plans.list` (`GET /plans`) and `plans.get(slug)` (`GET /plans/{slug}`), both with `cycle:` (`monthly` or `annual`), returning `Types::PlanPrice` (`monthlyEquivalentCents`, `chargeTotalCents`; replaces `Types::PlanQuote`).

- `customers` (`search`, `iterate`, `get`, `update`, `remove`), `cnpj.lookup`, `service_favorites` (`list`, `create`, `remove`).
- `accountant_package` (`get`, `update`, `send_package`, `list_sends`) and `invoice_package` (`summary`, `download` ZIP).
- `invoices`: `substitute`, `overview`, `review`; `list`/`iterate` accept `customerTaxId`; `send_email` accepts `email:`.
- `schedules` (`list`, `iterate`, `get`, `update`, `pause`, `resume`, `cancel`, `runs`, `iterate_runs`).
- `imports` (`start` multipart, `list`, `get`, `emit`, `rows`, `iterate_rows`, `update_row`, `discard`, `download_template`, `download_errors`).
- `fiscal_profiles`, `service_tax_profiles`, `dps_sequence`, `fiscal_portal.status`.
- `integrations.list_providers`, `integration_connections` (12 methods) and `integration_operations` (`complete_customer`, `retry`).
- `credits.preview_purchase`; `Types::INVOICE_STATUSES` (the 10 statuses).
- Contract coverage test: `spec/openapi.json` is vendored and every operationId must be implemented and send the documented method, path, query, body and `Idempotency-Key`.
- `User-Agent: arquivix-notas-ruby/<version>` header; `ArquivixNotas::API_CONTRACT_VERSION`.
- Types can declare nested typed members (`CnpjProfile#address`, `ImportJob#counters`, `Company#municipalityAgreement`, ...); everything else stays a raw wire hash.
- RuboCop lint in CI.

### Changed

- Multipart bodies are built as binary, so `.xlsx` files and certificates with non-UTF-8 bytes are sent intact.
- README rewritten for the new resources and the new plans.

## 0.2.0

First contract the SDKs were written for.

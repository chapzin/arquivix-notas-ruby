# frozen_string_literal: true

# Ruby SDK for the Arquivix Notas API (https://notas.arquivix.com).
#
# A small, stdlib-only client (net/http, uri, json, openssl, base64) exposing
# the full Arquivix Notas surface with result-style ``[data, error]`` returns.
module ArquivixNotas
end

require_relative "arquivix_notas/version"
require_relative "arquivix_notas/error"
require_relative "arquivix_notas/util"
require_relative "arquivix_notas/types"
require_relative "arquivix_notas/transport"
require_relative "arquivix_notas/webhooks"

require_relative "arquivix_notas/resources/base"
require_relative "arquivix_notas/resources/companies"
require_relative "arquivix_notas/resources/certificates"
require_relative "arquivix_notas/resources/invoices"
require_relative "arquivix_notas/resources/webhooks"
require_relative "arquivix_notas/resources/credits"
require_relative "arquivix_notas/resources/plans"
require_relative "arquivix_notas/resources/billing"
require_relative "arquivix_notas/resources/health"
require_relative "arquivix_notas/resources/customers"
require_relative "arquivix_notas/resources/accountant_package"
require_relative "arquivix_notas/resources/schedules"
require_relative "arquivix_notas/resources/imports"
require_relative "arquivix_notas/resources/fiscal"
require_relative "arquivix_notas/resources/integrations"
require_relative "arquivix_notas/resources/cte"
require_relative "arquivix_notas/resources/external_invoices"
require_relative "arquivix_notas/resources/push"

require_relative "arquivix_notas/client"

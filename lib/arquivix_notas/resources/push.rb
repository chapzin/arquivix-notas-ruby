# frozen_string_literal: true

module ArquivixNotas
  module Resources
    # Phones that get push notices. They belong to a signed-in person: with an
    # API key the API answers 403 ERROR_USER_REQUIRED.
    class Devices < Base
      # +platform+ is "android" or "ios". Returns a Hash with "id", "platform",
      # "createdAt" and "updatedAt"; the token is never answered back.
      def register(token:, platform:)
        @t.request("POST", "/devices", json: { token: token, platform: platform })
      end

      # 404 ERROR_DEVICE_NOT_FOUND for an unknown device. Returns {"deleted" => true}.
      def delete(id)
        @t.request("DELETE", "/devices/#{Util.enc(id)}")
      end
    end

    # Push notices a signed-in person wants (with an API key: 403 ERROR_USER_REQUIRED).
    class NotificationPreferences < Base
      # Returns a Hash with "push": invoiceAuthorized, invoiceRejected,
      # invoiceViewed, invoicePaid and dasMeiReminder.
      def get
        @t.request("GET", "/notification-preferences")
      end

      # Only the notices given change, e.g. +update(invoiceViewed: false)+.
      def update(**push)
        @t.request("PUT", "/notification-preferences", json: { push: push })
      end
    end
  end
end

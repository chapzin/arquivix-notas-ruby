# frozen_string_literal: true

RSpec.describe ArquivixNotas::Webhooks do
  BODY = '{"type":"nfse.invoice.authorized","data":{"id":"inv_1"}}'
  SECRET = "whsec_test_123"
  SIGNATURE = "sha256=8f9bd040d8f717b19618ab3395ddfa4b8c176b8dc863195227b88dd85426bbbc"

  it "accepts the known HMAC-SHA256 vector" do
    expect(described_class.verify_signature(BODY, SIGNATURE, SECRET)).to be true
  end

  it "rejects a tampered body" do
    tampered = BODY.sub("inv_1", "inv_2")
    expect(described_class.verify_signature(tampered, SIGNATURE, SECRET)).to be false
  end

  it "rejects a wrong secret" do
    expect(described_class.verify_signature(BODY, SIGNATURE, "whsec_other")).to be false
  end

  it "rejects malformed or missing headers" do
    expect(described_class.verify_signature(BODY, nil, SECRET)).to be false
    expect(described_class.verify_signature(BODY, "", SECRET)).to be false
    expect(described_class.verify_signature(BODY, SIGNATURE.sub("sha256=", ""), SECRET)).to be false
    expect(described_class.verify_signature(BODY, "sha256=zzzz", SECRET)).to be false
    expect(described_class.verify_signature(BODY, SIGNATURE, "")).to be false
  end

  describe ".verify_signature_v1" do
    v1_secret = "whsec_test_123"
    v1_timestamp = "1797528000"
    v1_body = '{"id":"evt_1","type":"nfse.invoice.authorized"}'
    v1_signature = "v1=426d10cefb4f5edfa3120727c67d6553affe160f8a5a86551f93e20c04b7f2a5"
    v1_now = Time.at(1_797_528_000)

    defaults = { body: v1_body, timestamp: v1_timestamp, signature: v1_signature,
                 secret: v1_secret, now: v1_now, tolerance: 300 }

    define_method(:verify) do |**overrides|
      args = defaults.merge(overrides)
      described_class.verify_signature_v1(args[:body], args[:timestamp], args[:signature], args[:secret],
                                          now: args[:now], tolerance: args[:tolerance])
    end

    it "accepts the known vector" do
      expect(verify).to be true
      expect(verify(timestamp: " #{v1_timestamp}", signature: "#{v1_signature}\n")).to be true
    end

    it "accepts up to 300 seconds in both directions and rejects beyond" do
      expect(verify(now: v1_now + 300)).to be true
      expect(verify(now: v1_now - 300)).to be true
      expect(verify(now: v1_now + 360)).to be false
      expect(verify(now: v1_now - 360)).to be false
      expect(verify(now: v1_now + 360, tolerance: 600)).to be true
    end

    it "rejects a tampered body or a wrong secret" do
      expect(verify(body: v1_body.sub("evt_1", "evt_2"))).to be false
      expect(verify(secret: "whsec_other")).to be false
      expect(verify(secret: "")).to be false
    end

    it "rejects a missing or malformed timestamp" do
      [nil, "", "abc", "1797528000.5", "1797528001"].each do |timestamp|
        expect(verify(timestamp: timestamp)).to be(false), timestamp.inspect
      end
    end

    it "rejects a missing or malformed v1 signature" do
      hex = v1_signature.delete_prefix("v1=")
      [nil, "", hex, "sha256=#{hex}", "v1=#{hex.upcase}", v1_signature[0..-3], "v1=zzzz"].each do |signature|
        expect(verify(signature: signature)).to be(false), signature.inspect
      end
    end
  end
end

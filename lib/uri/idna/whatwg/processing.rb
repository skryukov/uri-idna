# frozen_string_literal: true

module URI
  module IDNA
    # https://url.spec.whatwg.org/#idna
    module WHATWG
      class ToASCII < UTS46::ToASCII
        # https://url.spec.whatwg.org/#forbidden-domain-code-point
        FORBIDDEN_DOMAIN_CODE_POINT = %r{[\x00-\x20#%/:<>?@\[\\\]^|\x7F]}.freeze

        def initialize(domain_name, be_strict: true)
          super(
            domain_name,
            use_std3_ascii_rules: be_strict,
            check_hyphens: false,
            check_bidi: true,
            check_joiners: true,
            transitional_processing: false,
            verify_dns_length: be_strict,
          )
        end

        # https://url.spec.whatwg.org/#concept-domain-to-ascii
        def call
          result = super
          raise Error, "Empty domain" if result.empty?

          if (pos = result.index(FORBIDDEN_DOMAIN_CODE_POINT))
            raise InvalidCodepointError, error_message(result, pos)
          end

          result
        end

        private

        def error_message(domain, pos)
          format("Codepoint U+%04X at position %d of %p not allowed in WHATWG", domain[pos].ord, pos + 1, domain)
        end
      end

      class ToUnicode < UTS46::ToUnicode
        def initialize(domain_name, be_strict: true)
          super(
            domain_name,
            use_std3_ascii_rules: be_strict,
            check_hyphens: false,
            check_bidi: true,
            check_joiners: true,
            transitional_processing: false,
          )
        end
      end
    end
  end
end

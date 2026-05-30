# frozen_string_literal: true

module LightningcssRb
  class UnknownError < Error
    attr_reader :context

    def initialize(message, context = nil)
      super(message)

      @context = context
    end

    def pretty_print
      <<~PP
        #{self.class.name}: #{message}
        #{JSON.pretty_generate(context)}
      PP
    end
  end
end

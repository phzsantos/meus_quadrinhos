# frozen_string_literal: true

require "rails_helper"

RSpec.describe(WelcomeHelper, type: :helper) do
  describe "#reading_activity_summary" do
    it "renders the none message when total is zero" do
      expect(helper.reading_activity_summary(0)).to(eq("<strong>Nenhum</strong> quadrinho lido no último ano"))
    end

    it "renders the singular message when total is one" do
      expect(helper.reading_activity_summary(1)).to(eq("<strong>1</strong> quadrinho lido no último ano"))
    end

    it "renders the plural message when total is greater than one" do
      expect(helper.reading_activity_summary(3)).to(eq("<strong>3</strong> quadrinhos lidos no último ano"))
    end
  end
end

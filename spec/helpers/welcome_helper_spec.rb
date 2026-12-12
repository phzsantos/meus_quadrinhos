# frozen_string_literal: true

require "rails_helper"

RSpec.describe(WelcomeHelper, type: :helper) do
  describe "#reading_activity_summary" do
    it "renders the none message when total is zero" do
      expect(helper.reading_activity_summary(0)).to(eq("<strong>Nenhuma</strong> leitura no último ano"))
    end

    it "renders the singular message when total is one" do
      expect(helper.reading_activity_summary(1)).to(eq("<strong>1</strong> leitura no último ano"))
    end

    it "renders the plural message when total is greater than one" do
      expect(helper.reading_activity_summary(3)).to(eq("<strong>3</strong> leituras no último ano"))
    end
  end
end

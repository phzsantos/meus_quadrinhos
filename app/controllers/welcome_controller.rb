# frozen_string_literal: true

class WelcomeController < ApplicationController
  before_action :authenticate_user!

  def index
    @dashboard = Welcome::Dashboard::Organizer.call(
      user: current_user,
      start_date: 2.years.ago.beginning_of_month,
      end_date: Time.current.end_of_month,
    )
  end
end

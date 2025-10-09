# frozen_string_literal: true
require 'rails_helper'

RSpec.describe "weather/index.html.erb", type: :view do
  before do
    render
  end

  it "renders the main heading" do
    expect(rendered).to have_selector("h1", text: "Weather Forecast")
  end

  it "renders the weather form" do
    expect(rendered).to have_selector("form#weather-form")
  end

  it "renders all address fields" do
    expect(rendered).to have_field("area", placeholder: "e.g., Madhapur")
    expect(rendered).to have_field("city", placeholder: "e.g., Hyderabad")
    expect(rendered).to have_field("country", placeholder: "e.g., India")
    expect(rendered).to have_field("zip", placeholder: "Optional")
  end

  it "renders the submit button" do
    expect(rendered).to have_selector("button#submit-btn", text: "Get Weather")
  end

  it "renders the weather result container" do
    expect(rendered).to have_selector("div#weather-result.weather-card.hidden")
  end

  it "renders the error message div" do
    expect(rendered).to have_selector("div#error-message.hidden")
  end

  it "renders cache indicator element" do
    expect(rendered).to have_selector("#cache-info.cache-indicator")
  end
end

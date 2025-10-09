class WeatherController < ApplicationController
  def get_weather
    address = params[:address].to_s.strip.presence
    zip = params[:zip].to_s.strip.presence
    if address.blank? && zip.blank?
      return render json: { error: "Provide address or zip" }, status: :unprocessable_entity
    end
    service = Apis::WeatherService.new
    data = service.call(address: address, zip: zip)

    if data[:error]
      render json: { error: data[:error] }, status: :unprocessable_entity
    else
      render json: data.slice(
        :temperature,
        :feels_like,
        :humidity,
        :temp_min,
        :temp_max,
        :description,
        :from_cache,
        :zip
      )
    end
  end
end

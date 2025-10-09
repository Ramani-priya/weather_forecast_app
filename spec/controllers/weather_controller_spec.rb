# frozen_string_literal: true

require 'rails_helper'

RSpec.describe WeatherController, type: :controller do
  describe 'POST #get_weather' do
    let(:service) { instance_double(Apis::WeatherService) }

    before do
      allow(Apis::WeatherService).to receive(:new).and_return(service)
    end

    context 'when service returns valid data' do
      let(:response_data) do
        {
          temperature: 30,
          feels_like: 31,
          humidity: 60,
          temp_min: 28,
          temp_max: 34,
          description: 'clear sky',
          from_cache: false,
          zip: '500081'
        }
      end

      it 'renders JSON with weather details' do
        allow(service).to receive(:call).and_return(response_data)

        post :get_weather, params: { address: 'Hyderabad, India', zip: '500081' }, as: :json

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['temperature']).to eq(30)
      end
    end

    context 'when service returns error' do
      it 'renders unprocessable entity with error message' do
        allow(service).to receive(:call).and_return({ error: 'Something went wrong' })

        post :get_weather, params: { address: 'Bad Input' }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['error']).to eq('Something went wrong')
      end
    end
  end
end

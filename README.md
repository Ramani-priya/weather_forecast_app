# README

* Weather Forecast Application
* Overview
    Fetch real-time weather by address or ZIP code, using:

    OpenWeatherMap – weather data

    OpenCageData – geocoding

    Redis – caching (30 min TTL)

* Ruby version
    Ruby 3.2.2
    Rails >= 7.0

* System dependencies
    Redis (for caching)

    Bundler (gem install bundler)

    Faraday (gem install faraday)

    RSpec (gem install rspec)

* Configuration
    Copy environment variables in .env or set in system:
        WEATHER_API_KEY=<your_openweathermap_api_key>
        GEOCODE_API_KEY=<your_opencagedata_api_key>

    config/external_api_details.yml:

    third_party:
    weather:
        api_key: <%= ENV.fetch("WEATHER_API_KEY", "dummy") %>
        base_url: https://api.openweathermap.org/data/2.5/weather
    geocode:
        api_key: <%= ENV.fetch("GEOCODE_API_KEY", "dummy") %>
        base_url: https://api.opencagedata.com/geocode/v1/json

* How to run:
    bundle install
    rails db:create db:migrate
    rails server

* How to run tests:
    rails db:create db:migrate RAILS_ENV=test
    bundle exec rspec file_path

* Usage (UI)

Fill Area, City, Country, ZIP in the form

Click Get Weather

Weather displayed dynamically with:

{
  "location": "Asia/Kolkata",
  "temperature": 29.5,
  "feels_like": 31.0,
  "humidity": 70,
  "temp_min": 28.0,
  "temp_max": 30.0,
  "description": "clear sky",
  "from_cache": false,
  "zip": "500081"
}

from_cache: true → cached data

* Architecture & Object Decomposition

    WeatherController – handles request/response

    WeatherService – orchestrates caching, geocoding, and weather fetch

    fetch_from_cache, cache_result, fetch_weather, geocode

    GeocoderService – converts address/ZIP → lat/lng

    Redis – caches weather by ZIP

    Clear separation of responsibilities & dependency injection for testability

* Error Handling

    WeatherError → weather API issues

    GeocodeError → geocoding issues

    All errors logged; returned as { error: message } JSON

* Caching

    Key: weather:zip:<ZIP>

    TTL: 30 minutes

    Reduces external API calls; improves performance

* Testing

    RSpec

        Test cases: cache hit/miss, valid address/ZIP, API failures

* Best Practices Implemented

    Service objects, SRP, dependency injection

    Encapsulation, method decomposition

    Redis caching, logging, and error handling

    Enterprise naming conventions and testability
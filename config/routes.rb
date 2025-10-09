Rails.application.routes.draw do
  Rails.application.routes.draw do
    root "weather#index"
    post "weather/get_weather", to: "weather#get_weather"
  end
end

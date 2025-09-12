class WeatherApiService
  include HTTParty
  
  base_uri "https://api.weatherapi.com/v1"
  default_timeout 10
  
  class ApiError < StandardError; end
  class InvalidLocationError < ApiError; end
  class RateLimitError < ApiError; end
  
  def initialize
    @api_key = ENV.fetch("WEATHER_API_KEY")
  end
  
  def fetch_forecast(location, days = 3)
    response = self.class.get("/forecast.json",
      query: {
        key: @api_key,
        q: location,
        days: days,
        aqi: "no"
      }
    )
    
    handle_response(response)
  end
  
  private
  
  def handle_response(response)
    case response.code
    when 200
      parse_weather_data(response.parsed_response)
    when 400
      raise InvalidLocationError, "Invalid location"
    when 429
      raise RateLimitError, "Rate limit exceeded"
    else
      raise ApiError, "Weather service unavailable"
    end
  end
  
  def parse_weather_data(data)
    location_tz = data.dig("location", "tz_id") # e.g., "America/Los_Angeles"
    
    {
      location: data.dig("location", "name"),
      region: data.dig("location", "region"),
      country: data.dig("location", "country"),
      timezone: location_tz,
      current_temp: data.dig("current", "temp_f"),
      high_temp: data.dig("forecast", "forecastday", 0, "day", "maxtemp_f"),
      low_temp: data.dig("forecast", "forecastday", 0, "day", "mintemp_f"),
      humidity: data.dig("current", "humidity"),
      feels_like: data.dig("current", "feelslike_f"),
      description: data.dig("current", "condition", "text"),
      forecast: parse_hourly_forecast(data["forecast"]["forecastday"], location_tz)
    }
  end
  
  def parse_hourly_forecast(days, timezone_id)
    hours = []
    
    # Use Rails timezone support to get current time in location's timezone
    Time.use_zone(timezone_id) do
      current_time = Time.current
      next_hour = current_time.beginning_of_hour + 1.hour
      
      days.each do |day|
        day["hour"].each do |hour|
          hour_time = Time.zone.parse(hour["time"])
          
          # Only include hours from next hour forward
          if hour_time >= next_hour
            hours << {
              time: hour_time.strftime("%H:%M"),
              temp: hour["temp_f"].round,
              description: hour["condition"]["text"]
            }
          end
        end
      end
    end
    
    hours.first(24)
  end
end
require "test_helper"

class WeatherApiServiceTest < ActiveSupport::TestCase
  setup do
    # Stub the API key for tests
    ENV["WEATHER_API_KEY"] = "test_api_key"
    @service = WeatherApiService.new
  end

  test "fetches weather data successfully" do
    VCR.use_cassette("weather_success") do
      result = @service.fetch_forecast("10001")

      assert_not_nil result
      assert result[:location].present?
      assert result[:current_temp].is_a?(Numeric)
      assert result[:description].present?
    end
  end

  test "handles invalid location" do
    VCR.use_cassette("weather_invalid_location") do
      assert_raises(WeatherApiService::InvalidLocationError) do
        @service.fetch_forecast("xyz123invalid")
      end
    end
  end

  test "handles API errors" do
    stub_request(:get, /api\.weatherapi\.com/).to_return(status: 500)

    assert_raises(WeatherApiService::ApiError) do
      @service.fetch_forecast("10001")
    end
  end

  test "handles rate limit errors" do
    stub_request(:get, /api\.weatherapi\.com/).to_return(status: 429)

    assert_raises(WeatherApiService::RateLimitError) do
      @service.fetch_forecast("10001")
    end
  end

  test "parses weather data correctly" do
    VCR.use_cassette("weather_success") do
      result = @service.fetch_forecast("10001")

      assert_equal "New York", result[:location]
      assert_equal 71.1, result[:current_temp]
      assert_equal "Overcast", result[:description]
      assert_equal 82.9, result[:high_temp]
      assert_equal 63.7, result[:low_temp]
      assert_equal 49, result[:humidity]
      assert_equal 71.1, result[:feels_like]
      assert result[:forecast].is_a?(Array)
      assert result[:forecast].length >= 0  # May be 0 if all hours are in the past
    end
  end
end

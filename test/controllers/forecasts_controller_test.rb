require "test_helper"

class ForecastsControllerTest < ActionDispatch::IntegrationTest
  setup do
    # Stub the API key for tests
    ENV["WEATHER_API_KEY"] = "test_api_key"
  end

  test "should get index" do
    get root_url
    assert_response :success
    assert_select "h1", /WeatherZip/i
  end

  test "should show forecast for valid location" do
    WeatherApiService.any_instance.stubs(:fetch_forecast).returns({
      location: "New York",
      region: "New York",
      country: "United States of America",
      current_temp: 72.0,
      high_temp: 80.0,
      low_temp: 65.0,
      humidity: 60,
      feels_like: 75.0,
      description: "Sunny",
      forecast: []
    })

    get forecast_url(location: "10001")
    assert_response :success
  end

  test "should redirect when location missing" do
    get forecast_url
    assert_redirected_to root_url
  end

  test "should handle invalid location error" do
    WeatherApiService.any_instance.stubs(:fetch_forecast).raises(WeatherApiService::InvalidLocationError.new("Invalid location"))

    get forecast_url(location: "invalid")
    assert_redirected_to root_url
    assert_equal "Invalid location", flash[:alert]
  end

  test "should handle API error" do
    WeatherApiService.any_instance.stubs(:fetch_forecast).raises(WeatherApiService::ApiError.new("API error"))

    get forecast_url(location: "10001")
    assert_redirected_to root_url
    assert_equal "Weather service temporarily unavailable", flash[:alert]
  end

  test "should use caching for repeated requests" do
    mock_data = {
      location: "New York",
      region: "New York",
      country: "United States of America",
      current_temp: 72.0,
      high_temp: 80.0,
      low_temp: 65.0,
      humidity: 60,
      feels_like: 75.0,
      description: "Sunny",
      forecast: []
    }

    # First request should call the API
    WeatherApiService.any_instance.expects(:fetch_forecast).once.returns(mock_data)

    get forecast_url(location: "10001")
    assert_response :success

    # Second request should use cache (API should not be called again)
    get forecast_url(location: "10001")
    assert_response :success
  end
end

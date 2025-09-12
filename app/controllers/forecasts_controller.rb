class ForecastsController < ApplicationController

  def index
    # Display search form
  end

  def show
    if params[:location].blank?
      redirect_to root_path, alert: t('errors.location_required')
      return
    end

    result = cache_service.fetch(params[:location]) do
      weather_service.fetch_forecast(params[:location])
    end

    @weather_data = result[:data]
    @from_cache = result[:from_cache]

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  rescue WeatherApiService::InvalidLocationError => e
    redirect_to root_path, alert: t('errors.invalid_location')
  rescue WeatherApiService::ApiError => e
    redirect_to root_path, alert: t('errors.weather_service_unavailable')
  end


  private

  def weather_service
    @weather_service ||= WeatherApiService.new
  end

  def cache_service
    @cache_service ||= CacheService.new
  end
end

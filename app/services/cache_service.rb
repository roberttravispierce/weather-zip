class CacheService
  CACHE_DURATION = 30.minutes

  def fetch(key)
    cached = Rails.cache.read(cache_key(key))

    if cached
      { data: cached, from_cache: true }
    elsif block_given?
      fresh_data = yield
      Rails.cache.write(cache_key(key), fresh_data, expires_in: CACHE_DURATION)
      { data: fresh_data, from_cache: false }
    else
      { data: nil, from_cache: false }
    end
  end

  private

  def cache_key(location)
    # Extract ZIP if present, otherwise use full location
    zip = location.to_s[/\b(\d{5})\b/, 1]
    key = zip || location.to_s.downcase.gsub(/[^a-z0-9]/, "_")
    "weather:#{key}"
  end
end

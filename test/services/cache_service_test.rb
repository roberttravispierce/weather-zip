require "test_helper"

class CacheServiceTest < ActiveSupport::TestCase
  setup do
    @service = CacheService.new
    Rails.cache.clear
  end

  test "returns cached data when available" do
    cache_key = @service.send(:cache_key, "10001")
    Rails.cache.write(cache_key, { temp: 75 }, expires_in: 30.minutes)

    result = @service.fetch("10001")

    assert_equal({ temp: 75 }, result[:data])
    assert result[:from_cache]
  end

  test "yields block and caches result when no cached data" do
    block_called = false
    fresh_data = { temp: 80 }

    result = @service.fetch("10001") do
      block_called = true
      fresh_data
    end

    assert block_called
    assert_equal fresh_data, result[:data]
    assert_not result[:from_cache]

    # Verify data was cached
    cache_key = @service.send(:cache_key, "10001")
    cached = Rails.cache.read(cache_key)
    assert_equal fresh_data, cached
  end

  test "extracts ZIP code from location string" do
    result = @service.fetch("New York, NY 10001") do
      { temp: 70 }
    end

    # Should cache using ZIP code
    cache_key = @service.send(:cache_key, "New York, NY 10001")
    cached = Rails.cache.read(cache_key)
    assert_equal({ temp: 70 }, cached)
  end

  test "uses sanitized location when no ZIP code present" do
    result = @service.fetch("New York City") do
      { temp: 68 }
    end

    # Should cache using sanitized location
    cache_key = @service.send(:cache_key, "New York City")
    cached = Rails.cache.read(cache_key)
    assert_equal({ temp: 68 }, cached)
  end
end

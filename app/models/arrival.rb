class Arrival
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :line_name, :string
  attribute :platform, :string
  attribute :destination_name, :string
  attribute :time_to_station, :integer
  attribute :current_location, :string
  attribute :arrival_time, :string

  def self.from_api(data)
    new(
      line_name: data["lineName"],
      platform: data["platformName"],
      destination_name: data["destinationName"],
      time_to_station: format_time_to_station(data["timeToStation"]),
      current_location: data["currentLocation"],
      arrival_time: format_expected_arrival(data["expectedArrival"]),
    )
  end

  def display_time
    time_to_station > 0 ? "#{time_to_station} mins" : "Due"
  end

  private

  def self.format_expected_arrival(time)
    Time.parse(time).strftime("%H:%M")
  end

  def self.format_time_to_station(data)
    return if data.nil?
    return 0 if data.zero?

    # round up
    (data / 60.0).round
  end
end

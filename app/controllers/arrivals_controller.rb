class ArrivalsController < ApplicationController
  def index
    station_id = "940GZZLUGPS"
    @station = TflService.station(station_id: station_id)
    @arrivals = TflService.arrivals(station_id: station_id)
    @platforms = @arrivals&.keys
  end
end

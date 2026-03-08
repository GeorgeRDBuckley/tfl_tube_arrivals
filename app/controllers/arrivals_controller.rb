class ArrivalsController < ApplicationController
  def index
    @arrivals = TflService.arrivals(station_id: params[:station_id])
  end
end
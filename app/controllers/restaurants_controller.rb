class RestaurantsController < ApplicationController
  def index
    @restaurants = Restaurant.select(:id, :name)

    render json: @restaurants
  end

  def show
    @restaurant = Restaurant.select(:id, :name).find(params[:id])

    render json: @restaurant
  end
end

class MenusController < ApplicationController
  def index
    @menus = Menu.select(:id, :name, :restaurant_id)
    @menus = @menus.where(restaurant_id: params[:restaurant_id]) if params[:restaurant_id].present?

    render json: @menus
  end

  def show
    @menu = Menu.select(:id, :name, :restaurant_id).find(params[:id])

    render json: @menu
  end
end

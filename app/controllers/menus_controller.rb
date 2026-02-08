class MenusController < ApplicationController
  def index
    @menus = Menu.select(:id, :name)

    render json: @menus
  end

  def show
    @menu = Menu.select(:id, :name).find(params[:id])

    render json: @menu
  end
end

class MenuItemsController < ApplicationController
  before_action :set_menu

  def index
    @menu_items = @menu.menu_items.select(:id, :name, :price)

    render json: @menu_items
  end

  private

  def set_menu
    @menu = Menu.select(:id).find(params[:menu_id])
  end
end

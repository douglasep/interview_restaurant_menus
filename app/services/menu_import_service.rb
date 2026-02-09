# frozen_string_literal: true

# MenuImportService is responsible for parsing a JSON structure of restaurants, menus, and menu items, and persisting them to the database.
# It parses a JSON structure of restaurants/menus/menu_items and persists them
# Returns structured logs for every item processed, with a per-item success/fail result.
# Fails fast if the JSON has invalid data or missing required structure, otherwise attempts to process
class MenuImportService
  Result = Struct.new(:success, :logs, :error, keyword_init: true) do
    alias_method :success?, :success
  end

  def self.call(json)
    new(json).call
  end

  def initialize(json)
    @data = json
    @logs = []
  end

  def call
    restaurants = @data["restaurants"]
    unless restaurants.is_a?(Array) && restaurants.any?
      return Result.new(success: false, logs: @logs, error: "JSON must contain a non empty restaurants array")
    end

    # Rollback in case any record is invalid
    ActiveRecord::Base.transaction do
      restaurants.each { |restaurant_data| import_restaurant(restaurant_data) }
    end

    success = @logs.none? { |log| log[:status] == "fail" }
    Result.new(success: success, logs: @logs)
  rescue ActiveRecord::RecordInvalid => e
    Result.new(success: false, logs: @logs, error: "Import aborted: #{e.message}")
  end

  private

  def import_restaurant(restaurant_data)
    restaurant_name = restaurant_data["name"].to_s.strip
    if restaurant_name.blank?
      @logs << log(restaurant: "blank", status: "fail", message: "Restaurant name is blank")
      return
    end

    restaurant = Restaurant.find_or_create_by!(name: restaurant_name)

    menus_data = restaurant_data["menus"]
    unless menus_data.is_a?(Array) && menus_data.any?
      @logs << log(restaurant: restaurant_name, status: "fail", message: "No menus found for restaurant")
      return
    end

    menus_data.each { |menu_data| import_menu(restaurant, menu_data) }
  end

  def import_menu(restaurant, menu_data)
    menu_name = menu_data["name"].to_s.strip
    if menu_name.blank?
      @logs << log(restaurant: restaurant.name, menu: "blank", status: "fail", message: "Menu name is blank")
      return
    end

    menu = restaurant.menus.find_or_create_by!(name: menu_name)

    # Support both "menu_items" and "dishes" keys
    items_data = menu_data["menu_items"] || menu_data["dishes"]
    unless items_data.is_a?(Array) && items_data.any?
      @logs << log(restaurant: restaurant.name, menu: menu_name, status: "fail", message: "No menu items found for menu")
      return
    end

    seen_in_menu = Set.new
    items_data.each do |item_data|
      import_menu_item(restaurant, menu, item_data, seen_in_menu)
    end
  end

  def import_menu_item(restaurant, menu, item_data, seen_in_menu)
    item_name  = item_data["name"].to_s.strip
    item_price = item_data["price"]

    if item_name.blank?
      @logs << log(
        restaurant: restaurant.name, menu: menu.name, item: "blank",
        status: "fail", message: "Menu item name is blank"
      )
      return
    end

    if item_price.nil?
      @logs << log(
        restaurant: restaurant.name, menu: menu.name, item: item_name,
        status: "fail", message: "Menu item price is missing"
      )
      return
    end

    # Skip duplicates within the same menu (e.g. "Chicken Wings" listed twice)
    if seen_in_menu.include?(item_name)
      @logs << log(
        restaurant: restaurant.name, menu: menu.name, item: item_name,
        price: item_price, status: "skipped",
        message: "Duplicate item in menu skipped"
      )
      return
    end
    seen_in_menu.add(item_name)

    menu_item = restaurant.menu_items.find_or_create_by!(name: item_name)

    menu_entry = MenuEntry.find_or_initialize_by(menu: menu, menu_item: menu_item)
    menu_entry.price = item_price
    menu_entry.save!

    @logs << log(
      restaurant: restaurant.name, menu: menu.name, item: item_name,
      price: item_price, status: "success",
      message: menu_item.previously_new_record? ? "Created" : "Already existed linked to menu"
    )
  rescue ActiveRecord::RecordInvalid => e
    @logs << log(
      restaurant: restaurant.name, menu: menu.name, item: item_name,
      price: item_price, status: "fail", message: e.message
    )
    raise # re-raise to roll back the transaction
  end

  def log(restaurant: nil, menu: nil, item: nil, price: nil, status:, message:)
    {
      restaurant: restaurant,
      menu: menu,
      item: item,
      price: price,
      status: status,
      message: message
    }.compact
  end
end

FactoryBot.define do
  factory :menu_import_json, class: HashWithIndifferentAccess do
    transient do
      restaurants { [ { name: "Test Restaurant", menus: [ { name: "lunch", menu_items: [ { name: "Burger", price: 10.00 } ] } ] } ] }
    end

    initialize_with do
      new({ restaurants: restaurants })
    end

    trait :missing_restaurants_key do
      transient do
        restaurants { nil }
      end

      initialize_with { new({ menus: [] }) }
    end

    trait :empty_restaurants do
      initialize_with { new({ restaurants: [] }) }
    end

    trait :blank_restaurant_name do
      transient do
        restaurants { [ { name: "", menus: [] } ] }
      end
    end

    trait :blank_menu_name do
      transient do
        restaurants { [ { name: "Test", menus: [ { name: "", menu_items: [] } ] } ] }
      end
    end

    trait :missing_menu_items do
      transient do
        restaurants { [ { name: "Test", menus: [ { name: "lunch" } ] } ] }
      end
    end

    trait :missing_item_price do
      transient do
        restaurants { [ { name: "Test", menus: [ { name: "lunch", menu_items: [ { name: "Soup" } ] } ] } ] }
      end
    end

    trait :blank_item_name do
      transient do
        restaurants { [ { name: "Test", menus: [ { name: "lunch", menu_items: [ { name: "", price: 10.00 } ] } ] } ] }
      end
    end

    trait :with_dishes_key do
      transient do
        restaurants { [ { name: "Dish Place", menus: [ { name: "dinner", dishes: [ { name: "Steak", price: 25.00 } ] } ] } ] }
      end
    end

    trait :with_duplicate_item do
      transient do
        restaurants do
          [ {
            name: "Casa del Poppo",
            menus: [ {
              name: "lunch",
              menu_items: [
                { name: "Chicken Wings", price: 9.00 },
                { name: "Chicken Wings", price: 9.00 }
              ]
            } ]
          } ]
        end
      end
    end

    trait :with_same_item_different_prices do
      transient do
        restaurants do
          [ {
            name: "Poppo's Cafe",
            menus: [
              { name: "lunch", menu_items: [ { name: "Burger", price: 9.00 } ] },
              { name: "dinner", menu_items: [ { name: "Burger", price: 15.00 } ] }
            ]
          } ]
        end
      end
    end
  end
end

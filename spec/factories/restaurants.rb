FactoryBot.define do
  factory :restaurant do
    name { Faker::Restaurant.unique.name }

    trait :with_menus do
      after(:create) do |restaurant|
        create_list(:menu, 3, restaurant: restaurant)
      end
    end
  end
end

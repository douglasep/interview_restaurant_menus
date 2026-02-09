FactoryBot.define do
  factory :menu_item do
    association :menu
    association :restaurant

    name { Faker::Food.unique.dish }
    price { Faker::Commerce.price(range: 5.0..50.0) }

    trait :invalid_price do
      price { Faker::Number.negative(from: -10, to: -1) }
    end

    trait :free do
      price { 0.00 }
    end

    trait :invalid_name do
      name { 'Invalid "Name"' }
    end
  end
end

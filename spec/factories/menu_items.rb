FactoryBot.define do
  factory :menu_item do
    association :restaurant

    name { Faker::Food.unique.dish }

    trait :invalid_name do
      name { 'Invalid "Name"' }
    end
  end
end

FactoryBot.define do
  factory :menu do
    association :restaurant

    name { Faker::Food.unique.dish }
  end
end

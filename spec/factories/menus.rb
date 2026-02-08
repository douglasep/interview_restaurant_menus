FactoryBot.define do
  factory :menu do
    name { Faker::Food.unique.dish }
  end
end

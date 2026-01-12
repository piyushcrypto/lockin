# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Create sample users
users = []

user_data = [
  { name: "Priya Sharma", username: "priya_travels", email: "priya@example.com", bio: "Mountain lover 🏔️ Always chasing sunrises and good chai. Based in Mumbai but my heart is in the Himalayas.", location: "Mumbai", age: 28, gender: :female, verified: true },
  { name: "Rahul Mehta", username: "wandering_rahul", email: "rahul@example.com", bio: "Solo traveler turned travel buddy finder. 50+ trips across India. Let's explore together!", location: "Delhi", age: 32, gender: :male, verified: true },
  { name: "Ananya Patel", username: "ananya_adventures", email: "ananya@example.com", bio: "Beach bum & foodie 🌊 Looking for travel partners who appreciate good food and chill vibes.", location: "Bangalore", age: 26, gender: :female, verified: false },
  { name: "Vikram Singh", username: "vikram_on_wheels", email: "vikram@example.com", bio: "Road trip enthusiast with a Thar. Always looking for co-pilots for epic adventures.", location: "Jaipur", age: 30, gender: :male, verified: true },
  { name: "Sneha Nair", username: "sneha_explores", email: "sneha@example.com", bio: "Wildlife photographer and nature lover. Seeking travel buddies for off-beat destinations.", location: "Kochi", age: 29, gender: :female, verified: false },
]

user_data.each do |data|
  user = User.find_or_create_by!(email: data[:email]) do |u|
    u.password = "password123"
    u.password_confirmation = "password123"
    u.name = data[:name]
    u.username = data[:username]
    u.bio = data[:bio]
    u.location = data[:location]
    u.age = data[:age]
    u.gender = data[:gender]
    u.verified = data[:verified]
  end
  users << user
  puts "  ✓ Created user: #{user.name}"
end

# Create sample trips
trip_data = [
  {
    user: users[0],
    title: "Spiti Valley Winter Expedition ❄️",
    description: "Join me for a magical winter trip to Spiti Valley! We'll explore frozen lakes, ancient monasteries, and stargazing under the clearest skies. Perfect for photographers and adventure seekers. I've done this route before so navigation won't be an issue.\n\nItinerary includes: Kaza, Kibber, Key Monastery, Chandratal (if accessible), and Pin Valley.\n\nLooking for 2-3 people who can handle the cold and altitude!",
    location: "Spiti Valley",
    start_date: Date.current + 15.days,
    mode_of_travel: "Roadtrip",
    max_people: 4,
    people_joined: 1,
    private_car: true,
    preferred_gender: :any,
    trip_duration: 8,
    budget_per_person: 18000,
    budget_tier: :economy,
    sponsoring: false
  },
  {
    user: users[1],
    title: "Weekend Getaway to Rishikesh",
    description: "Quick escape from Delhi to Rishikesh! Planning river rafting, camping by the Ganga, and some cafe hopping in Laxman Jhula. Great for beginners - I'll take care of all the bookings.\n\nPerfect for those who need a weekend break without too much planning hassle.",
    location: "Rishikesh",
    start_date: Date.current + 5.days,
    mode_of_travel: "Bus",
    max_people: 6,
    people_joined: 3,
    private_car: false,
    preferred_gender: :any,
    trip_duration: 3,
    budget_per_person: 5000,
    budget_tier: :budget,
    sponsoring: false
  },
  {
    user: users[2],
    title: "Goa Beach Hopping & Food Tour 🏖️",
    description: "South Goa vibes! Looking for fellow foodies and beach lovers to explore hidden beaches, amazing seafood shacks, and sunset spots. I know all the local gems that tourists miss.\n\nPlan: Beach hopping during the day, food tours in the evening, and maybe some kayaking if we're up for it!",
    location: "Goa",
    start_date: Date.current + 20.days,
    mode_of_travel: "Flight",
    max_people: 4,
    people_joined: 1,
    private_car: false,
    preferred_gender: :female,
    trip_duration: 5,
    budget_per_person: 15000,
    budget_tier: :comfortable,
    sponsoring: false
  },
  {
    user: users[3],
    title: "Rajasthan Heritage Road Trip 🏰",
    description: "Epic road trip through Rajasthan in my Thar! Covering Jaipur → Jodhpur → Jaisalmer → Udaipur. We'll explore majestic forts, sleep under stars in the Thar Desert, and experience royal Rajasthani hospitality.\n\nI've got the car sorted - just need co-travelers to share fuel costs and good company!",
    location: "Rajasthan",
    start_date: Date.current + 25.days,
    mode_of_travel: "Roadtrip",
    max_people: 3,
    people_joined: 1,
    private_car: true,
    preferred_gender: :any,
    trip_duration: 10,
    budget_per_person: 25000,
    budget_tier: :comfortable,
    sponsoring: false
  },
  {
    user: users[4],
    title: "Wildlife Safari: Jim Corbett",
    description: "Tiger spotting expedition to Jim Corbett National Park! Early morning and evening safaris, photography sessions, and nature walks. I'm a wildlife photographer and can share tips for capturing amazing shots.\n\nLooking for wildlife enthusiasts who don't mind early 5 AM starts!",
    location: "Jim Corbett",
    start_date: Date.current + 12.days,
    mode_of_travel: "Train",
    max_people: 5,
    people_joined: 2,
    private_car: false,
    preferred_gender: :any,
    trip_duration: 4,
    budget_per_person: 12000,
    budget_tier: :economy,
    sponsoring: false
  },
  {
    user: users[0],
    title: "Ladakh: Leh to Nubra Valley",
    description: "Dream trip to Ladakh! Flying into Leh and then exploring Nubra Valley, Pangong Lake, and Khardung La. Will rent bikes for some stretches.\n\nThis is a bucket list trip - looking for adventurous souls ready for high altitude and breathtaking views!",
    location: "Ladakh",
    start_date: Date.current + 45.days,
    mode_of_travel: "Flight",
    max_people: 4,
    people_joined: 1,
    private_car: false,
    preferred_gender: :any,
    trip_duration: 7,
    budget_per_person: 35000,
    budget_tier: :lavish,
    sponsoring: true
  },
  {
    user: users[1],
    title: "Budget Backpacking: Hampi",
    description: "Exploring the ruins of Vijayanagara Empire on a shoestring budget! Staying in hostels, renting bicycles, and soaking in the boulder-strewn landscape.\n\nPerfect for history buffs and budget travelers. Let's discover ancient temples and share stories over bonfires.",
    location: "Hampi",
    start_date: Date.current + 8.days,
    mode_of_travel: "Train",
    max_people: 6,
    people_joined: 2,
    private_car: false,
    preferred_gender: :any,
    trip_duration: 4,
    budget_per_person: 6000,
    budget_tier: :budget,
    sponsoring: false
  },
  {
    user: users[3],
    title: "Coorg Coffee Estate Experience",
    description: "Relaxing trip to the Scotland of India! Staying at a coffee estate, nature walks, waterfalls, and lots of filter coffee. ☕\n\nLooking for chill travel buddies who enjoy slower travel and appreciating nature.",
    location: "Coorg",
    start_date: Date.current + 18.days,
    mode_of_travel: "Roadtrip",
    max_people: 4,
    people_joined: 2,
    private_car: true,
    preferred_gender: :any,
    trip_duration: 3,
    budget_per_person: 8000,
    budget_tier: :comfortable,
    sponsoring: false
  },
]

trip_data.each do |data|
  trip = Trip.find_or_create_by!(title: data[:title], user: data[:user]) do |t|
    t.description = data[:description]
    t.location = data[:location]
    t.start_date = data[:start_date]
    t.mode_of_travel = data[:mode_of_travel]
    t.max_people = data[:max_people]
    t.people_joined = data[:people_joined]
    t.private_car = data[:private_car]
    t.preferred_gender = data[:preferred_gender]
    t.trip_duration = data[:trip_duration]
    t.budget_per_person = data[:budget_per_person]
    t.budget_tier = data[:budget_tier]
    t.sponsoring = data[:sponsoring]
  end
  puts "  ✓ Created trip: #{trip.title}"
end

puts ""
puts "🎉 Seeding complete!"
puts ""
puts "📊 Summary:"
puts "   #{User.count} users"
puts "   #{Trip.count} trips"
puts ""
puts "🔐 Login credentials for all users:"
puts "   Email: <any email above>"
puts "   Password: password123"
puts ""
puts "🚀 Start the server with: bin/dev"

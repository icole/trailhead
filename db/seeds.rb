# Create a test user
user = User.create!(
  email_address: "test@example.com",
  password: "password123"
)

# Create test tracks for different hobbies
photography_track = user.tracks.create!(
  name: "Photography Basics",
  status: "active",
  notes: "Learning the fundamentals of photography"
)

cooking_track = user.tracks.create!(
  name: "Cooking Skills",
  status: "active",
  notes: "Building culinary expertise"
)

# Create photography course
photo_course = photography_track.resources.create!(
  title: "Digital Photography Masterclass",
  provider: "Online Academy",
  external_url: "https://example.com/photography-course"
)

# Create photography tasks
photo_tasks = [
  "Introduction to Camera Settings",
  "Understanding Aperture",
  "Mastering Shutter Speed",
  "ISO and Exposure",
  "Composition Techniques",
  "Lighting Fundamentals",
  "Post-Processing Basics"
]

photo_tasks.each_with_index do |task_title, index|
  photo_course.resource_units.create!(
    title: task_title,
    position: index + 1,
    required: true,
    duration_minutes: 30,
    completed: index < 2 # Mark first 2 as completed for demo
  )
end

# Create cooking course
cooking_course = cooking_track.resources.create!(
  title: "Essential Cooking Techniques",
  provider: "Culinary Institute",
  external_url: "https://example.com/cooking-course"
)

# Create cooking tasks
cooking_tasks = [
  "Knife Skills Basics",
  "Understanding Heat Control",
  "Sautéing Techniques",
  "Roasting Methods",
  "Sauce Making Fundamentals",
  "Seasoning and Flavor Building"
]

cooking_tasks.each_with_index do |task_title, index|
  cooking_course.resource_units.create!(
    title: task_title,
    position: index + 1,
    required: true,
    duration_minutes: 25,
    completed: index == 0 # Mark first one as completed for demo
  )
end

puts "Seed data created successfully!"
puts "User: #{user.email_address}"
puts "Tracks: #{user.tracks.count}"
puts "Photography Course: #{photo_course.title} (#{photo_course.resource_units.count} tasks)"
puts "Cooking Course: #{cooking_course.title} (#{cooking_course.resource_units.count} tasks)"
puts "Total Tasks: #{ResourceUnit.count}"
puts "Completed Tasks: #{ResourceUnit.where(completed: true).count}"

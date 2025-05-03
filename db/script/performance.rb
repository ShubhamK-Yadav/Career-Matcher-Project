# rails runner db/script/performance.rb 

require 'factory_bot_rails'

# research = Industry.find_or_create_by!(name: 'Research')
software_developer_type = CareerType.where(title: "Software Engineer").first_or_create!(description: "A software engineer designs, develops, and maintains software applications")
user = User.where(email:'normal@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)

t1 = Time.now

10_000.times do |i|
  facCareer = FactoryBot.create(:career,
    name: "Career #{i}",
    description: "Description #{i}",
    salary_upper: 30_000,
    salary_lower: 20_000,
    career_type: software_developer_type
  )
  
  FactoryBot.create(:bookmark,
    user: user,
    career: facCareer
  )
  puts "#{i} done" if i % 1000 == 0
  break if Career.count > 10_000
end

puts "Career Finished"

5_000.times do |i|
  FactoryBot.create(:industry,
    name: "Industry #{i}",
  )
  puts "#{i} done" if i % 1000 == 0
  break if Industry.count > 5_000
end

puts "Industry Finished"

5_000.times do |i|
  FactoryBot.create(:certificate,
    name: "Certificate #{i}",
  )
  puts "#{i} done" if i % 1000 == 0
end

puts "Certificate Finished"

5_000.times do |i|
  FactoryBot.create(:practice_project,
    name: "Practice Project #{i}",
    description: "Description #{i}",
  )
  puts "#{i} done" if i % 1000 == 0
end

puts "Practice Project Finished"

t2 = Time.now

puts "Time taken: #{t2 - t1} seconds"
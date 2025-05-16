# rails runner db/script/performance.rb 

require 'factory_bot_rails'

# research = Industry.find_or_create_by!(name: 'Research')
software_developer_type = CareerType.where(title: "Software Engineer").first_or_create!(description: "A software engineer designs, develops, and maintains software applications")
user = User.where(email:'normal@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)

t1 = Time.now

number_of_records = 1_000
# number_of_records = 5_000
# number_of_records = 10_000

number_of_records.times do |i|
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
  puts "#{i} done" if i % 100 == 0
  break if Career.count > number_of_records
end

puts "Career Finished"

number_of_records.times do |i|
  FactoryBot.create(:industry,
    name: "Industry #{i}",
  )
  puts "#{i} done" if i % 1000 == 0
  break if Industry.count > number_of_records
end

puts "Industry Finished"

number_of_records.times do |i|
  FactoryBot.create(:certificate,
    name: "Certificate #{i}",
  )
  puts "#{i} done" if i % 1000 == 0
end

puts "Certificate Finished"

number_of_records.times do |i|
  FactoryBot.create(:practice_project,
    name: "Practice Project #{i}",
    description: "Description #{i}",
  )
  puts "#{i} done" if i % 1000 == 0
end

puts "Practice Project Finished"

number_of_records.times do |i|
  FactoryBot.create(:job,
    title: "Job Title #{i}",
    description: "Job Description #{i}",
    industry: Industry.order('RANDOM()').first,
    career: Career.order('RANDOM()').first,
    career_type: CareerType.order('RANDOM()').first,
    views_count: rand(0..1000)
  )
  puts "#{i} done" if i % 1000 == 0
end

puts "Job Finished"

number_of_records.times do |i|
  FactoryBot.create(:career_history,
    user: user,
    career: Career.first,
    changed_at: Time.now - rand(0..365).days
  )
  puts "#{i} done" if i % 1000 == 0
end

puts "Career History Finished"

t2 = Time.now

puts "Time taken: #{t2 - t1} seconds"
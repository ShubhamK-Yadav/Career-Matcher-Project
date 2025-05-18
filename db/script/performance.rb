# rails runner db/script/performance.rb 

software_developer_type = CareerType.where(title: "Software Engineer").first_or_create!(description: "A software engineer designs, develops, and maintains software applications")
user = User.where(email:'normal@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)

t1 = Time.now

# number_of_records = 1_000
number_of_records = 2_000
# number_of_records = 3_000
# number_of_records = 5_000
# number_of_records = 7_000
# number_of_records = 8_000
# number_of_records = 10_000

career_attrs = []
bookmark_attrs = []

number_of_records.times do |i|
  career_attrs << {
    name: "Career #{i}",
    description: "Description #{i}",
    salary_upper: 30_000,
    salary_lower: 20_000,
    career_type_id: software_developer_type.id,
    created_at: Time.now,
    updated_at: Time.now
  }
end

# Bulk insert careers and fetch their IDs
inserted = Career.insert_all(career_attrs, returning: %w[id])
career_ids = inserted.rows.flatten

career_ids.each do |career_id|
  bookmark_attrs << {
    user_id: user.id,
    career_id: career_id,
    created_at: Time.now,
    updated_at: Time.now
  }
end

Bookmark.insert_all(bookmark_attrs)

puts "Career and Bookmark Finished"

industry_attrs = []
number_of_records.times do |i|
  industry_attrs << {
    name: "Industry #{i}",
    created_at: Time.now,
    updated_at: Time.now
  }
end
Industry.insert_all(industry_attrs)
puts "Industry Finished"

# Bulk insert Certificates
certificate_attrs = []
number_of_records.times do |i|
  certificate_attrs << {
    name: "Certificate #{i}",
    created_at: Time.now,
    updated_at: Time.now
  }
end
Certificate.insert_all(certificate_attrs)
puts "Certificate Finished"

# Bulk insert Practice Projects
practice_project_attrs = []
number_of_records.times do |i|
  practice_project_attrs << {
    name: "Practice Project #{i}",
    description: "Description #{i}",
    created_at: Time.now,
    updated_at: Time.now
  }
end
PracticeProject.insert_all(practice_project_attrs)
puts "Practice Project Finished"

# Bulk insert Jobs (associating with random Industry, Career, CareerType)
industry_ids = Industry.pluck(:id)
career_ids = Career.pluck(:id)
career_type_ids = CareerType.pluck(:id)
job_attrs = []
number_of_records.times do |i|
  job_attrs << {
    title: "Job Title #{i}",
    description: "Job Description #{i}",
    industry_id: industry_ids.sample,
    career_id: career_ids.sample,
    career_type_id: career_type_ids.sample,
    views_count: rand(0..1000),
    created_at: Time.now,
    updated_at: Time.now
  }
end
Job.insert_all(job_attrs)
puts "Job Finished"

# Bulk insert Career Histories
career_history_attrs = []
number_of_records.times do |i|
  career_history_attrs << {
    user_id: user.id,
    career_id: Career.first.id,
    changed_at: Time.now - rand(0..365).days,
    created_at: Time.now,
    updated_at: Time.now
  }
end
CareerHistory.insert_all(career_history_attrs)
puts "Career History Finished"

t2 = Time.now

puts "Time taken: #{t2 - t1} seconds"
# frozen_string_literal: true

# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)
   
User.where(email:'owner@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 2)
User.where(email:'reporter@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 1)
User.where(email:'normal@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)
User.where(email:'normal99@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)

features = Feature.create!([{ name: 'Gamified Skill Path', description: 'Learn and grow through personalized, goal-driven paths that make skill-building interactive, engaging, and rewarding.', shares: 0, visits: 0 },
                { name: 'Pure Networking', description: 'Pure Networking is an innovative feature designed to enhance collaboration within the platform. It allows users to seamlessly engage with others in their professional fields.', shares: 0, visits: 0  },
                { name: 'Career Guidance', description: 'Get expert-driven insights to identify needed skills, explore trends, and plan your next move, ensuring you\'re on track for career success.', shares: 0, visits: 0  },
                { name: 'Expert Advice', description: 'Access practical advice to build standout portfolios, tackle impactful projects, and prepare for real-world expectations in your field.', shares: 0, visits: 0  }, 
                { name: 'AI', description: 'Our AI offers 24/7 personalized support, guiding you with real-time answers, tailored advice, and next steps based on your progress and career goals.', shares: 0, visits: 0  }
            ])

basic = Plan.create!(name: 'Basic', cost_per_month: 5, max_users: 1, features: [features[0], features[1]], discount: 0)
classic = Plan.create!(name: 'Standard', cost_per_month: 10, max_users: 10, features: [features[0], features[1], features[2]], discount: 10)
premium = Plan.create!(name: 'Premium', cost_per_month: 20, max_users: 50, features: [features[0], features[1], features[2], features[3], features[4]], discount: 25)

current_datetime = DateTime.now
last_week = current_datetime - 1.weeks
last_six_months = current_datetime - 6.months
last_twelve_months = current_datetime - 12.months + 1.day

journey = ["landing_page|home", "landing_page|home","reviews|index","landing_page|pricing","questions|index","landing_page|pricing"]

Interest.create!(name: 'AH', email: "ah@sheffield.ac.uk", country: "GB", plan: premium, created_at: current_datetime, journey: journey)
Interest.create!(name: 'AA', email: "aa@sheffield.ac.uk", country: "GB", plan: basic, created_at: last_week, journey: journey.drop(2))
Interest.create!(name: 'CC', email: "cc@sheffield.ac.uk", country: "US", plan: classic, created_at: last_six_months, journey: journey.drop(3))
Interest.create!(name: 'ZZ', email: "zz@sheffield.ac.uk", country: "BD", plan: premium, created_at: last_twelve_months, journey: journey.drop(4))

software_engineering = Industry.find_or_create_by!(name: 'Software Engineering')
research = Industry.find_or_create_by!(name: 'Research')
cyber_security = Industry.find_or_create_by!(name: 'Cyber Security')

career1 = Career.where(name: 'Junior Software Engineer').first_or_create!(description: 'A role you can get straight outside of University', industry: software_engineering, salary_lower: 20_000, salary_upper: 30_000)
career2 = Career.where(name: 'Mid Level Software Engineer').first_or_create!(description: 'A role you can get with 3+ years of experience', industry: software_engineering, salary_lower: 30_000, salary_upper: 40_000)
career3 = Career.where(name: 'Senior Software Engineer').first_or_create!(description: 'A role you can get with 5+ years of experience', industry: software_engineering, salary_lower: 40_000, salary_upper: 60_000)

career4 = Career.where(name: 'Junior DevOps Engineer').first_or_create!(description: 'A role you can get straight outside of University', industry: software_engineering, salary_lower: 20_000, salary_upper: 30_000)
career5 = Career.where(name: 'Mid Level DevOps Engineer').first_or_create!(description: 'A role you can get with 3+ years of experience', industry: software_engineering, salary_lower: 30_000, salary_upper: 40_000)
career6 = Career.where(name: 'Senior DevOps Engineer').first_or_create!(description: 'A role you can get with 5+ years of experience', industry: software_engineering, salary_lower: 40_000, salary_upper: 60_000)

career7 = Career.where(name: 'Computer Forensic Analyst').first_or_create!(description: 'A computer forensic analyst is a professional who assesses devices and systems and finds methods for recovering data.', industry: cyber_security, salary_lower: 42_000, salary_upper: 82_000)

CareerPromotion.create!(career_id: career1.id, successor_id: career2.id)
CareerPromotion.create!(career_id: career2.id, successor_id: career3.id)

CareerPromotion.create!(career_id: career4.id, successor_id: career5.id)
CareerPromotion.create!(career_id: career5.id, successor_id: career6.id)

CareerAdjacency.create!(career_id: career1.id, adjacent_id: career4.id)

InterviewQuestion.create!(content: "How do you approach debugging a complex issue in a program?", field: "", answer: "answer 1")
InterviewQuestion.create!(content: "Describe the differences between a stack and a queue. Provide examples of real-world scenarios where each data structure would be used.", field: "", answer: "answer 2")
InterviewQuestion.create!(content: "What’s your process for debugging front-end issues?", field: "web front-end", answer: "answer 3")

puts "DB Seeded!"

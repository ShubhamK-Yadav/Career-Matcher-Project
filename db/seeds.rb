# frozen_string_literal: true

# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)
   
require 'date'

User.where(email:'owner@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 2)
User.where(email:'reporter@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 1)
User.where(email:'normal@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)
User.where(email:'normal99@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0)
User.where(email:'paid@sheffield.ac.uk').first_or_create!(password:'GenesysPassword1234', password_confirmation:'GenesysPassword1234', role: 0, user_type: 1)

features = Feature.create!([{ name: 'Gamified Skill Path', description: 'Learn and grow through personalized, goal-driven paths that make skill-building interactive, engaging, and rewarding.', shares: 0, visits: 0 },
                { name: 'Pure Networking', description: 'Pure Networking is an innovative feature designed to enhance collaboration within the platform. It allows users to seamlessly engage with others in their professional fields.', shares: 0, visits: 0  },
                { name: 'Career Guidance', description: 'Get expert-driven insights to identify needed skills, explore trends, and plan your next move, ensuring you\'re on track for career success.', shares: 0, visits: 0  },
                { name: 'Expert Advice', description: 'Access practical advice to build standout portfolios, tackle impactful projects, and prepare for real-world expectations in your field.', shares: 0, visits: 0  }, 
                { name: 'AI', description: 'Our AI offers 24/7 personalized support, guiding you with real-time answers, tailored advice, and next steps based on your progress and career goals.', shares: 0, visits: 0  }
            ])
# Create plans
plans = Plan.create!([
  { name: 'Basic', cost_per_month: 5, max_users: 1, discount: 0 },
  { name: 'Standard', cost_per_month: 10, max_users: 10, discount: 10 },
  { name: 'Premium', cost_per_month: 20, max_users: 50, discount: 25 }
])

# Associate features with plans
feature_list = [features[0]]
plans[0].features << feature_list
feature_list << features[2]
plans[1].features << feature_list
feature_list << features[3] << features[4]
plans[2].features << feature_list

current_datetime = DateTime.now
last_week = current_datetime - 1.weeks
last_six_months = current_datetime - 6.months
last_twelve_months = current_datetime - 12.months + 1.day

journey = ["landing_page|home", "landing_page|home","reviews|index","landing_page|pricing","questions|index","landing_page|pricing"]

require_relative './seeds/careers'
require_relative './seeds/adjacent_careers'
require_relative './seeds/qualification_subjects'
require_relative './seeds/interview_questions'
require_relative './seeds/certifications'

career_types_objs = CareerType.create!(career_types_data)
career_type_maps = career_types_objs.map { |career_type| [career_type.title, career_type] }.to_h

adjacent_career_maps = []
adjacent_careers_data.each do |career_title, adjacent_titles|
  career = career_type_maps[career_title]
  adjacent_titles.each do |adjacent_title|
    adjacent = career_type_maps[adjacent_title]
    adjacent_maps = CareerAdjacency.create!(career_type: career, adjacent: adjacent)
    adjacent_career_maps << adjacent_maps
  end
end

industry_career_maps = industry_career_maps_data
all_industries = industry_career_maps.values.flatten.uniq
industry_maps = all_industries.map { |name| [name, Industry.create!(name: name)] }.to_h

categories = career_categories_data

careers = []
career_type_map = {}
career_promotions = []
career_type_maps.each do |career_type_title, career_type|
  categories.each do |category, data|
    career = Career.create!(
      name: "#{category} #{career_type_title}",
      description: "#{data[:prelim]}#{career_type.description}",
      salary_lower: data[:minimum_salary],
      salary_upper: data[:maximum_salary],
      level: data[:level],
      career_type: career_type
    )
    careers << career
    career_type_map[career_type_title] ||= []
    career_type_map[career_type_title] << career
  end
end

# Create promotions after all careers are created
career_type_map.each do |career_type_title, career_list|
  career_list.each_with_index do |career, index|
    next if index == 0  # Skip the first career (no predecessor)
    
    promotion = CareerPromotion.create!(
      successor: career,
      career: career_list[index - 1]
    )
    career_promotions << promotion
  end
end

career_industry = []
career_type_maps.each do |career_type_title, career_type|
  industry_list = industry_career_maps[career_type_title]
  industry_list.each do |industry_name|
    industry_obj = industry_maps[industry_name]
    career_industry << IndustryCareer.create!(industry: industry_obj, career_type: career_type)
  end
end

# Create SFIA skills
require_relative './seeds/sfia_skills'
sfia_skills = SfiaSkill.create!(sfia_skills_data)

skill_keywords = skill_keywords_data

# Assign skills to careers based on their career_type title
careers.each do |career|
  # grab relevant keywords from the skill_keywords hash using the career's type
  keywords = skill_keywords[career.career_type.title] || []
  next if keywords.blank?

  # get a list of SfiaSkill where either the title or acronym contains at least one of the keywords
  matching_skills = SfiaSkill.all.select do |skill|
    keywords.any? { |k| skill.title.parameterize.include?(k) || skill.acronym.parameterize.include?(k) }
  end

  # Fallback: pick a few random ones if none found
  matching_skills = SfiaSkill.order("RANDOM()").limit(5) if matching_skills.empty?

  matching_skills.uniq.take(5).each do |skill|
    CareerSfiaSkill.create!(career: career, sfia_skill: skill, sfia_level: career.level)
  end
end

sfia_skills = SfiaSkill.all

job_counter = 0
job_counts = [1, 1, 2, 3, 5]

domains = %w[gmail.com example.com jobs.org company.co.uk]
job_perks = [
  "Flexible working hours",
  "Remote-first environment",
  "Health & dental insurance",
  "Company retreats",
  "Annual training allowance",
  "Stock options"
]

careers.each_with_index do |career, i|
  career_type_title = career.career_type.title
  valid_industries = industry_career_maps[career_type_title]
  next if valid_industries.blank?

  industry_name = valid_industries.sample
  industry = Industry.find_by(name: industry_name)
  next unless industry

  seniority = ['Junior', 'Mid-Level', 'Senior'].sample
  title = "#{career_type_title} – #{industry.name}"

  career_skills = career.sfia_skills.to_a
  selected_skills = career_skills.sample(4)
  selected_skills = SfiaSkill.all.sample(4) if selected_skills.blank?

  contact_email = "recruitment@#{industry.name.parameterize}.#{domains.sample}"
  deadline = (Date.today + rand(14..60)).strftime('%B %d, %Y')
  chosen_perks = job_perks.sample(2).join(', ')
  posted_by_type = ['Company', 'Agency'].sample
  poster_name = posted_by_type == 'Company' ? "#{industry.name} Solutions Ltd." : "#{industry.name} Recruitment Agency"

  description = <<~TEXT
    We're seeking a #{career_type_title.downcase} in the #{industry.name.downcase} sector. You'll contribute to our team's success through:
    - #{selected_skills.map(&:title).join(', ')}

    📅 Deadline to apply: #{deadline}
    📧 Contact: #{contact_email}
    🎁 Perks: #{chosen_perks}
    🏢 Posted by: #{poster_name} (#{posted_by_type})
  TEXT

  current_job_count = job_counts[job_counter % job_counts.size]

  for current_job in 0..current_job_count do 
    job = Job.create!(
      title: title + " #{current_job}",
      description: description,
      career: career,
      career_type: career.career_type,
      industry: industry
    )
  end

  job_counter += 1

  selected_skills.each do |skill|
    level = CareerSfiaSkill.find_by(career: career, sfia_skill: skill)&.sfia_level
    level ||= case seniority
              when 'Junior' then rand(1..3)
              when 'Mid-Level' then rand(3..5)
              when 'Senior' then rand(5..7)
              end

    JobSfiaSkill.create!(job: job, sfia_skill: skill, sfia_level: level)
  end
end

# Create qualification maps for later reference
qualification_maps = {
  gcse: {},
  a_level: {},
  professional: {},
  degree: {}
}

# Create GCSE Qualifications with both grade formats
gcse_subjects_data.each do |subject|
  # Create 9-1 format GCSE
  gcse_9_1 = Qualification.create!(
    title: "#{subject} (9-1)",
    prefix: 'GCSE',
    description: "General Certificate of Secondary Education in #{subject} (9-1 grading system)",
    education_level: 2,
    grade_format: 1 # GCSE 9-1 format
  )
  
  # Create A*-G format GCSE
  gcse_ag = Qualification.create!(
    title: "#{subject} (A*-G)",
    prefix: 'GCSE',
    description: "General Certificate of Secondary Education in #{subject} (A*-G grading system)",
    education_level: 2,
    grade_format: 2 # GCSE A*-G format
  )
  
  qualification_maps[:gcse][subject] = {
    '9-1': gcse_9_1,
    'A*-G': gcse_ag
  }
end

# Create BTEC Qualifications
btec_subjects_data.each do |subject|
  btec = Qualification.create!(
    title: "#{subject}",
    prefix: 'BTEC',
    description: "BTEC qualification in #{subject}",
    education_level: 3,
    grade_format: 3 # BTEC Distinction Grades
  )
  qualification_maps[:btec] ||= {}
  qualification_maps[:btec][subject] = btec
end

# Create A-Level Qualifications
a_level_subjects_data.each do |subject|
  a_level = Qualification.create!(
    title: subject,
    prefix: 'A-Level',
    description: "Advanced Level qualification in #{subject}",
    education_level: 3,
    grade_format: 2 # A-Level letter grades
  )
  qualification_maps[:a_level][subject] = a_level
end

# Create Professional Certifications
professional_certs_data.each do |cert|
  qualification = Qualification.create!(
    title: cert[:title],
    prefix: cert[:prefix],
    description: cert[:description],
    education_level: cert[:education_level],
    grade_format: cert[:grade_format]
  )
  qualification_maps[:professional][cert[:prefix]] = qualification
end

percent_qualification = Qualification.create!(
  title: "Percentage Based Test",
  prefix: "TEST",
  description: "A test qualification that uses percentage scoring",
  education_level: 1,
  grade_format: 0 # Percentage format
)

# Create Degree Qualifications
qualification_types_data.each do |prefix, details|
  subject_qualification_matches_data.each do |subject, valid_prefixes|
    next unless valid_prefixes.include?(prefix)
    
    qualification = Qualification.create!(
      title: "#{details[:title]} in #{subject}",
      prefix: prefix,
      description: "#{details[:integrated] ? 'Integrated ' : ''}#{details[:title]} degree in #{subject}",
      education_level: details[:level],
      grade_format: 5 # degree classification
    )
    qualification_maps[:degree]["#{prefix}-#{subject}"] = qualification
  end
end

Interest.create!(name: 'AH', email: "ah@sheffield.ac.uk", country: "GB", plan: plans[2], created_at: current_datetime, journey: journey)
Interest.create!(name: 'AA', email: "aa@sheffield.ac.uk", country: "GB", plan: plans[0], created_at: last_week, journey: journey.drop(2))
Interest.create!(name: 'CC', email: "cc@sheffield.ac.uk", country: "US", plan: plans[1], created_at: last_six_months, journey: journey.drop(3))
Interest.create!(name: 'ZZ', email: "zz@sheffield.ac.uk", country: "BD", plan: plans[2], created_at: last_twelve_months, journey: journey.drop(4))

# Create interview questions
interview_questions_data.each do |category, questions|
  questions.each do |question_data|
    InterviewQuestion.create!(
      content: question_data[:content],
      field: category,
      answer: question_data[:answer]
    )
  end
end

certificates_data.each do |cert|
  Certificate.create!(cert)
end

practice_projects = {
  'SHC' => {
    name: "Smart Helpdesk Chatbot",
    description: "Design and build a chatbot that can handle basic IT helpdesk queries using natural language processing. Include functionality for common issues like password resets, network troubleshooting, and ticket escalation. Integrate it into a web interface or Slack."
  },
  'CTD' => {
    name: "Cybersecurity Threat Assessment Dashboard",
    description: "Develop a dashboard that collects and visualizes cybersecurity threats from simulated or real-time data sources. Include metrics such as threat type, severity, and response time. Add alerting mechanisms for high-priority threats."
  },
  'ISP' => {
    name: "IT Service Improvement Proposal",
    description: "Conduct an analysis of an existing IT support process (e.g., ticket management or hardware provisioning). Identify inefficiencies, gather stakeholder feedback, and present a proposal to enhance service delivery. Include a change management plan."
  }
}

# Create practice projects and store them in a hash for reference
created_projects = {}
practice_projects.each do |key, project|
  created_projects[key] = PracticeProject.create!(
    name: project[:name],
    description: project[:description]
  )
end

PracticeProjectSfiaSkill.create!([
  {practice_project_id: created_projects['SHC'].id, sfia_skill: SfiaSkill.where(acronym: "SINT").first},
  {practice_project_id: created_projects['SHC'].id, sfia_skill: SfiaSkill.where(acronym: "DBDS").first},
  {practice_project_id: created_projects['SHC'].id, sfia_skill: SfiaSkill.where(acronym: "ARCH").first},
  {practice_project_id: created_projects['SHC'].id, sfia_skill: SfiaSkill.where(acronym: "TECH").first},
  {practice_project_id: created_projects['CTD'].id, sfia_skill: SfiaSkill.where(acronym: "SCTY").first},
  {practice_project_id: created_projects['CTD'].id, sfia_skill: SfiaSkill.where(acronym: "METL").first},
  {practice_project_id: created_projects['CTD'].id, sfia_skill: SfiaSkill.where(acronym: "RSCH").first},
  {practice_project_id: created_projects['CTD'].id, sfia_skill: SfiaSkill.where(acronym: "VISL").first},
  {practice_project_id: created_projects['ISP'].id, sfia_skill: SfiaSkill.where(acronym: "CIPM").first},
  {practice_project_id: created_projects['ISP'].id, sfia_skill: SfiaSkill.where(acronym: "ASUP").first},
  {practice_project_id: created_projects['ISP'].id, sfia_skill: SfiaSkill.where(acronym: "PBMG").first},
  {practice_project_id: created_projects['ISP'].id, sfia_skill: SfiaSkill.where(acronym: "RLMT").first}
])

# Create CareerQualifications based on subject-career mappings
subject_career_mapping_data.each do |subject, career_mappings|
  # Get qualifications for this subject from our maps
  subject_qualifications = []
  
  # Add GCSE qualifications if they exist
  if qualification_maps[:gcse][subject]
    subject_qualifications.concat(qualification_maps[:gcse][subject].values)
  end
  
  # Add A-Level qualifications if they exist
  if qualification_maps[:a_level][subject]
    subject_qualifications << qualification_maps[:a_level][subject]
  end
  
  # Add BTEC qualifications if they exist
  if qualification_maps[:btec] && qualification_maps[:btec][subject]
    subject_qualifications << qualification_maps[:btec][subject]
  end
  
  # Add degree qualifications if they exist
  subject_qualification_matches_data[subject]&.each do |prefix|
    degree_key = "#{prefix}-#{subject}"
    if qualification_maps[:degree][degree_key]
      subject_qualifications << qualification_maps[:degree][degree_key]
    end
  end
  
  career_mappings.each do |career_title, is_required|
    career_type = CareerType.find_by(title: career_title)
    next unless career_type

    # Get all careers for this career type
    careers = Career.where(career_type: career_type)
    
    careers.each do |career|
      # For each qualification of this subject
      subject_qualifications.each do |qualification|
        # Determine grade requirements based on qualification type and career level
        min_grade = case qualification.grade_format
        when 0 # Percentage
          rand(60..80) # Require 60-80%
        when 1 # GCSE 9-1
          rand(4..7) * 10 # Require grade 4-7
        when 2 # GCSE/A-Level letter grades
          rand(50..70) # Require C-A
        when 3 # BTEC
          rand(30..70) # Require P-D
        when 4 # Pass/Fail
          50 # Require Pass
        when 5 # Degree
          case career.level
          when 1..2 then 40 # Third for junior roles
          when 3..4 then 50 # 2:2 for mid-level
          when 5..6 then 60 # 2:1 for senior roles
          end
        end

        # Create the CareerQualification
        CareerQualification.create!(
          career: career,
          qualification: qualification,
          highly_recommended: is_required,
          min_grade: min_grade
        )
      end
    end
  end
end

# Create JobQualifications for each job
Job.all.each do |job|
  # Get the qualifications for the career type of this job
  career_qualifications = CareerQualification.where(career_id: job.career_id).distinct
  
  # For each qualification, create a JobQualification
  career_qualifications.each do |career_qualification|
    JobQualification.create!(
      job: job,
      qualification: career_qualification.qualification,
      grade_format: career_qualification.qualification.grade_format,
      min_grade: career_qualification.min_grade,
      optional: [true, false].sample
    )
  end
end

# Tools and Techniques seed
recruiter = CareerType.find_by(title: "Recruiter")
recruiter_tools = [
  { name: "LinkedIn Recruiter", category: "Tools", description: "Platform for sourcing and reaching out to candidates.", url: "https://www.linkedin.com/talent-solutions/recruiter" },
  { name: "Applicant Tracking System (ATS)", category: "Tools", description: "Software for managing hiring workflows.", url: "https://en.wikipedia.org/wiki/Applicant_tracking_system" },
  { name: "SQL", category: "Tools", description: "Used to query and manage candidate data in recruitment databases.", url: "https://en.wikipedia.org/wiki/SQL" }
]
recruiter_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  recruiter.tool_and_techniques << tool
end

software_engineer = CareerType.find_by(title: "Software Engineer")
software_engineer_tools = [
  { name: "Version Control (Git)", category: "Tools", description: "Tracks and manages changes to codebases.", url: "https://git-scm.com/" },
  { name: "Unit Testing", category: "Tools", description: "Tests individual components of software for correctness.", url: "https://en.wikipedia.org/wiki/Unit_testing" },
  { name: "Data Structures", category: "Techniques", description: "Efficient data organization for algorithms.", url: "https://en.wikipedia.org/wiki/Data_structure" },
  { name: "Object-Oriented Programming (OOP)", category: "Techniques", description: "Organizes code into reusable objects and classes.", url: "https://en.wikipedia.org/wiki/Object-oriented_programming" },
  { name: "Continuous Integration/Continuous Deployment (CI/CD)", category: "Tools", description: "Automates testing and deployment of code.", url: "https://en.wikipedia.org/wiki/CI/CD" }
]
software_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  software_engineer.tool_and_techniques << tool
end

data_scientist = CareerType.find_by(title: "Data Scientist")
data_scientist_tools = [
  { name: "Pandas", category: "Tools", description: "Python library for data manipulation and analysis.", url: "https://pandas.pydata.org/" },
  { name: "Scikit-learn", category: "Tools", description: "Machine learning library in Python.", url: "https://scikit-learn.org/" },
  { name: "Neural Networks", category: "Techniques", description: "Machine learning models inspired by the human brain.", url: "https://en.wikipedia.org/wiki/Artificial_neural_network" },
  { name: "K-Means Clustering", category: "Techniques", description: "Groups data into clusters using similarity.", url: "https://en.wikipedia.org/wiki/K-means_clustering" },
  { name: "Logistic Regression", category: "Techniques", description: "Used for binary classification tasks.", url: "https://en.wikipedia.org/wiki/Logistic_regression" }
]
data_scientist_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  data_scientist.tool_and_techniques << tool
end

project_manager = CareerType.find_by(title: "Project Manager")
project_manager_tools = [
  { name: "Trello", category: "Tools", description: "Visual project management and task tracking software.", url: "https://trello.com/" },
  { name: "Gantt Charts", category: "Techniques", description: "Visual project scheduling tool.", url: "https://en.wikipedia.org/wiki/Gantt_chart" },
  { name: "JIRA", category: "Tools", description: "Project tracking and issue management tool.", url: "https://www.atlassian.com/software/jira" }
]
project_manager_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  project_manager.tool_and_techniques << tool
end

cybersecurity_engineer = CareerType.find_by(title: "Cybersecurity Engineer")
cybersecurity_engineer_tools = [
  { name: "Wireshark", category: "Tools", description: "Network protocol analyzer for troubleshooting and security analysis.", url: "https://www.wireshark.org/" },
  { name: "Metasploit", category: "Tools", description: "Penetration testing framework for discovering vulnerabilities.", url: "https://www.metasploit.com/" },
  { name: "Kali Linux", category: "Tools", description: "Linux distribution for digital forensics and penetration testing.", url: "https://www.kali.org/" }
]
cybersecurity_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  cybersecurity_engineer.tool_and_techniques << tool
end

devops_engineer = CareerType.find_by(title: "DevOps Engineer")
devops_engineer_tools = [
  { name: "Docker", category: "Tools", description: "Containerization platform for consistent deployment.", url: "https://www.docker.com/" },
  { name: "Kubernetes", category: "Tools", description: "System for automating deployment and management of containerized applications.", url: "https://kubernetes.io/" },
  { name: "Terraform", category: "Tools", description: "Infrastructure as code software tool.", url: "https://www.terraform.io/" }
]
devops_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  devops_engineer.tool_and_techniques << tool
end

business_consultant = CareerType.find_by(title: "Business Consultant")
business_consultant_tools = [
  { name: "Excel", category: "Tools", description: "Spreadsheet software used for analysis and modeling.", url: "https://www.microsoft.com/en-us/microsoft-365/excel" },
  { name: "Power BI", category: "Tools", description: "Business analytics tool for data visualization.", url: "https://powerbi.microsoft.com/" },
  { name: "SWOT Analysis", category: "Techniques", description: "Strategy framework for identifying strengths, weaknesses, opportunities, and threats.", url: "https://en.wikipedia.org/wiki/SWOT_analysis" }
]
business_consultant_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  business_consultant.tool_and_techniques << tool
end

research_scientist = CareerType.find_by(title: "Research Scientist")
research_scientist_tools = [
  { name: "MATLAB", category: "Tools", description: "High-level programming platform for numerical computation and simulation.", url: "https://www.mathworks.com/products/matlab.html" },
  { name: "LaTeX", category: "Tools", description: "Typesetting system commonly used for research papers and technical documentation.", url: "https://www.latex-project.org/" }
]
research_scientist_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  research_scientist.tool_and_techniques << tool
end

business_analyst = CareerType.find_by(title: "Business Analyst")
business_analyst_tools = [
  { name: "SQL", category: "Tools", description: "Used to query and manage data in relational databases.", url: "https://en.wikipedia.org/wiki/SQL" },
  { name: "Tableau", category: "Tools", description: "Data visualization tool for business intelligence.", url: "https://www.tableau.com/" }
]
business_analyst_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  business_analyst.tool_and_techniques << tool
end

secondary_school_teacher = CareerType.find_by(title: "Secondary School Teacher")
secondary_school_teacher_tools = [
  { name: "Google Classroom", category: "Tools", description: "Learning management system for educators to manage assignments and feedback.", url: "https://edu.google.com/products/classroom/" },
  { name: "Kahoot!", category: "Tools", description: "Game-based learning platform for quizzes and classroom engagement.", url: "https://kahoot.com/" }
]
secondary_school_teacher_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  secondary_school_teacher.tool_and_techniques << tool
end

university_professor = CareerType.find_by(title: "University Professor")
university_professor_tools = [
  { name: "Moodle", category: "Tools", description: "Open-source learning platform for higher education.", url: "https://moodle.org/" },
  { name: "Zotero", category: "Tools", description: "Reference management software for academic research.", url: "https://www.zotero.org/" }
]
university_professor_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  university_professor.tool_and_techniques << tool
end

electrical_engineer = CareerType.find_by(title: "Electrical and Electronics Engineer")
electrical_engineer_tools = [
  { name: "MATLAB", category: "Tools", description: "Software used for numerical computing and simulations in engineering.", url: "https://www.mathworks.com/products/matlab.html" },
  { name: "Multisim", category: "Tools", description: "Circuit simulation software used in electronic design.", url: "https://www.ni.com/en-us/support/downloads/software-products/download.multisim.html" },
  { name: "AutoCAD Electrical", category: "Tools", description: "Design software for electrical control systems.", url: "https://www.autodesk.com/products/autocad/included-toolsets/autocad-electrical" }
]
electrical_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  electrical_engineer.tool_and_techniques << tool
end

mechanical_engineer = CareerType.find_by(title: "Mechanical Engineer")
mechanical_engineer_tools = [
  { name: "SolidWorks", category: "Tools", description: "CAD software for 3D modeling and mechanical design.", url: "https://www.solidworks.com/" },
  { name: "ANSYS", category: "Tools", description: "Engineering simulation software used in mechanical analysis.", url: "https://www.ansys.com/" },
  { name: "AutoCAD", category: "Tools", description: "Design and drafting software for 2D and 3D CAD.", url: "https://www.autodesk.com/products/autocad/overview" }
]
mechanical_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  mechanical_engineer.tool_and_techniques << tool
end

civil_engineer = CareerType.find_by(title: "Civil Engineer")
civil_engineer_tools = [
  { name: "STAAD.Pro", category: "Tools", description: "Structural analysis and design software for buildings and bridges.", url: "https://www.bentley.com/software/staad/" },
  { name: "AutoCAD Civil 3D", category: "Tools", description: "Civil engineering design and documentation software.", url: "https://www.autodesk.com/products/civil-3d/overview" },
  { name: "Revit", category: "Tools", description: "BIM software for structural engineering and construction.", url: "https://www.autodesk.com/products/revit/overview" }
]
civil_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  civil_engineer.tool_and_techniques << tool
end

systems_architect = CareerType.find_by(title: "Systems Architect")
systems_architect_tools = [
  { name: "UML (Unified Modeling Language)", category: "Techniques", description: "Modeling language for designing software architecture.", url: "https://en.wikipedia.org/wiki/Unified_Modeling_Language" },
  { name: "Enterprise Architect", category: "Tools", description: "Visual modeling and design tool for system architects.", url: "https://sparxsystems.com/products/ea/" },
  { name: "Version Control (Git)", category: "Tools", description: "Tracks and manages changes to architecture documents and codebases.", url: "https://git-scm.com/" }
]
systems_architect_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  systems_architect.tool_and_techniques << tool
end

network_engineer = CareerType.find_by(title: "Network Engineer")
network_engineer_tools = [
  { name: "Cisco Packet Tracer", category: "Tools", description: "Network simulation tool for practicing configuration and troubleshooting.", url: "https://www.netacad.com/courses/packet-tracer" },
  { name: "Wireshark", category: "Tools", description: "Analyzes network protocols for troubleshooting and diagnostics.", url: "https://www.wireshark.org/" },
  { name: "SolarWinds Network Performance Monitor", category: "Tools", description: "Tool for monitoring and optimizing network performance.", url: "https://www.solarwinds.com/network-performance-monitor" }
]
network_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  network_engineer.tool_and_techniques << tool
end

data_engineer = CareerType.find_by(title: "Data Engineer")
data_engineer_tools = [
  { name: "Apache Spark", category: "Tools", description: "Unified analytics engine for big data processing.", url: "https://spark.apache.org/" },
  { name: "Airflow", category: "Tools", description: "Platform for programmatically authoring, scheduling, and monitoring workflows.", url: "https://airflow.apache.org/" },
  { name: "SQL", category: "Tools", description: "Used for querying and transforming structured data.", url: "https://en.wikipedia.org/wiki/SQL" }
]
data_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  data_engineer.tool_and_techniques << tool
end

data_analyst = CareerType.find_by(title: "Data Analyst")
data_analyst_tools = [
  { name: "Excel", category: "Tools", description: "Spreadsheet software for data organization and basic analysis.", url: "https://www.microsoft.com/en-us/microsoft-365/excel" },
  { name: "Power BI", category: "Tools", description: "Business intelligence platform for interactive dashboards.", url: "https://powerbi.microsoft.com/" },
  { name: "SQL", category: "Tools", description: "Used to access, analyze, and manipulate structured data.", url: "https://en.wikipedia.org/wiki/SQL" }
]
data_analyst_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  data_analyst.tool_and_techniques << tool
end

computer_forensic_analyst = CareerType.find_by(title: "Computer Forensic Analyst")
computer_forensic_analyst_tools = [
  { name: "FTK (Forensic Toolkit)", category: "Tools", description: "Tool for digital investigation and incident response.", url: "https://www.exterro.com/ftk-forensic-toolkit" },
  { name: "EnCase", category: "Tools", description: "Digital forensic tool for examining and analyzing data.", url: "https://www.opentext.com/products/encase-forensic" },
  { name: "Autopsy", category: "Tools", description: "Open-source tool for digital forensic analysis.", url: "https://www.sleuthkit.org/autopsy/" }
]
computer_forensic_analyst_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  computer_forensic_analyst.tool_and_techniques << tool
end

site_reliability_engineer = CareerType.find_by(title: "Site Reliability Engineer")
site_reliability_engineer_tools = [
  { name: "Prometheus", category: "Tools", description: "Monitoring system and time series database.", url: "https://prometheus.io/" },
  { name: "Grafana", category: "Tools", description: "Open-source visualization and analytics platform.", url: "https://grafana.com/" },
  { name: "Terraform", category: "Tools", description: "Infrastructure as code for automating cloud provisioning.", url: "https://www.terraform.io/" }
]
site_reliability_engineer_tools.each do |tool_data|
  tool = ToolAndTechnique.where(name: tool_data[:name]).first_or_create!(tool_data)
  site_reliability_engineer.tool_and_techniques << tool
end

CareerHopDistanceService.new.recalculate_all

puts "DB Seeded!"

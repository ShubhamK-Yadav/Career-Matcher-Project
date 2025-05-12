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

career_types_objs = CareerType.create!([
  { title: 'Recruiter', description: 'A recruiter is responsible for finding, attracting, and hiring talent for an organization' },
  { title: 'Software Engineer', description: 'A software engineer designs, develops, and maintains software applications' },
  { title: 'Data Scientist', description: 'A data scientist analyzes and interprets complex data to inform business decisions' },
  { title: 'Project Manager', description: 'A project manager plans, executes, and oversees projects to ensure successful delivery' },
  { title: 'Cybersecurity Engineer', description: 'Roles focused on information security and cybersecurity' },
  { title: 'DevOps Engineer', description: 'Roles focused on software development and IT operations' },
  { title: 'Business Consultant', description: 'Roles focused on business analysis and consulting' },
  { title: 'Research Scientist', description: 'Roles focused on scientific research and innovation' },
  { title: 'Business Analyst', description: 'Roles focused on business process analysis and improvement' },
  { title: 'Secondary School Teacher', description: 'Roles focused on teaching and education' },
  { title: 'University Professor', description: 'Roles focused on higher education teaching and research' },
  { title: 'Electrical and Electronics Engineer', description: 'Roles focused on electrical and electronics engineering' },
  { title: 'Mechanical Engineer', description: 'Roles focused on mechanical engineering and design' },
  { title: 'Civil Engineer', description: 'Roles focused on civil engineering and infrastructure projects' },
  { title: 'Systems Architect', description: 'Roles focused on system design and architecture' },
  { title: 'Network Engineer', description: 'Roles focused on network design and administration' },
  { title: 'Data Engineer', description: 'Roles focused on data management and engineering' },
  { title: 'Data Analyst', description: 'Roles focused on data analysis and reporting' },
  { title: "Computer Forensic Analyst", description: "Roles focused on digital forensics and cybercrime investigation" },
  { title: "Site Reliability Engineer", description: "Roles focused on site reliability and system performance" }
])

career_type_maps = career_types_objs.map { |career_type| [career_type.title, career_type] }.to_h

adjacent_careers = { 
  'Cybersecurity Engineer' => ['Software Engineer', 'Business Consultant', 'DevOps Engineer', 'Network Engineer'],
  'Business Consultant' => ['Project Manager', 'Business Analyst', 'Systems Architect', 'Data Analyst'],
  'Software Engineer' => ['Cybersecurity Engineer', 'DevOps Engineer', 'Network Engineer'],
  'Data Scientist' => ['Data Engineer', 'Data Analyst', 'Research Scientist', 'Business Analyst'],
  'Project Manager' => ['Business Consultant', 'Business Analyst', 'Systems Architect', 'Data Analyst'],
  'Electrical and Electronics Engineer' => ['Mechanical Engineer', 'Civil Engineer', 'Systems Architect', 'Network Engineer', 'Software Engineer'],
  'Computer Forensic Analyst' => ['Cybersecurity Engineer', 'Data Scientist', 'Data Analyst', 'Software Engineer', 'Network Engineer'],
  'University Professor' => ['Research Scientist', 'Secondary School Teacher'],
  'Civil Engineer' => ['Software Engineer', 'Mechanical Engineer'],
  'Systems Architect' => ['Software Engineer', 'Business Consultant', 'DevOps Engineer', 'Network Engineer', 'Site Reliability Engineer'],
  'Site Reliability Engineer' => ['Software Engineer', 'DevOps Engineer', 'Network Engineer', 'Systems Architect']
}

adjacent_career_maps = []
adjacent_careers.each do |career_title, adjacent_titles|
  career = career_type_maps[career_title]
  adjacent_titles.each do |adjacent_title|
    adjacent = career_type_maps[adjacent_title]
    adjacent_maps = CareerAdjacency.create!(career_type: career, adjacent: adjacent)
    adjacent_career_maps << adjacent_maps
  end
end


industry_career_maps = {
  'Recruiter' => ['Healthcare', 'Finance & Banking', 'Government', 'Education', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Software Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Education', 'Technology', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Data Scientist' => ['Healthcare', 'Finance & Banking', 'Education', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Project Manager' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Manufacturing', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Nonprofit', 'Other'],
  'Cybersecurity Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Manufacturing', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Nonprofit', 'Other'],
  'DevOps Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Research', 'Manufacturing', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Nonprofit', 'Other'],
  'Business Consultant' => ['Healthcare', 'Finance & Banking', 'Government', 'Education', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Research Scientist' => ['Healthcare', 'Government', 'Technology', 'Research', 'Nonprofit', 'Other'],
  'Business Analyst' => ['Healthcare', 'Finance & Banking', 'Government', 'Education', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Secondary School Teacher' => ['Education','Nonprofit', 'Other'],
  'University Professor' => ['Education','Research', 'Other'],
  'Electrical and Electronics Engineer' => ['Healthcare', 'Finance & Banking', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Nonprofit', 'Other'],
  'Mechanical Engineer' => ['Healthcare', 'Finance & Banking', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Nonprofit', 'Other'],
  'Civil Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Research', 'Manufacturing', 'Retail','Transportation', 'Energy & Utilities', 'Nonprofit', 'Other'],
  'Systems Architect' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Network Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Data Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Data Analyst' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Computer Forensic Analyst' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Research', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other'],
  'Site Reliability Engineer' => ['Healthcare', 'Finance & Banking', 'Government', 'Technology', 'Manufacturing', 'Retail', 'Hospitality', 'Media & Entertainment', 'Transportation', 'Energy & Utilities', 'Telecommunications', 'Real Estate', 'Nonprofit', 'Other']
}

all_industries = industry_career_maps.values.flatten.uniq
industry_maps = all_industries.map { |name| [name, Industry.create!(name: name)] }.to_h

categories = {"Apprentice" => {level: 1, minimum_salary: 15000, maximum_salary: 25000, prelim: "Entry-level through an apprenticeship program, learning on the job and primarily focusing on training program moving up the ranks. "}, "Junior" => {level: 2, minimum_salary: 20000, maximum_salary: 30_000, prelim: "A junior role with some expected experience in the field, but is still supported by team and colleagues for on the job learning. "}, "Mid-Level" => {level: 3, minimum_salary: 30_000, maximum_salary: 40_000, prelim: "A mid-level role where one is expected to have enough knowledge to perform independently but is not making ma"}, "Senior" => {level: 4, minimum_salary: 40_000, maximum_salary: 60_000, prelim: "A senior role where an individuals expertise is trusted to make larger scale decisions and plans for the organisation. "}, "Lead" => {level: 5, minimum_salary: 50000, maximum_salary: 90000, prelim: "A lead role where one is managing a team of people who fit the following specification: "}, "Managing" => {level: 6, minimum_salary: 60000, maximum_salary: 100000, prelim: "This is a departmental role making decisions for potentially multiple teams and projects focusing on the following specialities of being: "}}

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
sfia_skills = SfiaSkill.create!([
  { title: 'Accessibility and inclusion', acronym: 'ACIN', description: 'Driving accessibility and inclusion in services and products.', link: 'https://sfia-online.org/en/sfia-9/skills/accessibility-and-inclusion', time_estimation_in_weeks: 8 },
  { title: 'Analytical classification and coding', acronym: 'ANCC', description: 'Interpreting information and assigning classifications or labels based on domain-specific knowledge, standards and guidelines to enable data analysis and use.', link: 'https://sfia-online.org/en/sfia-9/skills/analytical-classification-and-coding', time_estimation_in_weeks: 16 },
  { title: 'Animation development', acronym: 'ADEV', description: 'Designing and developing animated and interactive systems such as games, simulations and virtual environments.', link: 'https://sfia-online.org/en/sfia-9/skills/animation-development', time_estimation_in_weeks: 24 },
  { title: 'Application support', acronym: 'ASUP', description: 'Delivering management, technical and administrative services to support and maintain live applications.', link: 'https://sfia-online.org/en/sfia-9/skills/application-support', time_estimation_in_weeks: 12 },
  { title: 'Artificial intelligence (AI) and data ethics', acronym: 'AIDE', description: 'Implementing and promoting ethical practices in the design, development, deployment and use of AI and data technologies.', link: 'https://sfia-online.org/en/sfia-9/skills/ai-data-ethics', time_estimation_in_weeks: 20 },
  { title: 'Asset management', acronym: 'ASMG', description: 'Managing the full lifecycle of assets from acquisition, operation, maintenance to disposal.', link: 'https://sfia-online.org/en/sfia-9/skills/asset-management', time_estimation_in_weeks: 18 },
  { title: 'Audit', acronym: 'AUDT', description: 'Delivering independent, risk-based assessments of the effectiveness of processes, the controls and the compliance environment of an organisation.', link: 'https://sfia-online.org/en/sfia-9/skills/audit', time_estimation_in_weeks: 14 },
  { title: 'Availability management', acronym: 'AVMT', description: 'Ensuring services deliver agreed levels of availability to meet the current and future needs of the business.', link: 'https://sfia-online.org/en/sfia-9/skills/availability-management', time_estimation_in_weeks: 10 },
  { title: 'Benefits management', acronym: 'BENM', description: 'Forecasting, planning and monitoring the emergence and effective realisation of anticipated benefits from projects and programmes.', link: 'https://sfia-online.org/en/sfia-9/skills/benefits-management', time_estimation_in_weeks: 22 },
  { title: 'Bid/proposal management', acronym: 'BIDM', description: 'Managing preparation and submission of bids and proposals for contracts, grants, projects, or services.', link: 'https://sfia-online.org/en/sfia-9/skills/bid-proposal-management', time_estimation_in_weeks: 15 },
  { title: 'Brand management', acronym: 'BRMG', description: 'Managing brand strategy to establish and enhance brand identity and value aligned with organisational goals.', link: 'https://sfia-online.org/en/sfia-9/skills/brand-management', time_estimation_in_weeks: 18 },
  { title: 'Budgeting and forecasting', acronym: 'BUDF', description: 'Developing and managing financial budgets and forecasts to enable effective decision-making and resource allocation.', link: 'https://sfia-online.org/en/sfia-9/skills/budgeting-and-forecasting', time_estimation_in_weeks: 20 },
  { title: 'Business administration', acronym: 'ADMN', description: 'Managing and performing administrative services and tasks to enable individuals, teams and organisations to succeed in their objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/business-administration', time_estimation_in_weeks: 12 },
  { title: 'Business intelligence', acronym: 'BINT', description: 'Developing, producing and delivering regular and one-off management information to provide insights and aid decision-making.', link: 'https://sfia-online.org/en/sfia-9/skills/business-intelligence', time_estimation_in_weeks: 16 },
  { title: 'Business modelling', acronym: 'BSMO', description: 'Creating abstract or distilled models of business scenarios, representing processes, data and roles to support decision-making and analysis.', link: 'https://sfia-online.org/en/sfia-9/skills/business-modelling', time_estimation_in_weeks: 14 },
  { title: 'Business process improvement', acronym: 'BPRE', description: 'Creating new and potentially disruptive approaches to performing business activities.', link: 'https://sfia-online.org/en/sfia-9/skills/business-process-improvement', time_estimation_in_weeks: 18 },
  { title: 'Business situation analysis', acronym: 'BUSA', description: 'Investigating business situations to define recommendations for improvement action.', link: 'https://sfia-online.org/en/sfia-9/skills/business-situation-analysis', time_estimation_in_weeks: 16 },
  { title: 'Capacity management', acronym: 'CPMG', description: 'Ensuring service components have the capacity and performance to meet current and planned business needs.', link: 'https://sfia-online.org/en/sfia-9/skills/capacity-management', time_estimation_in_weeks: 12 },
  { title: 'Certification scheme operation', acronym: 'CSOP', description: 'Designing, developing and operating certification schemes, accreditations and credentials, including digital credentials or badges.', link: 'https://sfia-online.org/en/sfia-9/skills/certification-scheme-operation', time_estimation_in_weeks: 20 },
  { title: 'Change control', acronym: 'CHMG', description: 'Assessing risks associated with proposed changes and ensuring changes to products, services or systems are controlled and coordinated.', link: 'https://sfia-online.org/en/sfia-9/skills/change-control', time_estimation_in_weeks: 14 },
  { title: 'Competency assessment', acronym: 'LEDA', description: 'Assessing knowledge, skills, competency and behaviours by any means, whether formal or informal, against frameworks such as SFIA.', link: 'https://sfia-online.org/en/sfia-9/skills/competency-assessment', time_estimation_in_weeks: 18 },
  { title: 'Configuration management', acronym: 'CFMG', description: 'Planning, identifying, controlling, accounting for and auditing of configuration items (CIs) and their interrelationships.', link: 'https://sfia-online.org/en/sfia-9/skills/configuration-management', time_estimation_in_weeks: 16 },
  { title: 'Consultancy', acronym: 'CNSL', description: 'Providing advice and recommendations, based on expertise and experience, to address client needs.', link: 'https://sfia-online.org/en/sfia-9/skills/consultancy', time_estimation_in_weeks: 20 },
  { title: 'Content design and authoring', acronym: 'INCA', description: 'Planning, designing and creating content that meets user-centred and organisational needs, encompassing textual information, graphical content and multimedia elements.', link: 'https://sfia-online.org/en/sfia-9/skills/content-design-and-authoring', time_estimation_in_weeks: 18 },
  { title: 'Content publishing', acronym: 'ICPM', description: 'Managing processes to collect, assemble and publish content across various channels to meet organisational and audience needs.', link: 'https://sfia-online.org/en/sfia-9/skills/content-publishing', time_estimation_in_weeks: 16 },
  { title: 'Continuity management', acronym: 'COPL', description: 'Developing, implementing and testing a business continuity framework.', link: 'https://sfia-online.org/en/sfia-9/skills/continuity-management', time_estimation_in_weeks: 20 },
  { title: 'Contract management', acronym: 'ITCM', description: 'Managing and operating formal contracts, addressing supplier and client needs in product and service provision.', link: 'https://sfia-online.org/en/sfia-9/skills/contract-management', time_estimation_in_weeks: 18 },
  { title: 'Cost management', acronym: 'COMG', description: 'Planning, controlling and analysing costs to enable the effective use of financial resources.', link: 'https://sfia-online.org/en/sfia-9/skills/cost-management', time_estimation_in_weeks: 16 },
  { title: 'Customer engagement and loyalty', acronym: 'CELO', description: 'Developing and executing strategies to attract, engage and retain customers through targeted communications and loyalty initiatives.', link: 'https://sfia-online.org/en/sfia-9/skills/customer-engagement-and-loyalty', time_estimation_in_weeks: 18 },
  { title: 'Customer experience', acronym: 'CEXP', description: 'Ensuring the delivery of high-quality interactions and experiences that meet customer expectations across all touchpoints and channels.', link: 'https://sfia-online.org/en/sfia-9/skills/customer-experience', time_estimation_in_weeks: 20 },
  { title: 'Customer service support', acronym: 'CSMG', description: 'Managing and operating customer service or service desk functions.', link: 'https://sfia-online.org/en/sfia-9/skills/customer-service-support', time_estimation_in_weeks: 14 },
  { title: 'Cybercrime investigation', acronym: 'CRIM', description: 'Investigates cybercrimes, collects evidence, determines incident impacts and collaborates with legal teams to protect digital assets.', link: 'https://sfia-online.org/en/sfia-9/skills/cybercrime-investigation', time_estimation_in_weeks: 22 },
  { title: 'Data analytics', acronym: 'DAAN', description: 'Enabling data-driven decision making by extracting, analysing and communicating insights from structured and unstructured data.', link: 'https://sfia-online.org/en/sfia-9/skills/data-analytics', time_estimation_in_weeks: 20 },
  { title: 'Data engineering', acronym: 'DENG', description: 'Designing, building, operationalising, securing and monitoring data pipelines, stores and real-time processing systems for scalable and reliable data management.', link: 'https://sfia-online.org/en/sfia-9/skills/data-engineering', time_estimation_in_weeks: 24 },
  { title: 'Data management', acronym: 'DATM', description: 'Developing and implementing plans, policies and practices that control, protect and optimise the value and governance of data assets.', link: 'https://sfia-online.org/en/sfia-9/skills/data-management', time_estimation_in_weeks: 18 },
  { title: 'Data modelling and design', acronym: 'DTAN', description: 'Developing models and diagrams to represent, communicate and manage data requirements and data assets.', link: 'https://sfia-online.org/en/sfia-9/skills/data-modelling-and-design', time_estimation_in_weeks: 16 },
  { title: 'Data science', acronym: 'DATS', description: 'Applying mathematics, statistics, data mining and predictive modelling techniques to gain insights, predict behaviours and generate value from data.', link: 'https://sfia-online.org/en/sfia-9/skills/data-science', time_estimation_in_weeks: 24 },
  { title: 'Data visualisation', acronym: 'VISL', description: 'Facilitating understanding of data by displaying concepts, ideas and facts using graphical representations.', link: 'https://sfia-online.org/en/sfia-9/skills/data-visualisation', time_estimation_in_weeks: 18 },
  { title: 'Database administration', acronym: 'DBAD', description: 'Installing, configuring, monitoring, maintaining databases and data stores, ensuring performance and security and adapting to evolving technologies.', link: 'https://sfia-online.org/en/sfia-9/skills/database-administration', time_estimation_in_weeks: 20 },
  { title: 'Database design', acronym: 'DBDS', description: 'Specifying, designing and maintaining mechanisms for storing and accessing data across various environments and platforms.', link: 'https://sfia-online.org/en/sfia-9/skills/database-design', time_estimation_in_weeks: 18 },
  { title: 'Delivery management', acronym: 'DEMG', description: 'Ensuring successful delivery of new or updated products and services through effective leadership and collaboration within defined delivery cycles.', link: 'https://sfia-online.org/en/sfia-9/skills/delivery-management', time_estimation_in_weeks: 22 },
  { title: 'Demand management', acronym: 'DEMM', description: 'Analysing and proactively managing business demand for new services or modifications to existing service features or volumes.', link: 'https://sfia-online.org/en/sfia-9/skills/demand-management', time_estimation_in_weeks: 18 },
  { title: 'Deployment', acronym: 'DEPL', description: 'Transitioning software from development to live usage, managing risks and ensuring it works as intended.', link: 'https://sfia-online.org/en/sfia-9/skills/deployment', time_estimation_in_weeks: 16 },
  { title: 'Digital forensics', acronym: 'DGFS', description: 'Recovering and investigating material found in digital devices.', link: 'https://sfia-online.org/en/sfia-9/skills/digital-forensics', time_estimation_in_weeks: 20 },
  { title: 'Digital marketing', acronym: 'DIGM', description: 'Planning and executing activities to promote products, services and brands through digital channels and technologies.', link: 'https://sfia-online.org/en/sfia-9/skills/digital-marketing', time_estimation_in_weeks: 18 },
  { title: 'Emerging technology monitoring', acronym: 'EMRG', description: 'Identifying and assessing new and emerging technologies, products, services, methods and techniques.', link: 'https://sfia-online.org/en/sfia-9/skills/emerging-technology-monitoring', time_estimation_in_weeks: 20 },
  { title: 'Employee experience', acronym: 'EEXP', description: 'Enhancing employee engagement and ways of working, empowering employees and supporting their health and wellbeing.', link: 'https://sfia-online.org/en/sfia-9/skills/employee-experience', time_estimation_in_weeks: 18 },
  { title: 'Enterprise and business architecture', acronym: 'STPL', description: 'Aligning an organisation\'s technology strategy with its business mission, strategy and processes and documenting this using architectural models.', link: 'https://sfia-online.org/en/sfia-9/skills/enterprise-and-business-architecture', time_estimation_in_weeks: 22 },
  { title: 'Facilities management', acronym: 'DCMA', description: 'Planning, designing and managing the buildings, space and facilities which, collectively, make up the IT estate.', link: 'https://sfia-online.org/en/sfia-9/skills/facilities-management', time_estimation_in_weeks: 18 },
  { title: 'Feasibility assessment', acronym: 'FEAS', description: 'Defining, evaluating and describing business change options for financial, technical and business feasibility and strategic alignment.', link: 'https://sfia-online.org/en/sfia-9/skills/feasibility-assessment', time_estimation_in_weeks: 20 },
  { title: 'Financial analysis', acronym: 'FIAN', description: 'Conducting in-depth analysis of financial data to derive insights and support decision-making.', link: 'https://sfia-online.org/en/sfia-9/skills/financial-analysis', time_estimation_in_weeks: 18 },
  { title: 'Financial management', acronym: 'FMIT', description: 'Managing the effective use and control of financial resources to support business strategies, compliance and risk mitigation.', link: 'https://sfia-online.org/en/sfia-9/skills/financial-management', time_estimation_in_weeks: 22 },
  { title: 'Formal research', acronym: 'RSCH', description: 'Systematically creating new knowledge by data gathering, innovation, experimentation, evaluation and dissemination.', link: 'https://sfia-online.org/en/sfia-9/skills/formal-research', time_estimation_in_weeks: 24 },
  { title: 'Functional testing', acronym: 'TEST', description: 'Assessing specified or unspecified functional requirements and characteristics of products, systems and services through investigation and testing.', link: 'https://sfia-online.org/en/sfia-9/skills/functional-testing', time_estimation_in_weeks: 16 },
  { title: 'Governance', acronym: 'GOVN', description: 'Defining and operating frameworks for decision-making, risk management, stakeholder relationships and compliance with organisational and regulatory obligations.', link: 'https://sfia-online.org/en/sfia-9/skills/governance', time_estimation_in_weeks: 20 },
  { title: 'Graphic design', acronym: 'GRDN', description: 'Creating and applying visual concepts to communicate ideas, enhance aesthetics and improve user experience across digital and print media.', link: 'https://sfia-online.org/en/sfia-9/skills/graphic-design', time_estimation_in_weeks: 18 },
  { title: 'Hardware design', acronym: 'HWDE', description: 'Specifying and designing hardware systems and components to meet defined requirements by following agreed design principles and standards.', link: 'https://sfia-online.org/en/sfia-9/skills/hardware-design', time_estimation_in_weeks: 22 },
  { title: 'High-performance computing', acronym: 'HPCC', description: 'Using advanced computer systems and special programming techniques to solve complex computational problems.', link: 'https://sfia-online.org/en/sfia-9/skills/high-performance-computing', time_estimation_in_weeks: 24 },
  { title: 'Identity and access management', acronym: 'IAMT', description: 'Manages identity verification and access permissions within organisational systems and environments.', link: 'https://sfia-online.org/en/sfia-9/skills/identity-and-access-management', time_estimation_in_weeks: 18 },
  { title: 'Incident management', acronym: 'USUP', description: 'Coordinating responses to a diverse range of incidents to minimise negative impacts and quickly restore services.', link: 'https://sfia-online.org/en/sfia-9/skills/incident-management', time_estimation_in_weeks: 16 },
  { title: 'Information and data compliance', acronym: 'PEDP', description: 'Implementing and promoting compliance with information and data management legislation.', link: 'https://sfia-online.org/en/sfia-9/skills/information-and-data-compliance', time_estimation_in_weeks: 20 },
  { title: 'Information assurance', acronym: 'INAS', description: 'Protecting against and managing risks related to the use, storage and transmission of data and information systems.', link: 'https://sfia-online.org/en/sfia-9/skills/information-assurance', time_estimation_in_weeks: 18 },
  { title: 'Information management', acronym: 'IRMG', description: 'Enabling the effective management and use of information assets.', link: 'https://sfia-online.org/en/sfia-9/skills/information-management', time_estimation_in_weeks: 16 },
  { title: 'Information security', acronym: 'SCTY', description: 'Defining and operating a framework of security controls and security management strategies.', link: 'https://sfia-online.org/en/sfia-9/skills/information-security', time_estimation_in_weeks: 22 },
  { title: 'Information systems coordination', acronym: 'ISCO', description: 'Coordinating information and technology strategies where the adoption of a common approach would benefit the organisation.', link: 'https://sfia-online.org/en/sfia-9/skills/information-systems-coordination', time_estimation_in_weeks: 18 },
  { title: 'Infrastructure design', acronym: 'IFDN', description: 'Designing technology infrastructure to meet business requirements, ensuring scalability, reliability, security and alignment with strategic objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/infrastructure-design', time_estimation_in_weeks: 20 },
  { title: 'Infrastructure operations', acronym: 'ITOP', description: 'Provisioning, deploying, configuring, operating and optimising technology infrastructure across physical, virtual and cloud-based environments.', link: 'https://sfia-online.org/en/sfia-9/skills/infrastructure-operations', time_estimation_in_weeks: 18 },
  { title: 'Innovation management', acronym: 'INOV', description: 'Identifying, prioritising, incubating and exploiting opportunities provided by information, communication and digital technologies.', link: 'https://sfia-online.org/en/sfia-9/skills/innovation-management', time_estimation_in_weeks: 22 },
  { title: 'Investment appraisal', acronym: 'INVA', description: 'Assessing the attractiveness of possible investments or projects.', link: 'https://sfia-online.org/en/sfia-9/skills/investment-appraisal', time_estimation_in_weeks: 20 },
  { title: 'Job analysis and design', acronym: 'JADN', description: 'Planning, analysing and designing job roles and structures to align with organisational requirements, goals and culture.', link: 'https://sfia-online.org/en/sfia-9/skills/job-analysis-and-design', time_estimation_in_weeks: 18 },
  { title: 'Knowledge management', acronym: 'KNOW', description: 'Systematically capturing, developing and leveraging vital knowledge to create value and enhance organisational performance.', link: 'https://sfia-online.org/en/sfia-9/skills/knowledge-management', time_estimation_in_weeks: 20 },
  { title: 'Learning and development management', acronym: 'ETMG', description: 'Delivering management, advisory and administrative services to support the development of knowledge, skills and competencies.', link: 'https://sfia-online.org/en/sfia-9/skills/learning-and-development-management', time_estimation_in_weeks: 18 },
  { title: 'Learning delivery', acronym: 'ETDL', description: 'Transferring knowledge, developing skills and changing behaviours using a range of techniques, resources and media.', link: 'https://sfia-online.org/en/sfia-9/skills/learning-delivery', time_estimation_in_weeks: 16 },
  { title: 'Learning design and development', acronym: 'TMCR', description: 'Designing and developing resources to transfer knowledge, develop skills and change behaviours.', link: 'https://sfia-online.org/en/sfia-9/skills/learning-design-and-development', time_estimation_in_weeks: 18 },
  { title: 'Machine learning', acronym: 'MLNG', description: 'Developing systems that learn from data and experience, improving performance, accuracy and adaptability in dynamic environments.', link: 'https://sfia-online.org/en/sfia-9/skills/machine-learning', time_estimation_in_weeks: 24 },
  { title: 'Market research', acronym: 'MRCH', description: 'Gathering, analysing and interpreting data about markets, customers and competitors to inform business decisions and strategies.', link: 'https://sfia-online.org/en/sfia-9/skills/market-research', time_estimation_in_weeks: 20 },
  { title: 'Marketing campaign management', acronym: 'MKCM', description: 'Executing, monitoring and optimising marketing campaigns across various channels to engage target audiences and achieve desired outcomes.', link: 'https://sfia-online.org/en/sfia-9/skills/marketing-campaign-management', time_estimation_in_weeks: 18 },
  { title: 'Marketing management', acronym: 'MKTG', description: 'Developing, implementing and managing marketing strategies and plans to achieve organisational objectives and drive business growth.', link: 'https://sfia-online.org/en/sfia-9/skills/marketing-management', time_estimation_in_weeks: 22 },
  { title: 'Measurement', acronym: 'MEAS', description: 'Developing and operating a measurement capability to support agreed organisational information needs.', link: 'https://sfia-online.org/en/sfia-9/skills/measurement', time_estimation_in_weeks: 18 },
  { title: 'Methods and tools', acronym: 'METL', description: 'Leads the adoption, management and optimisation of methods and tools, ensuring effective use and alignment with organisational objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/methods-and-tools', time_estimation_in_weeks: 20 },
  { title: 'Network design', acronym: 'NTDS', description: 'Designing communication networks to meet business requirements, ensuring scalability, reliability, security and alignment with strategic objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/network-design', time_estimation_in_weeks: 22 },
  { title: 'Network support', acronym: 'NTAS', description: 'Providing maintenance and support services for communications networks.', link: 'https://sfia-online.org/en/sfia-9/skills/network-support', time_estimation_in_weeks: 18 },
  { title: 'Non-functional testing', acronym: 'NFTS', description: 'Assessing systems and services to evaluate performance, security, scalability and other non-functional qualities against requirements or expected standards.', link: 'https://sfia-online.org/en/sfia-9/skills/non-functional-testing', time_estimation_in_weeks: 20 },
  { title: 'Numerical analysis', acronym: 'NUAN', description: 'Creating, analysing, implementing, testing and improving algorithms for numerically solving mathematical problems.', link: 'https://sfia-online.org/en/sfia-9/skills/numerical-analysis', time_estimation_in_weeks: 18 },
  { title: 'Offensive cyber operations', acronym: 'OCOP', description: 'Plans, executes and manages offensive cybersecurity operations, including target selection, electronic target folders and post-operation analysis.', link: 'https://sfia-online.org/en/sfia-9/skills/offensive-cyber-operations', time_estimation_in_weeks: 22 },
  { title: 'Organisation design and implementation', acronym: 'ORDI', description: 'Planning, designing and implementing an integrated organisation structure and culture.', link: 'https://sfia-online.org/en/sfia-9/skills/organisation-design-and-implementation', time_estimation_in_weeks: 20 },
  { title: 'Organisational capability development', acronym: 'OCDV', description: 'Providing leadership, advice and implementation support to assess organisational capabilities and to identify, prioritise and implement improvements.', link: 'https://sfia-online.org/en/sfia-9/skills/organisational-capability-development', time_estimation_in_weeks: 18 },
  { title: 'Organisational change enablement', acronym: 'OCEN', description: 'Facilitates cultural and behavioural change by enabling individuals and teams to embed new ways of working and adapt to changes.', link: 'https://sfia-online.org/en/sfia-9/skills/organisational-change-enablement', time_estimation_in_weeks: 16 },
  { title: 'Organisational change management', acronym: 'CIPM', description: 'Planning, designing and implementing activities to transition the organisation and people to the required future state.', link: 'https://sfia-online.org/en/sfia-9/skills/organisational-change-management', time_estimation_in_weeks: 20 },
  { title: 'Organisational facilitation', acronym: 'OFCL', description: 'Supporting workgroups to implement principles and practices for effective teamwork across organisational boundaries and professional specialisms.', link: 'https://sfia-online.org/en/sfia-9/skills/organisational-facilitation', time_estimation_in_weeks: 18 },
  { title: 'Penetration testing', acronym: 'PENT', description: 'Testing the effectiveness of security controls by emulating the tools and techniques of likely attackers.', link: 'https://sfia-online.org/en/sfia-9/skills/penetration-testing', time_estimation_in_weeks: 22 },
  { title: 'Performance management', acronym: 'PEMT', description: 'Improving organisational performance by developing the performance of individuals and workgroups to meet agreed objectives with measurable results.', link: 'https://sfia-online.org/en/sfia-9/skills/performance-management', time_estimation_in_weeks: 20 },
  { title: 'Portfolio management', acronym: 'POMG', description: 'Developing and applying a management framework to define and deliver a portfolio of programmes, projects and/or ongoing services.', link: 'https://sfia-online.org/en/sfia-9/skills/portfolio-management', time_estimation_in_weeks: 22 },
  { title: 'Portfolio, programme and project support', acronym: 'PROF', description: 'Providing support and guidance on portfolio, programme and project management processes, procedures, tools and techniques.', link: 'https://sfia-online.org/en/sfia-9/skills/portfolio-programme-and-project-support', time_estimation_in_weeks: 18 },
  { title: 'Problem management', acronym: 'PBMG', description: 'Managing the lifecycle of all problems that have occurred or could occur in delivering a service.', link: 'https://sfia-online.org/en/sfia-9/skills/problem-management', time_estimation_in_weeks: 16 },
  { title: 'Process testing', acronym: 'PRTS', description: 'Assessing documented and undocumented process flows within a product, system or service against business needs through investigation and testing.', link: 'https://sfia-online.org/en/sfia-9/skills/process-testing', time_estimation_in_weeks: 18 },
  { title: 'Product management', acronym: 'PROD', description: 'Managing and developing products or services throughout their full lifecycle, from inception through growth, maturity, and decline, to retirement.', link: 'https://sfia-online.org/en/sfia-9/skills/product-management', time_estimation_in_weeks: 20 },
  { title: 'Professional development', acronym: 'PDSV', description: 'Facilitating the professional development of individuals in line with their career goals and organisational requirements.', link: 'https://sfia-online.org/en/sfia-9/skills/professional-development', time_estimation_in_weeks: 18 },
  { title: 'Programme management', acronym: 'PGMG', description: 'Identifying, planning and coordinating a set of related projects and activities in support of specific business strategies and objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/programme-management', time_estimation_in_weeks: 22 },
  { title: 'Programming/software development', acronym: 'PROG', description: 'Developing software components to deliver value to stakeholders.', link: 'https://sfia-online.org/en/sfia-9/skills/programming-software-development', time_estimation_in_weeks: 24 },
  { title: 'Project management', acronym: 'PRMG', description: 'Delivering agreed project outcomes by aligning appropriate management techniques, collaboration, leadership and governance to specific project and organisational contexts.', link: 'https://sfia-online.org/en/sfia-9/skills/project-management', time_estimation_in_weeks: 20 },
  { title: 'Quality assurance', acronym: 'QUAS', description: 'Assuring, through ongoing and periodic assessments and reviews, that the organisation’s quality objectives are being met.', link: 'https://sfia-online.org/en/sfia-9/skills/quality-assurance', time_estimation_in_weeks: 18 },
  { title: 'Quality management', acronym: 'QUMG', description: 'Defining and operating a management framework of processes and working practices to deliver the organisation\'s quality objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/quality-management', time_estimation_in_weeks: 20 },
  { title: 'Radio frequency engineering', acronym: 'RFEN', description: 'Designing, installing and maintaining radio frequency based devices and software.', link: 'https://sfia-online.org/en/sfia-9/skills/radio-frequency-engineering', time_estimation_in_weeks: 22 },
  { title: 'Real-time/embedded systems development', acronym: 'RESD', description: 'Designing and developing reliable real-time software typically within embedded systems.', link: 'https://sfia-online.org/en/sfia-9/skills/real-time-embedded-systems-development', time_estimation_in_weeks: 24 },
  { title: 'Records management', acronym: 'RMGT', description: 'Planning, implementing and managing the full lifecycle of organisational records.', link: 'https://sfia-online.org/en/sfia-9/skills/records-management', time_estimation_in_weeks: 18 },
  { title: 'Release management', acronym: 'RELM', description: 'Managing the release of new and updated services into production, ensuring alignment with business objectives and compliance standards.', link: 'https://sfia-online.org/en/sfia-9/skills/release-and-deployment', time_estimation_in_weeks: 20 },
  { title: 'Requirements definition and management', acronym: 'REQM', description: 'Managing requirements through the entire delivery and operational lifecycle.', link: 'https://sfia-online.org/en/sfia-9/skills/requirements-definition-and-management', time_estimation_in_weeks: 18 },
  { title: 'Resourcing', acronym: 'RESC', description: 'Acquiring, deploying and onboarding resources.', link: 'https://sfia-online.org/en/sfia-9/skills/resourcing', time_estimation_in_weeks: 16 },
  { title: 'Risk management', acronym: 'BURM', description: 'Planning and implementing processes for managing risk across the enterprise, aligned with organisational strategy and governance frameworks.', link: 'https://sfia-online.org/en/sfia-9/skills/risk-management', time_estimation_in_weeks: 20 },
  { title: 'Safety assessment', acronym: 'SFAS', description: 'Assessing safety-related software and hardware systems to determine compliance with standards and required levels of safety integrity.', link: 'https://sfia-online.org/en/sfia-9/skills/safety-assessment', time_estimation_in_weeks: 22 },
  { title: 'Safety engineering', acronym: 'SFEN', description: 'Applying appropriate methods to assure safety during all lifecycle phases of safety-related systems developments.', link: 'https://sfia-online.org/en/sfia-9/skills/safety-engineering', time_estimation_in_weeks: 24 },
  { title: 'Sales support', acronym: 'SSUP', description: 'Providing advice and support to the sales force, customers and sales partners.', link: 'https://sfia-online.org/en/sfia-9/skills/sales-support', time_estimation_in_weeks: 18 },
  { title: 'Scientific modelling', acronym: 'SCMO', description: 'Applying computer simulation and other forms of computation to solve real-world problems in scientific disciplines.', link: 'https://sfia-online.org/en/sfia-9/skills/scientific-modelling', time_estimation_in_weeks: 20 },
  { title: 'Security operations', acronym: 'SCAD', description: 'Manages and administers security measures, using tools and intelligence to protect assets, ensuring compliance and operational integrity.', link: 'https://sfia-online.org/en/sfia-9/skills/security-operations', time_estimation_in_weeks: 18 },
  { title: 'Selling', acronym: 'SALE', description: 'Finding prospective customers and working with them to identify needs, influence purchase decisions and enhance future business opportunities.', link: 'https://sfia-online.org/en/sfia-9/skills/selling', time_estimation_in_weeks: 16 },
  { title: 'Service acceptance', acronym: 'SEAC', description: 'Managing the process to obtain formal confirmation that service acceptance criteria have been met.', link: 'https://sfia-online.org/en/sfia-9/skills/service-acceptance', time_estimation_in_weeks: 20 },
  { title: 'Service catalogue management', acronym: 'SCMG', description: 'Providing a source of consistent information about available services and products to customers and users.', link: 'https://sfia-online.org/en/sfia-9/skills/service-catalogue-management', time_estimation_in_weeks: 18 },
  { title: 'Service level management', acronym: 'SLMO', description: 'Agreeing targets for service levels and assessing, monitoring and managing the delivery of services against the targets.', link: 'https://sfia-online.org/en/sfia-9/skills/service-level-management', time_estimation_in_weeks: 20 },
  { title: 'Software configuration', acronym: 'PORT', description: 'Designing and deploying software product configurations into software environments or platforms.', link: 'https://sfia-online.org/en/sfia-9/skills/software-configuration', time_estimation_in_weeks: 18 },
  { title: 'Software design', acronym: 'SWDN', description: 'Architecting and designing software to meet specified requirements, ensuring adherence to established standards and principles.', link: 'https://sfia-online.org/en/sfia-9/skills/software-design', time_estimation_in_weeks: 22 },
  { title: 'Solution architecture', acronym: 'ARCH', description: 'Developing and communicating a multi-dimensional solution architecture to deliver agreed business outcomes.', link: 'https://sfia-online.org/en/sfia-9/skills/solution-architecture', time_estimation_in_weeks: 20 },
  { title: 'Sourcing', acronym: 'SORC', description: 'Managing, or providing advice on, the procurement or commissioning of products and services.', link: 'https://sfia-online.org/en/sfia-9/skills/sourcing', time_estimation_in_weeks: 18 },
  { title: 'Specialist advice', acronym: 'TECH', description: 'Providing authoritative, professional advice and direction in a specialist area.', link: 'https://sfia-online.org/en/sfia-9/skills/specialist-advice', time_estimation_in_weeks: 20 },
  { title: 'Stakeholder relationship management', acronym: 'RLMT', description: 'Systematically analysing, managing and influencing stakeholder relationships to achieve mutually beneficial outcomes through structured engagement.', link: 'https://sfia-online.org/en/sfia-9/skills/stakeholder-relationship-management', time_estimation_in_weeks: 18 },
  { title: 'Storage management', acronym: 'STMG', description: 'Provisioning, configuring and optimising on-premises and cloud-based storage solutions, ensuring data availability, security and alignment with business objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/storage-management', time_estimation_in_weeks: 20 },
  { title: 'Strategic planning', acronym: 'ITSP', description: 'Creating and maintaining organisational-level strategies to align overall business plans, actions and resources with high-level business objectives.', link: 'https://sfia-online.org/en/sfia-9/skills/strategic-planning', time_estimation_in_weeks: 22 },
  { title: 'Subject formation', acronym: 'SUBF', description: 'Specifying, designing and developing curricula within a structured and systematic education environment.', link: 'https://sfia-online.org/en/sfia-9/skills/subject-formation', time_estimation_in_weeks: 18 },
  { title: 'Supplier management', acronym: 'SUPP', description: 'Aligning the organisation’s supplier performance objectives and activities with sourcing strategies and plans, balancing costs, efficiencies and service quality.', link: 'https://sfia-online.org/en/sfia-9/skills/supplier-management', time_estimation_in_weeks: 20 },
  { title: 'Sustainability', acronym: 'SUST', description: 'Advising and leading sustainability initiatives to reduce environmental impact and ensure compliance with relevant standards and regulations.', link: 'https://sfia-online.org/en/sfia-9/skills/sustainability', time_estimation_in_weeks: 18 },
  { title: 'System software administration', acronym: 'SYSP', description: 'Installing, managing and maintaining operating systems, data management, office automation and utility software across various infrastructure environments.', link: 'https://sfia-online.org/en/sfia-9/skills/system-software-administration', time_estimation_in_weeks: 20 },
  { title: 'Systems and software lifecycle engineering', acronym: 'SLEN', description: 'Establishing and deploying an environment for developing, continually improving and securely operating software and systems products and services.', link: 'https://sfia-online.org/en/sfia-9/skills/systems-software-lifecycle-engineering', time_estimation_in_weeks: 22 },
  { title: 'Systems design', acronym: 'DESN', description: 'Designing systems to meet specified requirements and agreed systems architectures.', link: 'https://sfia-online.org/en/sfia-9/skills/systems-design', time_estimation_in_weeks: 18 },
  { title: 'Systems development management', acronym: 'DLMG', description: 'Planning, estimating and executing systems development work to time, budget and quality targets.', link: 'https://sfia-online.org/en/sfia-9/skills/systems-development-management', time_estimation_in_weeks: 20 },
  { title: 'Systems installation and removal', acronym: 'HSIN', description: 'Installing and testing, or decommissioning and removing, systems or system components.', link: 'https://sfia-online.org/en/sfia-9/skills/systems-installation-removal', time_estimation_in_weeks: 16 },
  { title: 'Systems integration and build', acronym: 'SINT', description: 'Planning, implementing and controlling activities to integrate system elements, subsystems and interfaces to create operational systems, products or services.', link: 'https://sfia-online.org/en/sfia-9/skills/systems-integration-and-build', time_estimation_in_weeks: 20 },
  { title: 'Teaching', acronym: 'TEAC', description: 'Delivering and assessing curricula in a structured and systematic education environment.', link: 'https://sfia-online.org/en/sfia-9/skills/teaching', time_estimation_in_weeks: 18 },
  { title: 'Technology service management', acronym: 'ITMG', description: 'Managing the provision of technology-based services to meet defined organisational needs.', link: 'https://sfia-online.org/en/sfia-9/skills/technology-service-management', time_estimation_in_weeks: 20 },
  { title: 'Threat intelligence', acronym: 'THIN', description: 'Developing and sharing actionable insights on current and potential security threats to the success or integrity of an organisation.', link: 'https://sfia-online.org/en/sfia-9/skills/threat-intelligence', time_estimation_in_weeks: 22 },
  { title: 'User acceptance testing', acronym: 'BPTS', description: 'Validating systems, products, business processes or services to determine whether the acceptance criteria have been satisfied.', link: 'https://sfia-online.org/en/sfia-9/skills/user-acceptance-testing', time_estimation_in_weeks: 18 },
  { title: 'User experience analysis', acronym: 'UNAN', description: 'Understanding the context of use for systems, products and services and specifying user experience requirements and design goals.', link: 'https://sfia-online.org/en/sfia-9/skills/user-experience-analysis', time_estimation_in_weeks: 20 },
  { title: 'User experience design', acronym: 'HCEV', description: 'Producing design concepts and prototypes for user interactions and experiences of a product, system or service.', link: 'https://sfia-online.org/en/sfia-9/skills/user-experience-design', time_estimation_in_weeks: 18 },
  { title: 'User experience evaluation', acronym: 'USEV', description: 'Validating systems, products or services against user experience goals, metrics and targets.', link: 'https://sfia-online.org/en/sfia-9/skills/user-experience-evaluation', time_estimation_in_weeks: 16 },
  { title: 'User research', acronym: 'URCH', description: 'Identifying users\' behaviours, needs and motivations using observational research methods.', link: 'https://sfia-online.org/en/sfia-9/skills/user-research', time_estimation_in_weeks: 20 },
  { title: 'Vulnerability assessment', acronym: 'VUAS', description: 'Identifying and classifying security vulnerabilities in networks, systems and applications and mitigating or eliminating their impact.', link: 'https://sfia-online.org/en/sfia-9/skills/vulnerability-assessment', time_estimation_in_weeks: 22 },
  { title: 'Vulnerability research', acronym: 'VURE', description: 'Conducting applied research to discover, evaluate and mitigate new or unknown security vulnerabilities and weaknesses.', link: 'https://sfia-online.org/en/sfia-9/skills/vulnerability-research', time_estimation_in_weeks: 20 },
  { title: 'Workforce planning', acronym: 'WFPL', description: 'Strategically projecting the demand for people and skills and proactively planning the workforce supply to meet organisational needs.', link: 'https://sfia-online.org/en/sfia-9/skills/workforce-planning', time_estimation_in_weeks: 18 }
])

skill_keywords = {
  'Software Engineer' => %w[software development programming testing deployment systems-design software-design],
  'Data Scientist' => %w[data-analytics data-visualisation data-science data-management machine-learning],
  'Project Manager' => %w[project-management risk-management portfolio-management requirements-definition],
  'Business Analyst' => %w[requirements-definition business-modelling stakeholder-relationship-management],
  'Cybersecurity Engineer' => %w[information-security digital-forensics threat-intelligence penetration-testing],
  'Recruiter' => %w[resourcing competency-assessment job-analysis professional-development],
  'Research Scientist' => %w[formal-research scientific-modelling data-science],
  'University Professor' => %w[teaching learning-delivery learning-design content-authoring],
  'Secondary School Teacher' => %w[teaching subject-formation learning-delivery],
  'DevOps Engineer' => %w[infrastructure-operations systems-integration configuration-management],
  'Network Engineer' => %w[network-design network-support identity-and-access-management],
  'Systems Architect' => %w[solution-architecture enterprise-and-business-architecture systems-design],
  'Data Analyst' => %w[data-analytics data-visualisation business-intelligence],
  'Data Engineer' => %w[data-engineering data-management data-modelling],
  'Mechanical Engineer' => %w[safety-engineering hardware-design systems-design],
  'Electrical and Electronics Engineer' => %w[hardware-design infrastructure-design safety-assessment],
  'Civil Engineer' => %w[project-management safety-assessment asset-management],
  'Computer Forensic Analyst' => %w[cybercrime-investigation digital-forensics information-assurance]
}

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

careers.each_with_index do |career, i|
  career_type_title = career.career_type.title
  valid_industries = industry_career_maps[career_type_title]
  next if valid_industries.blank?

  industry_name = valid_industries.sample
  industry = Industry.find_by(name: industry_name)
  next unless industry

  seniority = ['Junior', 'Mid-Level', 'Senior'].sample
  title = "#{seniority} #{career_type_title} – #{industry.name}"

  career_skills = career.sfia_skills.to_a
  selected_skills = career_skills.sample(4)
  selected_skills = SfiaSkill.all.sample(4) if selected_skills.blank?

  description = <<~TEXT
    We're seeking a #{career_type_title.downcase} in the #{industry.name.downcase} sector.
    You’ll contribute to our team’s success through:
    - #{selected_skills.map(&:title).join(', ')}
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

# GCSE Subjects
gcse_subjects = [
  'English Language',
  'English Literature',
  'Mathematics',
  'Biology',
  'Chemistry',
  'Physics',
  'Computer Science',
  'Design and Technology',
  'Geography',
  'History',
  'French',
  'German',
  'Spanish',
  'Business Studies',
  'Economics',
  'Psychology',
  'Sociology',
  'Religious Studies',
  'Art and Design',
  'Music',
  'Physical Education'
]

# A-Level Subjects (includes all GCSE subjects plus additional A-Level specific subjects)
a_level_subjects = gcse_subjects + [
  'Further Mathematics',
  'Politics',
  'Law',
  'Philosophy',
  'Classical Civilisation',
  'Drama and Theatre',
  'Media Studies',
  'Film Studies',
  'Accounting',
  'Environmental Science'
]

qualification_types = {
  "BSc" => {title: "Bachelor of Science", level: 6, integrated: false},
  "BA" => {title: "Bachelor of Arts", level: 6, integrated: false},
  "BEng" => {title: "Bachelor of Engineering", level: 6, integrated: false},
  "BBA" => {title: "Bachelor of Business Administration", level: 6, integrated: false},
  "LLB" => {title: "Bachelor of Laws", level: 6, integrated: false},
  "MSc" => {title: "Master of Science", level: 7, integrated: false},
  "MA" => {title: "Master of Arts", level: 7, integrated: false},
  "MEng" => {title: "Master of Engineering", level: 7, integrated: false},
  "MComp" => {title: "Master of Computing", level: 7, integrated: true},
  "MMath" => {title: "Master of Mathematics", level: 7, integrated: true},
  "MBA" => {title: "Master of Business Administration", level: 7, integrated: false},
  "LLM" => {title: "Master of Laws", level: 7, integrated: false},
  "DPhil" => {title: "Doctor of Philosophy", level: 8, integrated: false},
  "DEng" => {title: "Doctor of Engineering", level: 8, integrated: false},
  "DBA" => {title: "Doctor of Business Administration", level: 8, integrated: false},
  "MD" => {title: "Doctor of Medicine", level: 8, integrated: false},
  "DDS" => {title: "Doctor of Dental Surgery", level: 8, integrated: false},
  "DVM" => {title: "Doctor of Veterinary Medicine", level: 8, integrated: false},
  "EdD" => {title: "Doctor of Education", level: 8, integrated: false},
  "PsyD" => {title: "Doctor of Psychology", level: 8, integrated: false},
  "DNP" => {title: "Doctor of Nursing Practice", level: 8, integrated: false},
  "DPharm" => {title: "Doctor of Pharmacy", level: 8, integrated: false}
}

subject_qualification_matches = {
  "Computer Science" => ["BSc", "MComp", "MSc", "DPhil"],
  "Mathematics" => ["BSc", "MMath", "MSc", "DPhil"],
  "Physics" => ["BSc", "MSc", "DPhil"],
  "Chemistry" => ["BSc", "MSc", "DPhil"],
  "Biology" => ["BSc", "MSc", "DPhil"],
  "Mechanical Engineering" => ["BEng", "MEng", "DEng"],
  "Electrical Engineering" => ["BEng", "MEng", "DEng"],
  "Civil Engineering" => ["BEng", "MEng", "DEng"],
  "Chemical Engineering" => ["BEng", "MEng", "DEng"],
  "Aerospace Engineering" => ["BEng", "MEng", "DEng"],
  "Biomedical Engineering" => ["BEng", "MEng", "DPhil"],
  "Software Engineering" => ["BEng", "MEng", "MSc", "DPhil"],
  "Business Studies" => ["BBA", "MBA", "DBA"],
  "Business Administration" => ["BBA", "MBA", "DBA"],
  "Business Management" => ["BBA", "MBA", "DBA"],
  "International Business" => ["BBA", "MBA", "DBA"],
  "Marketing" => ["BBA", "MBA", "DBA"],
  "Finance" => ["BBA", "MBA", "DBA"],
  "Accounting" => ["BBA", "MBA", "DBA"],
  "Human Resources" => ["BBA", "MBA", "DBA"],
  "Operations Management" => ["BBA", "MBA", "DBA"],
  "Supply Chain Management" => ["BBA", "MBA", "DBA"],
  "Economics" => ["BA", "MA", "DPhil"],
  "Law" => ["LLB", "LLM", "DPhil"],
  "Medicine" => ["BSc", "MD"],
  "Dentistry" => ["BDS", "DDS"],
  "Veterinary Medicine" => ["BVetMed", "DVM"],
  "Psychology" => ["BSc", "MSc", "PsyD"],
  "Education" => ["BA", "MA", "EdD"],
  "Music" => ["BA", "MA", "DPhil"],
  "Philosophy" => ["BA", "MA", "DPhil"],
  "Politics" => ["BA", "MA", "DPhil"],
  "PPE" => ["BA", "MA", "DPhil"],
  "Architecture" => ["BArch", "MArch", "DPhil"],
  "Nursing" => ["BN", "MN", "DNP"],
  "Pharmacy" => ["MPharm", "DPharm"],
  "Drama" => ["BA", "MA", "DPhil"],
  "Fine Art" => ["BA", "MA", "DPhil"],
  "History" => ["BA", "MA", "DPhil"],
  "English Literature" => ["BA", "MA", "DPhil"],
  "Modern Languages" => ["BA", "MA", "DPhil"],
  "Geography" => ["BSc", "MSc", "DPhil"],
  "Sociology" => ["BA", "MA", "DPhil"],
  "Anthropology" => ["BA", "MA", "DPhil"],
  "Archaeology" => ["BA", "MA", "DPhil"],
  "Classics" => ["BA", "MA", "DPhil"],
  "Theology" => ["BA", "MA", "DPhil"],
  "Environmental Science" => ["BSc", "MSc", "DPhil"],
  "Materials Science" => ["BSc", "MSc", "DPhil"],
  "Robotics" => ["BEng", "MEng", "DPhil"],
  "Artificial Intelligence" => ["BSc", "MSc", "DPhil"],
  "Data Science" => ["BSc", "MSc", "DPhil"],
  "Cybersecurity" => ["BSc", "MSc", "DPhil"],
  "Network Engineering" => ["BEng", "MEng", "DPhil"],
  "Systems Engineering" => ["BEng", "MEng", "DPhil"],
  "Industrial Engineering" => ["BEng", "MEng", "DPhil"],
  "Marine Engineering" => ["BEng", "MEng", "DEng"],
  "Nuclear Engineering" => ["BEng", "MEng", "DEng"],
  "Petroleum Engineering" => ["BEng", "MEng", "DEng"],
  "Renewable Energy Engineering" => ["BEng", "MEng", "DEng"],
  "Telecommunications Engineering" => ["BEng", "MEng", "DPhil"],
  "Computer Engineering" => ["BEng", "MEng", "DPhil"],
  "Electronic Engineering" => ["BEng", "MEng", "DPhil"],
  "Mechatronics" => ["BEng", "MEng", "DPhil"],
  "Automotive Engineering" => ["BEng", "MEng", "DEng"],
  "Structural Engineering" => ["BEng", "MEng", "DEng"],
  "Geotechnical Engineering" => ["BEng", "MEng", "DEng"],
  "Transportation Engineering" => ["BEng", "MEng", "DEng"],
  "Water Resources Engineering" => ["BEng", "MEng", "DEng"],
  "Environmental Engineering" => ["BEng", "MEng", "DEng"],
  "Biochemical Engineering" => ["BEng", "MEng", "DEng"],
  "Process Engineering" => ["BEng", "MEng", "DEng"],
  "Manufacturing Engineering" => ["BEng", "MEng", "DEng"],
  "Quality Engineering" => ["BEng", "MEng", "DEng"],
  "Reliability Engineering" => ["BEng", "MEng", "DEng"],
  "Control Engineering" => ["BEng", "MEng", "DEng"],
  "Power Engineering" => ["BEng", "MEng", "DEng"],
  "Energy Engineering" => ["BEng", "MEng", "DEng"],
  "Sustainable Engineering" => ["BEng", "MEng", "DEng"],
  "Railway Engineering" => ["BEng", "MEng", "DEng"],
  "Offshore Engineering" => ["BEng", "MEng", "DEng"],
  "Mining Engineering" => ["BEng", "MEng", "DEng"],
  "Metallurgical Engineering" => ["BEng", "MEng", "DEng"],
  "Polymer Engineering" => ["BEng", "MEng", "DEng"],
  "Food Engineering" => ["BEng", "MEng", "DEng"],
  "Agricultural Engineering" => ["BEng", "MEng", "DEng"],
  "Ocean Engineering" => ["BEng", "MEng", "DEng"],
  "Earthquake Engineering" => ["BEng", "MEng", "DEng"],
  "Fire Engineering" => ["BEng", "MEng", "DEng"],
  "Acoustical Engineering" => ["BEng", "MEng", "DEng"],
  "Optical Engineering" => ["BEng", "MEng", "DEng"],
  "Thermal Engineering" => ["BEng", "MEng", "DEng"],
  "Fluid Engineering" => ["BEng", "MEng", "DEng"],
  "HVAC Engineering" => ["BEng", "MEng", "DEng"],
  "Medical Engineering" => ["BEng", "MEng", "DEng"],
  "Sports Engineering" => ["BEng", "MEng", "DEng"],
  "Human Factors Engineering" => ["BEng", "MEng", "DEng"],
  "Safety Engineering" => ["BEng", "MEng", "DEng"]
}




# Professional Certifications
professional_certs = [
  {
    title: 'AWS Certified Solutions Architect',
    prefix: 'AWS-CSA',
    description: 'Professional certification for designing distributed systems on AWS',
    education_level: 0,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Cisco Certified Network Associate',
    prefix: 'CCNA',
    description: 'Professional networking certification',
    education_level: 0,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Microsoft Certified: Azure Administrator Associate',
    prefix: 'AZ-104',
    description: 'Professional certification for managing Azure resources',
    education_level: 0,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Google Cloud Professional Cloud Architect',
    prefix: 'GCP-PCA',
    description: 'Professional certification for designing Google Cloud solutions',
    education_level: 0,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Chartered Institute of Management Accountants',
    prefix: 'CIMA',
    description: 'Professional qualification in management accounting',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Chartered Engineer',
    prefix: 'CEng',
    description: 'Professional engineering qualification',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Chartered IT Professional',
    prefix: 'CITP',
    description: 'Professional qualification in information technology',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Certified Information Systems Security Professional',
    prefix: 'CISSP',
    description: 'Professional certification in information security',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Certified Ethical Hacker',
    prefix: 'CEH',
    description: 'Professional certification in ethical hacking and penetration testing',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'CompTIA Security+',
    prefix: 'SEC+',
    description: 'Entry-level cybersecurity certification covering core security concepts',
    education_level: 0,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Certified Cloud Security Professional',
    prefix: 'CCSP',
    description: 'Professional certification in cloud security architecture and design',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Offensive Security Certified Professional',
    prefix: 'OSCP',
    description: 'Hands-on penetration testing certification',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Chartered Institute of Personnel and Development',
    prefix: 'CIPD',
    description: 'Professional qualification in human resources',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Chartered Institute of Marketing',
    prefix: 'CIM',
    description: 'Professional qualification in marketing',
    education_level: 7,
    grade_format: 4 # pass_fail
  },
  {
    title: 'Chartered Institute of Building',
    prefix: 'CIOB',
    description: 'Professional qualification in construction management',
    education_level: 7,
    grade_format: 4 # pass_fail
  }
]

# Create qualification maps for later reference
qualification_maps = {
  gcse: {},
  a_level: {},
  professional: {},
  degree: {}
}

# Create GCSE Qualifications with both grade formats
gcse_subjects.each do |subject|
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

# BTEC Subjects
btec_subjects = [
  "Applied Science",
  "Business",
  "Computing",
  "Engineering",
  "Health and Social Care",
  "Information Technology",
  "Media",
  "Performing Arts",
  "Sport",
  "Travel and Tourism",
  "Construction",
  "Creative Media Production",
  "Digital Media",
  "Electrical and Electronic Engineering",
  "Mechanical Engineering",
  "Public Services",
  "Science",
  "Art and Design",
  "Music Technology",
  "Hospitality"
]

# Create BTEC Qualifications
btec_subjects.each do |subject|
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
a_level_subjects.each do |subject|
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
professional_certs.each do |cert|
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
qualification_types.each do |prefix, details|
  subject_qualification_matches.each do |subject, valid_prefixes|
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

# Programming
InterviewQuestion.create!(
  content: "How do you approach debugging a complex issue in a program?",
  field: "Programming",
  answer: "I start by reproducing the issue and checking logs or error messages. I then isolate the code involved and use techniques like breakpoints, logging, or step-through debugging to trace the flow. I also check recent changes, dependencies, and consult documentation or teammates if needed."
)

InterviewQuestion.create!(
  content: "What is the difference between synchronous and asynchronous programming?",
  field: "Programming",
  answer: "Synchronous programming runs tasks sequentially, blocking execution until each task completes. Asynchronous programming allows multiple operations to happen without waiting for each to finish, using callbacks, promises, or async/await. It’s essential for handling I/O or network operations efficiently."
)

InterviewQuestion.create!(
  content: "How do you handle performance bottlenecks in an application?",
  field: "Programming",
  answer: "I use profiling tools to identify slow functions or database queries, then optimize those areas by simplifying code, reducing complexity, caching, or refactoring. In some cases, I also parallelize operations or move heavy tasks to background jobs."
)

# Data Structures
InterviewQuestion.create!(
  content: "Describe the differences between a stack and a queue. Provide examples of real-world scenarios where each data structure would be used.",
  field: "Data Structures",
  answer: "A stack uses LIFO (last-in, first-out), like an undo feature in a text editor. A queue uses FIFO (first-in, first-out), like tasks in a print queue. Stacks are great for recursive calls, queues for managing tasks in order."
)

InterviewQuestion.create!(
  content: "What are the advantages of using a hash table?",
  field: "Data Structures",
  answer: "Hash tables offer constant-time complexity for most insertions, deletions, and lookups, making them ideal for use cases like caches, dictionaries, or mapping user IDs to data."
)

InterviewQuestion.create!(
  content: "When would you use a linked list over an array?",
  field: "Data Structures",
  answer: "Linked lists are useful when you need frequent insertions or deletions in the middle of a collection without shifting elements. Arrays are better when you need fast indexed access and memory locality."
)

# Website Front End
InterviewQuestion.create!(
  content: "What's your process for debugging front-end issues?",
  field: "Website Front End",
  answer: "I inspect the element using browser dev tools, check the console for errors, and isolate the problem in HTML/CSS or JS. I also test cross-browser behavior and use responsive design tools to verify mobile compatibility."
)

InterviewQuestion.create!(
  content: "What’s the difference between relative and absolute positioning in CSS?",
  field: "Website Front End",
  answer: "Relative positioning offsets an element from its normal position, while absolute positioning removes it from the document flow and positions it relative to its nearest positioned ancestor."
)

InterviewQuestion.create!(
  content: "How do you improve web page load performance?",
  field: "Website Front End",
  answer: "I reduce asset sizes, use lazy loading, minify CSS/JS, compress images, defer non-critical scripts, and leverage browser caching and CDNs. Tools like Lighthouse help identify bottlenecks."
)

certificate_names = [
  'CISM (Certified Information Security Manager)',
  'OSCP (Offensive Security Certified Professional)',
  'GIAC GSEC',
  'SSCP (Systems Security Certified Practitioner)',
  'AWS Certified Developer – Associate',
  'Azure Administrator Associate',
  'Google Associate Cloud Engineer',
  'HashiCorp Certified: Terraform Associate',
  'Docker Certified Associate',
  'IBM Data Science Professional Certificate',
  'TensorFlow Developer Certificate',
  'Databricks Certified Data Engineer Associate',
  'Azure AI Engineer Associate',
  'PRINCE2 Practitioner',
  'PMI-ACP (Agile Certified Practitioner)',
  'Certified Product Manager (AIPMM)',
  'VMware Certified Professional (VCP)',
  'Citrix Certified Associate (CCA-V)',
  'Juniper Networks Certified Associate (JNCIA)',
  'Google IT Support Professional Certificate',
  'CompTIA ITF+'
]

certificate_areas = [
  'Cybersecurity, Governance, IT Management',
  'Cybersecurity, Ethical Hacking, Consulting',
  'Cybersecurity, Defense, Corporate IT',
  'Cybersecurity, IT Support, Operations',
  'Cloud Computing, Software Engineering, DevOps',
  'Cloud Infrastructure, IT Operations',
  'Cloud Engineering, DevOps, Software Development',
  'DevOps, Cloud Infrastructure, SRE',
  'DevOps, Software Engineering, Cloud',
  'Data Science, AI, Research',
  'AI, Machine Learning, Research',
  'Data Engineering, Analytics, Cloud',
  'AI, Cloud, Business Intelligence',
  'IT Projects, Government, Consulting',
  'Software Development, Product Teams, Agile Projects',
  'Product Management, Software, Marketing',
  'IT Infrastructure, Cloud, Data Centers',
  'Enterprise IT, Remote Work Infrastructure',
  'Networking, Telecommunications, Infrastructure',
  'IT Support, Help Desk, Technical Support',
  'Entry-Level IT, Education, Career Starters'
]

certificate_categories = [
  'Cybersecurity',
  'Cybersecurity',
  'Cybersecurity',
  'Cybersecurity',
  'Cloud & DevOps',
  'Cloud & DevOps',
  'Cloud & DevOps',
  'Cloud & DevOps',
  'Cloud & DevOps',
  'Data & AI',
  'Data & AI',
  'Data & AI',
  'Data & AI',
  'Project & Product Management',
  'Project & Product Management',
  'Project & Product Management',
  'Networking & Systems',
  'Networking & Systems',
  'Networking & Systems',
  'Fundamental',
  'Fundamental'
]

certificate_links = [
  'https://www.isaca.org/credentialing/cism',
  'https://www.offsec.com/courses/pen-200/',
  'https://www.giac.org/certifications/security-essentials-gsec/',
  'https://www.isc2.org/Certifications/SSCP',
  'https://aws.amazon.com/certification/certified-developer-associate/',
  'https://learn.microsoft.com/en-us/certifications/azure-administrator/',
  'https://cloud.google.com/certification/cloud-engineer',
  'https://developer.hashicorp.com/certifications/terraform-associate',
  'https://www.docker.com/certification/',
  'https://www.coursera.org/professional-certificates/ibm-data-science',
  'https://www.tensorflow.org/certificate',
  'https://www.databricks.com/learn/certification/data-engineer-associate',
  'https://learn.microsoft.com/en-us/certifications/azure-ai-engineer/',
  'https://www.axelos.com/certifications/prince2/prince2-practitioner',
  'https://www.pmi.org/certifications/agile-acp',
  'https://aipmm.com/certified-product-manager-cpm/',
  'https://www.vmware.com/education-services/certification/vcp.html',
  'https://www.citrix.com/products/citrix-certification/citrix-certified-associate-virtualization/',
  'https://www.juniper.net/us/en/training/certification/jncia-junos.html',
  'https://www.coursera.org/professional-certificates/google-it-support',
  'https://www.comptia.org/certifications/itf',
]

certificate_description = [
  'Offered by (ISC)², SSCP is a foundational security certification focused on operational IT roles. It validates a practitioner’s ability to implement, monitor, and administer IT infrastructure using security best practices, including access controls and cryptography.',
  'Validates a developer\'s ability to design and build secure and scalable applications using AWS services. It includes core AWS services, development with AWS SDKs, cloud-native architecture, and CI/CD best practices.',
  'Focused on implementing, monitoring, and maintaining Microsoft Azure solutions, including major services related to computing, storage, network, and security. Suitable for administrators managing cloud services in an enterprise.',
  'Tests the foundational skills needed to deploy applications, monitor operations, and manage enterprise solutions on Google Cloud Platform (GCP). Covers cloud infrastructure, security, and tools for operational efficiency.',
  'Assesses knowledge of infrastructure as code concepts and Terraform-specific capabilities including modules, state management, and multi-cloud configurations. Ideal for DevOps engineers and cloud administrators.',
  'Validates skills in using Docker for containerization and deploying applications in isolated environments. Covers Docker architecture, image creation, orchestration with Docker Swarm, and networking.',
  'A beginner-friendly program covering data science tools, techniques, and practices using Python. Includes modules on data visualization, machine learning, databases, and the application of data science in real-world scenarios.',
  'Recognizes developers proficient in building and training deep learning models using TensorFlow. Includes model design, data pipelines, image classification, and natural language processing using neural networks.',
  'Covers data engineering tasks using Apache Spark and Databricks platform. Topics include data ingestion, ETL processes, data transformation, and implementing data pipelines for machine learning and analytics.',
  'Designed for AI professionals who use Azure Cognitive Services, Azure Machine Learning, and knowledge mining to build, manage, and deploy AI solutions. It includes natural language processing, speech recognition, and vision capabilities.',
  'Focuses on applying the PRINCE2 project management methodology in real-world scenarios. Covers principles, themes, and processes of PRINCE2 and how to tailor them to different project environments.',
  'Recognizes expertise in agile practices, tools, and techniques across agile methodologies like Scrum, Kanban, XP, and Lean. Ideal for agile team members or managers leading agile projects.',
  'Covers the complete product lifecycle from ideation to end-of-life. Topics include market research, product planning, roadmapping, and go-to-market strategies. Suitable for professionals managing technology products.',
  'Certifies the ability to install, configure, and manage VMware vSphere environments. Skills include virtual machine deployment, storage management, and network configuration for enterprise IT systems.',
  'Demonstrates the ability to manage, maintain, monitor, and troubleshoot Citrix Virtual Apps and Desktops. Focuses on Citrix architecture, delivery controllers, and user experience optimization.',
  'Covers networking fundamentals and configuration of Juniper devices using Junos OS. Suitable for entry-level network engineers working with Juniper routing and switching platforms.',
  'A foundational certification that covers the essentials of IT support including troubleshooting, customer service, networking, operating systems, and system administration.',
  'An entry-level certification for individuals considering a career in IT. Covers basic IT concepts including hardware, software, security, networking, and troubleshooting.',
]

certificate_guide = [
  'You must pass the SSCP exam, which includes 125 questions in 3 hours. ISC² recommends at least one year of relevant experience. Prepare using official study guides, courses, or practice tests. Apply through the ISC² website.',
  'Create an AWS Certification account and register for the exam. Study topics like core AWS services, development tools, and best practices. Use AWS\'s free training resources or third-party platforms like A Cloud Guru or Udemy.',
  'Schedule the AZ-104 exam via Microsoft\'s certification portal. Study Azure services, management tools, and security practices. Use Microsoft Learn, exam-specific books, or instructor-led training for preparation.',
  'Register through the Google Cloud Certification site. Prepare using Coursera’s official prep course or Google’s free training resources. Study GCP fundamentals, deployment, monitoring, and IAM practices.',
  'Sign up for the exam on HashiCorp\'s website. Study Terraform fundamentals, modules, workflows, and cloud provider integrations. Official guides and community-driven labs are good prep resources.',
  'Register for the DCA exam via Docker\'s training site. Study Docker architecture, container management, networking, and orchestration. Use the official study guide or practice with labs and mock exams.',
  'Available via Coursera, this certificate includes multiple courses covering Python, data analysis, and machine learning. No prerequisites. Complete all course modules and pass quizzes and projects to earn the certification.',
  'Study TensorFlow fundamentals and machine learning principles using TensorFlow’s official tutorials or courses. Register for the certification exam and complete a hands-on coding test in Python using TensorFlow.',
  'Enroll via Databricks Academy and review their study guide. Practice with Apache Spark and the Databricks platform. The exam is online and proctored, with questions on data pipelines and transformations.',
  'Register for the AI-102 exam. Study Azure AI services, machine learning models, and AI integrations. Microsoft Learn and third-party courses provide structured learning paths and labs.',
  'You must first pass the PRINCE2 Foundation exam. Then register for the Practitioner exam through AXELOS or affiliated partners. Study the PRINCE2 framework, using official manuals, courses, or workshops.',
  'Apply through PMI\'s site, ensuring you meet the requirements (2,000 hours of general project experience and 1,500 hours of agile experience). Complete 21 contact hours of training and pass a 120-question exam.',
  'Register via AIPMM or partner training providers. Attend the Certified Product Manager course and pass the exam covering the product lifecycle, market analysis, and strategy planning.',
  'Choose a VCP track and complete the required training course. Create a VMware account and register for the certification exam. Experience with VMware environments is recommended.',
  'Register for the 1Y0-204 exam via Citrix\'s site. Study Citrix Virtual Apps and Desktops, installation, configuration, and management. Use Citrix official materials and training partners.',
  'Register for the JNCIA-Junos exam via Pearson VUE. Prepare by studying networking basics and Junos OS configuration using Juniper’s study guide and free learning portal.',
  'Enroll on Coursera. Complete five courses that include videos, readings, and quizzes. No prior experience required. Earn the certificate after completing all modules.',
  'Register for the exam on CompTIA\'s website. Study basic IT topics including hardware, software, security, and troubleshooting. Use the CompTIA study guide or e-learning platforms.',
]

certificate_names.each_with_index do |c, i|
  Certificate.create!(name: certificate_names[i], related_areas: certificate_areas[i], category: certificate_categories[i], external_link: certificate_links[i], description: certificate_description[i], guide: certificate_guide[i])
end


pp1 = PracticeProject.create!(name: "Smart Helpdesk Chatbot", description: "Design and build a chatbot that can handle basic IT helpdesk queries using natural language processing. Include functionality for common issues like password resets, network troubleshooting, and ticket escalation. Integrate it into a web interface or Slack.")

pp2 = PracticeProject.create!(name: "Cybersecurity Threat Assessment Dashboard", description: "Develop a dashboard that collects and visualizes cybersecurity threats from simulated or real-time data sources. Include metrics such as threat type, severity, and response time. Add alerting mechanisms for high-priority threats.")

pp3 = PracticeProject.create!(name: "IT Service Improvement Proposal", description: "Conduct an analysis of an existing IT support process (e.g., ticket management or hardware provisioning). Identify inefficiencies, gather stakeholder feedback, and present a proposal to enhance service delivery. Include a change management plan.")

PracticeProjectSfiaSkill.create!([
  {practice_project_id: pp1.id, sfia_skill: SfiaSkill.where(acronym: "SINT").first},
  {practice_project_id: pp1.id, sfia_skill: SfiaSkill.where(acronym: "DBDS").first},
  {practice_project_id: pp1.id, sfia_skill: SfiaSkill.where(acronym: "ARCH").first},
  {practice_project_id: pp1.id, sfia_skill: SfiaSkill.where(acronym: "TECH").first},
  {practice_project_id: pp2.id, sfia_skill: SfiaSkill.where(acronym: "SCTY").first},
  {practice_project_id: pp2.id, sfia_skill: SfiaSkill.where(acronym: "METL").first},
  {practice_project_id: pp2.id, sfia_skill: SfiaSkill.where(acronym: "RSCH").first},
  {practice_project_id: pp2.id, sfia_skill: SfiaSkill.where(acronym: "VISL").first},
  {practice_project_id: pp3.id, sfia_skill: SfiaSkill.where(acronym: "CIPM").first},
  {practice_project_id: pp3.id, sfia_skill: SfiaSkill.where(acronym: "ASUP").first},
  {practice_project_id: pp3.id, sfia_skill: SfiaSkill.where(acronym: "PBMG").first},
  {practice_project_id: pp3.id, sfia_skill: SfiaSkill.where(acronym: "RLMT").first},
])

CareerHopDistanceService.new.recalculate_all

puts "DB Seeded!"
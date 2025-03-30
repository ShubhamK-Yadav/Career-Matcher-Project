# == Schema Information
#
# Table name: sfia_skills
#
#  id          :bigint           not null, primary key
#  acronym     :string
#  description :text
#  link        :string
#  title       :string
#
# Indexes
#
#  index_sfia_skills_on_acronym  (acronym)
#  index_sfia_skills_on_title    (title)
#
FactoryBot.define do
  factory :sfia_skill do
    sequence(:title) { |n| "SFIA Skill #{n}" }
    sequence(:acronym) { |n| "SK#{n}" }
    description { "Description for SFIA skill" }
    link { "https://sfia-online.org/skills/example" }
  end

  # Programming/Development Skills
  factory :programming_skill, class: 'SfiaSkill' do
    title { "Programming/Software Development" }
    acronym { "PROG" }
    description { "Developing software components to deliver value to stakeholders." }
    link { "https://sfia-online.org/en/sfia-9/skills/programming-software-development" }
  end

  factory :testing_skill, class: 'SfiaSkill' do
    title { "Functional Testing" }
    acronym { "TEST" }
    description { "Assessing specified or unspecified functional requirements and characteristics of products, systems and services through investigation and testing." }
    link { "https://sfia-online.org/en/sfia-9/skills/functional-testing" }
  end

  # Data Skills
  factory :data_analysis_skill, class: 'SfiaSkill' do
    title { "Data Analytics" }
    acronym { "DAAN" }
    description { "Enabling data-driven decision making by extracting, analysing and communicating insights from structured and unstructured data." }
    link { "https://sfia-online.org/en/sfia-9/skills/data-analytics" }
  end

  factory :data_science_skill, class: 'SfiaSkill' do
    title { "Data Science" }
    acronym { "DATS" }
    description { "Applying mathematics, statistics, data mining and predictive modelling techniques to gain insights, predict behaviours and generate value from data." }
    link { "https://sfia-online.org/en/sfia-9/skills/data-science" }
  end

  factory :data_engineering_skill, class: 'SfiaSkill' do
    title { "Data Engineering" }
    acronym { "DENG" }
    description { "Designing, building, operationalising, securing and monitoring data pipelines, stores and real-time processing systems for scalable and reliable data management." }
    link { "https://sfia-online.org/en/sfia-9/skills/data-engineering" }
  end

  factory :data_visualization_skill, class: 'SfiaSkill' do
    title { "Data Visualisation" }
    acronym { "VISL" }
    description { "Facilitating understanding of data by displaying concepts, ideas and facts using graphical representations." }
    link { "https://sfia-online.org/en/sfia-9/skills/data-visualisation" }
  end

  # Security Skills
  factory :information_security_skill, class: 'SfiaSkill' do
    title { "Information Security" }
    acronym { "SCTY" }
    description { "Defining and operating a framework of security controls and security management strategies." }
    link { "https://sfia-online.org/en/sfia-9/skills/information-security" }
  end

  factory :cybercrime_investigation_skill, class: 'SfiaSkill' do
    title { "Cybercrime Investigation" }
    acronym { "CRIM" }
    description { "Investigates cybercrimes, collects evidence, determines incident impacts and collaborates with legal teams to protect digital assets." }
    link { "https://sfia-online.org/en/sfia-9/skills/cybercrime-investigation" }
  end

  factory :digital_forensics_skill, class: 'SfiaSkill' do
    title { "Digital Forensics" }
    acronym { "DGFS" }
    description { "Recovering and investigating material found in digital devices." }
    link { "https://sfia-online.org/en/sfia-9/skills/digital-forensics" }
  end

  # Project Management Skills
  factory :project_management_skill, class: 'SfiaSkill' do
    title { "Project Management" }
    acronym { "PRMG" }
    description { "Delivering agreed project outcomes by aligning appropriate management techniques, collaboration, leadership and governance to specific project and organisational contexts." }
    link { "https://sfia-online.org/en/sfia-9/skills/project-management" }
  end

  # Architecture Skills
  factory :solution_architecture_skill, class: 'SfiaSkill' do
    title { "Solution Architecture" }
    acronym { "ARCH" }
    description { "Developing and communicating a multi-dimensional solution architecture to deliver agreed business outcomes." }
    link { "https://sfia-online.org/en/sfia-9/skills/solution-architecture" }
  end

  # Research Skills
  factory :formal_research_skill, class: 'SfiaSkill' do
    title { "Formal Research" }
    acronym { "RSCH" }
    description { "Systematically creating new knowledge by data gathering, innovation, experimentation, evaluation and dissemination." }
    link { "https://sfia-online.org/en/sfia-9/skills/formal-research" }
  end
end
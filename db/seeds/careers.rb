# frozen_string_literal: true

def career_types_data
  [
    { title: 'Recruiter', description: 'A recruiter is responsible for finding, attracting, and hiring talent for an organisation' },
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
  ]
end

def career_categories_data
  {
    "Apprentice" => {
      level: 1,
      minimum_salary: 15000,
      maximum_salary: 25000,
      prelim: "Entry-level through an apprenticeship program, learning on the job and primarily focusing on training program moving up the ranks."
    },
    "Junior" => {
      level: 2,
      minimum_salary: 20000,
      maximum_salary: 30_000,
      prelim: "A junior role with some expected experience in the field, but is still supported by team and colleagues for on the job learning."
    },
    "Mid-Level" => {
      level: 3,
      minimum_salary: 30_000,
      maximum_salary: 40_000,
      prelim: "A mid-level role where one is expected to have enough knowledge to perform independently but is not making major decisions."
    },
    "Senior" => {
      level: 4,
      minimum_salary: 40_000,
      maximum_salary: 60_000,
      prelim: "A senior role where an individual's expertise is trusted to make larger scale decisions and plans for the organisation."
    },
    "Lead" => {
      level: 5,
      minimum_salary: 50000,
      maximum_salary: 90000,
      prelim: "A lead role where one is managing a team of people who fit the following specification."
    },
    "Managing" => {
      level: 6,
      minimum_salary: 60000,
      maximum_salary: 100000,
      prelim: "This is a departmental role making decisions for potentially multiple teams and projects focusing on the following specialities of being."
    }
  }
end

def adjacent_careers_data
  { 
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
end

def industry_career_maps_data
  {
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
end 
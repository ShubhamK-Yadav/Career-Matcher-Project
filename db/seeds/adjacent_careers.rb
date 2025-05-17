# frozen_string_literal: true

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
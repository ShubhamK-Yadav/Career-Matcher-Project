# frozen_string_literal: true

def gcse_subjects_data
  [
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
end

def a_level_subjects_data
  gcse_subjects_data + [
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
end

def btec_subjects_data
  [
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
end

def qualification_types_data
  {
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
end

def subject_qualification_matches_data
  {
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
end

def subject_career_mapping_data
  {
    # GCSE Subjects
    "English Language" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "English Literature" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Mathematics" => [
      ["Software Engineer", true],
      ["Data Scientist", true],
      ["Data Analyst", true],
      ["Data Engineer", true],
      ["Business Analyst", false],
      ["Project Manager", false]
    ],
    "Biology" => [
      ["Research Scientist", true],
      ["Data Scientist", false],
      ["Data Analyst", false]
    ],
    "Chemistry" => [
      ["Research Scientist", true],
      ["Data Scientist", false],
      ["Data Analyst", false]
    ],
    "Physics" => [
      ["Research Scientist", true],
      ["Data Scientist", false],
      ["Data Analyst", false],
      ["Software Engineer", false]
    ],
    "Computer Science" => [
      ["Software Engineer", true],
      ["Data Scientist", false],
      ["Data Engineer", true],
      ["Data Analyst", false],
      ["Cybersecurity Engineer", true],
      ["DevOps Engineer", true],
      ["Network Engineer", true],
      ["Systems Architect", true],
      ["Computer Forensic Analyst", true],
      ["Site Reliability Engineer", true]
    ],
    "Design and Technology" => [
      ["Mechanical Engineer", true],
      ["Electrical and Electronics Engineer", true],
      ["Civil Engineer", true],
      ["Systems Architect", false]
    ],
    "Geography" => [
      ["Data Analyst", false],
      ["Business Analyst", false],
      ["Business Consultant", false]
    ],
    "History" => [
      ["Data Analyst", false],
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "French" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "German" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Spanish" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Business Studies" => [
      ["Business Analyst", true],
      ["Business Consultant", true],
      ["Project Manager", true]
    ],
    "Economics" => [
      ["Business Analyst", true],
      ["Business Consultant", true],
      ["Data Analyst", true],
      ["Project Manager", false]
    ],
    "Psychology" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Data Analyst", false],
      ["Research Scientist", true]
    ],
    "Sociology" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Data Analyst", false],
      ["Research Scientist", true]
    ],
    "Religious Studies" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],

    # A-Level Subjects (additional to GCSE)
    "Further Mathematics" => [
      ["Software Engineer", true],
      ["Data Scientist", true],
      ["Data Analyst", true],
      ["Data Engineer", true],
      ["Business Analyst", false],
      ["Project Manager", false]
    ],
    "Politics" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Law" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Philosophy" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Classical Civilisation" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Drama and Theatre" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Media Studies" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Film Studies" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Accounting" => [
      ["Business Analyst", true],
      ["Business Consultant", true],
      ["Project Manager", false]
    ],
    "Environmental Science" => [
      ["Data Analyst", false],
      ["Business Analyst", false],
      ["Research Scientist", true]
    ],

    # BTEC Subjects
    "Applied Science" => [
      ["Research Scientist", true],
      ["Data Scientist", false],
      ["Data Analyst", false]
    ],
    "Business" => [
      ["Business Analyst", true],
      ["Business Consultant", true],
      ["Project Manager", true]
    ],
    "Computing" => [
      ["Software Engineer", true],
      ["Data Scientist", false],
      ["Data Engineer", true],
      ["Data Analyst", false],
      ["Cybersecurity Engineer", true],
      ["DevOps Engineer", true],
      ["Network Engineer", true],
      ["Systems Architect", true],
      ["Computer Forensic Analyst", true],
      ["Site Reliability Engineer", true]
    ],
    "Engineering" => [
      ["Mechanical Engineer", true],
      ["Electrical and Electronics Engineer", true],
      ["Civil Engineer", true],
      ["Systems Architect", false],
      ["Network Engineer", false],
      ["DevOps Engineer", false]
    ],
    "Health and Social Care" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Information Technology" => [
      ["Software Engineer", true],
      ["Data Engineer", true],
      ["Data Analyst", false],
      ["Cybersecurity Engineer", true],
      ["DevOps Engineer", true],
      ["Network Engineer", true],
      ["Systems Architect", true],
      ["Computer Forensic Analyst", true],
      ["Site Reliability Engineer", true]
    ],
    "Media" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Performing Arts" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Construction" => [
      ["Civil Engineer", true],
      ["Mechanical Engineer", false],
      ["Electrical and Electronics Engineer", false],
      ["Systems Architect", false]
    ],
    "Creative Media Production" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Digital Media" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Electrical and Electronic Engineering" => [
      ["Electrical and Electronics Engineer", true],
      ["Network Engineer", true],
      ["Systems Architect", false],
      ["DevOps Engineer", false]
    ],
    "Mechanical Engineering" => [
      ["Mechanical Engineer", true],
      ["Systems Architect", false],
      ["DevOps Engineer", false]
    ],
    "Public Services" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Science" => [
      ["Research Scientist", true],
      ["Data Scientist", false],
      ["Data Analyst", false]
    ],
    "Music Technology" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ],
    "Hospitality" => [
      ["Business Analyst", false],
      ["Business Consultant", false],
      ["Project Manager", false]
    ]
  }
end

def professional_certs_data
  [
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
end
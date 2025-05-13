# frozen_string_literal: true

def certificates_data
  [
    {
      name: 'CISM (Certified Information Security Manager)',
      related_areas: 'Cybersecurity, Governance, IT Management',
      category: 'Cybersecurity',
      external_link: 'https://www.isaca.org/credentialing/cism',
      description: 'Offered by (ISC)², SSCP is a foundational security certification focused on operational IT roles. It validates a practitioner\'s ability to implement, monitor, and administer IT infrastructure using security best practices, including access controls and cryptography.',
      guide: 'You must pass the SSCP exam, which includes 125 questions in 3 hours. ISC² recommends at least one year of relevant experience. Prepare using official study guides, courses, or practice tests. Apply through the ISC² website.'
    },
    {
      name: 'OSCP (Offensive Security Certified Professional)',
      related_areas: 'Cybersecurity, Ethical Hacking, Consulting',
      category: 'Cybersecurity',
      external_link: 'https://www.offsec.com/courses/pen-200/',
      description: 'Validates a developer\'s ability to design and build secure and scalable applications using AWS services. It includes core AWS services, development with AWS SDKs, cloud-native architecture, and CI/CD best practices.',
      guide: 'Create an AWS Certification account and register for the exam. Study topics like core AWS services, development tools, and best practices. Use AWS\'s free training resources or third-party platforms like A Cloud Guru or Udemy.'
    },
    {
      name: 'GIAC GSEC',
      related_areas: 'Cybersecurity, Defense, Corporate IT',
      category: 'Cybersecurity',
      external_link: 'https://www.giac.org/certifications/security-essentials-gsec/',
      description: 'Focused on implementing, monitoring, and maintaining Microsoft Azure solutions, including major services related to computing, storage, network, and security. Suitable for administrators managing cloud services in an enterprise.',
      guide: 'Schedule the AZ-104 exam via Microsoft\'s certification portal. Study Azure services, management tools, and security practices. Use Microsoft Learn, exam-specific books, or instructor-led training for preparation.'
    },
    {
      name: 'SSCP (Systems Security Certified Practitioner)',
      related_areas: 'Cybersecurity, IT Support, Operations',
      category: 'Cybersecurity',
      external_link: 'https://www.isc2.org/Certifications/SSCP',
      description: 'Tests the foundational skills needed to deploy applications, monitor operations, and manage enterprise solutions on Google Cloud Platform (GCP). Covers cloud infrastructure, security, and tools for operational efficiency.',
      guide: 'Register through the Google Cloud Certification site. Prepare using Coursera\'s official prep course or Google\'s free training resources. Study GCP fundamentals, deployment, monitoring, and IAM practices.'
    },
    {
      name: 'AWS Certified Developer – Associate',
      related_areas: 'Cloud Computing, Software Engineering, DevOps',
      category: 'Cloud & DevOps',
      external_link: 'https://aws.amazon.com/certification/certified-developer-associate/',
      description: 'Assesses knowledge of infrastructure as code concepts and Terraform-specific capabilities including modules, state management, and multi-cloud configurations. Ideal for DevOps engineers and cloud administrators.',
      guide: 'Sign up for the exam on HashiCorp\'s website. Study Terraform fundamentals, modules, workflows, and cloud provider integrations. Official guides and community-driven labs are good prep resources.'
    },
    {
      name: 'Azure Administrator Associate',
      related_areas: 'Cloud Infrastructure, IT Operations',
      category: 'Cloud & DevOps',
      external_link: 'https://learn.microsoft.com/en-us/certifications/azure-administrator/',
      description: 'Validates skills in using Docker for containerization and deploying applications in isolated environments. Covers Docker architecture, image creation, orchestration with Docker Swarm, and networking.',
      guide: 'Register for the DCA exam via Docker\'s training site. Study Docker architecture, container management, networking, and orchestration. Use the official study guide or practice with labs and mock exams.'
    },
    {
      name: 'Google Associate Cloud Engineer',
      related_areas: 'Cloud Engineering, DevOps, Software Development',
      category: 'Cloud & DevOps',
      external_link: 'https://cloud.google.com/certification/cloud-engineer',
      description: 'A beginner-friendly program covering data science tools, techniques, and practices using Python. Includes modules on data visualization, machine learning, databases, and the application of data science in real-world scenarios.',
      guide: 'Available via Coursera, this certificate includes multiple courses covering Python, data analysis, and machine learning. No prerequisites. Complete all course modules and pass quizzes and projects to earn the certification.'
    },
    {
      name: 'HashiCorp Certified: Terraform Associate',
      related_areas: 'DevOps, Cloud Infrastructure, SRE',
      category: 'Cloud & DevOps',
      external_link: 'https://developer.hashicorp.com/certifications/terraform-associate',
      description: 'Recognizes developers proficient in building and training deep learning models using TensorFlow. Includes model design, data pipelines, image classification, and natural language processing using neural networks.',
      guide: 'Study TensorFlow fundamentals and machine learning principles using TensorFlow\'s official tutorials or courses. Register for the certification exam and complete a hands-on coding test in Python using TensorFlow.'
    },
    {
      name: 'Docker Certified Associate',
      related_areas: 'DevOps, Software Engineering, Cloud',
      category: 'Cloud & DevOps',
      external_link: 'https://www.docker.com/certification/',
      description: 'Covers data engineering tasks using Apache Spark and Databricks platform. Topics include data ingestion, ETL processes, data transformation, and implementing data pipelines for machine learning and analytics.',
      guide: 'Enroll via Databricks Academy and review their study guide. Practice with Apache Spark and the Databricks platform. The exam is online and proctored, with questions on data pipelines and transformations.'
    },
    {
      name: 'IBM Data Science Professional Certificate',
      related_areas: 'Data Science, AI, Research',
      category: 'Data & AI',
      external_link: 'https://www.coursera.org/professional-certificates/ibm-data-science',
      description: 'Designed for AI professionals who use Azure Cognitive Services, Azure Machine Learning, and knowledge mining to build, manage, and deploy AI solutions. It includes natural language processing, speech recognition, and vision capabilities.',
      guide: 'Register for the AI-102 exam. Study Azure AI services, machine learning models, and AI integrations. Microsoft Learn and third-party courses provide structured learning paths and labs.'
    },
    {
      name: 'TensorFlow Developer Certificate',
      related_areas: 'AI, Machine Learning, Research',
      category: 'Data & AI',
      external_link: 'https://www.tensorflow.org/certificate',
      description: 'Focuses on applying the PRINCE2 project management methodology in real-world scenarios. Covers principles, themes, and processes of PRINCE2 and how to tailor them to different project environments.',
      guide: 'You must first pass the PRINCE2 Foundation exam. Then register for the Practitioner exam through AXELOS or affiliated partners. Study the PRINCE2 framework, using official manuals, courses, or workshops.'
    },
    {
      name: 'Databricks Certified Data Engineer Associate',
      related_areas: 'Data Engineering, Analytics, Cloud',
      category: 'Data & AI',
      external_link: 'https://www.databricks.com/learn/certification/data-engineer-associate',
      description: 'Recognizes expertise in agile practices, tools, and techniques across agile methodologies like Scrum, Kanban, XP, and Lean. Ideal for agile team members or managers leading agile projects.',
      guide: 'Apply through PMI\'s site, ensuring you meet the requirements (2,000 hours of general project experience and 1,500 hours of agile experience). Complete 21 contact hours of training and pass a 120-question exam.'
    },
    {
      name: 'Azure AI Engineer Associate',
      related_areas: 'AI, Cloud, Business Intelligence',
      category: 'Data & AI',
      external_link: 'https://learn.microsoft.com/en-us/certifications/azure-ai-engineer/',
      description: 'Covers the complete product lifecycle from ideation to end-of-life. Topics include market research, product planning, roadmapping, and go-to-market strategies. Suitable for professionals managing technology products.',
      guide: 'Register via AIPMM or partner training providers. Attend the Certified Product Manager course and pass the exam covering the product lifecycle, market analysis, and strategy planning.'
    },
    {
      name: 'PRINCE2 Practitioner',
      related_areas: 'IT Projects, Government, Consulting',
      category: 'Project & Product Management',
      external_link: 'https://www.axelos.com/certifications/prince2/prince2-practitioner',
      description: 'Certifies the ability to install, configure, and manage VMware vSphere environments. Skills include virtual machine deployment, storage management, and network configuration for enterprise IT systems.',
      guide: 'Choose a VCP track and complete the required training course. Create a VMware account and register for the certification exam. Experience with VMware environments is recommended.'
    },
    {
      name: 'PMI-ACP (Agile Certified Practitioner)',
      related_areas: 'Software Development, Product Teams, Agile Projects',
      category: 'Project & Product Management',
      external_link: 'https://www.pmi.org/certifications/agile-acp',
      description: 'Demonstrates the ability to manage, maintain, monitor, and troubleshoot Citrix Virtual Apps and Desktops. Focuses on Citrix architecture, delivery controllers, and user experience optimization.',
      guide: 'Register for the 1Y0-204 exam via Citrix\'s site. Study Citrix Virtual Apps and Desktops, installation, configuration, and management. Use Citrix official materials and training partners.'
    },
    {
      name: 'Certified Product Manager (AIPMM)',
      related_areas: 'Product Management, Software, Marketing',
      category: 'Project & Product Management',
      external_link: 'https://aipmm.com/certified-product-manager-cpm/',
      description: 'Covers networking fundamentals and configuration of Juniper devices using Junos OS. Suitable for entry-level network engineers working with Juniper routing and switching platforms.',
      guide: 'Register for the JNCIA-Junos exam via Pearson VUE. Prepare by studying networking basics and Junos OS configuration using Juniper\'s study guide and free learning portal.'
    },
    {
      name: 'VMware Certified Professional (VCP)',
      related_areas: 'IT Infrastructure, Cloud, Data Centers',
      category: 'Networking & Systems',
      external_link: 'https://www.vmware.com/education-services/certification/vcp.html',
      description: 'A foundational certification that covers the essentials of IT support including troubleshooting, customer service, networking, operating systems, and system administration.',
      guide: 'Enroll on Coursera. Complete five courses that include videos, readings, and quizzes. No prior experience required. Earn the certificate after completing all modules.'
    },
    {
      name: 'Citrix Certified Associate (CCA-V)',
      related_areas: 'Enterprise IT, Remote Work Infrastructure',
      category: 'Networking & Systems',
      external_link: 'https://www.citrix.com/products/citrix-certification/citrix-certified-associate-virtualization/',
      description: 'An entry-level certification for individuals considering a career in IT. Covers basic IT concepts including hardware, software, security, networking, and troubleshooting.',
      guide: 'Register for the exam on CompTIA\'s website. Study basic IT topics including hardware, software, security, and troubleshooting. Use the CompTIA study guide or e-learning platforms.'
    },
    {
      name: 'Juniper Networks Certified Associate (JNCIA)',
      related_areas: 'Networking, Telecommunications, Infrastructure',
      category: 'Networking & Systems',
      external_link: 'https://www.juniper.net/us/en/training/certification/jncia-junos.html',
      description: 'A foundational certification that covers the essentials of IT support including troubleshooting, customer service, networking, operating systems, and system administration.',
      guide: 'Enroll on Coursera. Complete five courses that include videos, readings, and quizzes. No prior experience required. Earn the certificate after completing all modules.'
    },
    {
      name: 'Google IT Support Professional Certificate',
      related_areas: 'IT Support, Help Desk, Technical Support',
      category: 'Fundamental',
      external_link: 'https://www.coursera.org/professional-certificates/google-it-support',
      description: 'An entry-level certification for individuals considering a career in IT. Covers basic IT concepts including hardware, software, security, networking, and troubleshooting.',
      guide: 'Register for the exam on CompTIA\'s website. Study basic IT topics including hardware, software, security, and troubleshooting. Use the CompTIA study guide or e-learning platforms.'
    },
    {
      name: 'CompTIA ITF+',
      related_areas: 'Entry-Level IT, Education, Career Starters',
      category: 'Fundamental',
      external_link: 'https://www.comptia.org/certifications/itf',
      description: 'An entry-level certification for individuals considering a career in IT. Covers basic IT concepts including hardware, software, security, networking, and troubleshooting.',
      guide: 'Register for the exam on CompTIA\'s website. Study basic IT topics including hardware, software, security, and troubleshooting. Use the CompTIA study guide or e-learning platforms.'
    }
  ]
end 
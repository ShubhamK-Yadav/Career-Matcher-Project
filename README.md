# COM4525: Genesys Team 1

A landing page to capture customer information for our project CareerTree!

## App Info

### Getting Started

We are using ruby version `v3.3.4` and bundler version `v2.5.17` and postgres version `v14.13`

Clone the project, then:

* `cp config/database-sample.yml config/database.yml` and change credentials as appropriate.
* Please note that for the following to work you MUST be connected to the Sheffield VPN, when running locally.
* `bundle install`
* `yarn install`
* `rails db:create`
* `rails db:migrate`
* `rails db:seed`
* `bin/shakapacker-dev-server` for live reloading in one terminal.
* `bundle exec rails s` to start the server in another terminal.

If you experience a 'connection to server' error in the above steps, start a postgresql server using:
* `sudo service postgresql start`

## Users

There are three users which are seeded

Email: `owner@sheffield.ac.uk`     Role: Product Owner  
Email: `reporter@sheffield.ac.uk`  Role: Reporter  
Email: `normal@sheffield.ac.uk`    Role: Normal User

They all use the same password of `GenesysPassword1234`

### Setting User Role

After logging in when deploying locally, you may notice that you are only signed in as a guest or student.
To change your role, do

* `rails console`
* `User.all`
  Find your user, and note the user's 'id' value.
  The role numbers for each role are:
  0 - normal user,  1 - reporter,  2 - product owner
  To set the user to one of the above roles, in the rails console do:
* `User.find({id}).update(:role => {role number}])`
  e.g., User.find(1).update(:role => 2).
  After setting your role, refresh the website and you should have the correct level of access.

### URLs

If hosting locally, go to `http://localhost:3000/`  
If deployed to demo site team 1 go to `team01.demo1.genesys.shefcompsci.org.uk`

### Testing

Instructions:

* Run our tests with `bundle exec rspec`

### Linting

Instructions:

* Run our tests with `bundle exec rubocop`

### Deployment

Using the `epi-deploy` gem...

* `bundle exec epi_deploy release -d demo`
  Please note that this may require access to our team's GitLab repository and also being on the University's VPN.

### Code Styling standards

Our code has been styled according to general JavaScript, Ruby and HAML standards using rubocop style guide.
We have also used gem rubocop to to analyse our code styling.
Tests should be at >x% coverage or it should fail

### CI

Within the CI pipeline we run all the tests and linting.
We also run auditing for Bundler/Yarn packages.
We also use Brakeman gem for any vulnerabilities.


## Authors

[Ariful Haque](ahaque3@sheffield.ac.uk)  
[Dilichukwu Okoli](dokoli1@sheffield.ac.uk)  
[Muhammad Shahzeb Mian](msamian1@sheffield.ac.uk)  
[Zhelin Wang](zwang360@sheffield.ac.uk)  
[Shubham K Yadav](skyadav1@sheffield.ac.uk)  
[Sebastian A Southwell](sasouthwell1@sheffield.ac.uk)
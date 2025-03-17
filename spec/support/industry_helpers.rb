# spec/support/industry_helpers.rb

module IndustryHelpers
    def visit_industry_page
      visit '/'
      within '.navbar', text: 'Industries' do
        click_on 'Industries'
      end
    end
  
    def search_industry_by_name(name)
      visit_industry_page
      fill_in 'Name', with: name
      click_on 'Search'
    end
  
    def create_new_industry(name)
      visit_industry_page
      click_on 'New Industry'
      fill_in 'Name', with: name
      click_on 'Save'
    end
  
    def test_xss_in_search(script)
      visit_industry_page
      expected_current_host = current_host
      fill_in 'Name', with: "<h1>MyContent</h1><script>#{script}</script>"
      click_on 'Search'
      expect(current_host).to eq expected_current_host
    end
  end
  
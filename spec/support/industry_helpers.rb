# frozen_string_literal: true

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
    click_on 'Create Industry'
  end

  def test_xss_in_search(script)
    visit_industry_page
    expected_current_host = current_host
    fill_in 'Name', with: "<h1>MyContent</h1><script>#{script}</script>"
    click_on 'Search'
    expect(current_host).to eq expected_current_host
  end

  # Returns a hash of sorted [career_a_id, career_b_id] => hop_distance for all unique pairs in the given careers array
  # def hop_distances_for_careers(careers)
  #   distances = {}
  #   careers.each do |career_a|
  #     careers.each do |career_b|
  #       next if career_a == career_b
  #       distance = CareerHopDistance.find_by(
  #         '(career_a_id = ? AND career_b_id = ?) OR (career_a_id = ? AND career_b_id = ?)',
  #         career_a.id, career_b.id, career_b.id, career_a.id
  #       )&.hop_distance
  #       distances[[career_a.id, career_b.id].sort] = distance if distance
  #     end
  #   end
  #   distances
  # end
end

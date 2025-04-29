class CareerGraphService
  def initialize(careers)
    @careers = careers
  end

  def generate_graph
    nodes = []
    edges = []

    # sfia_skills = SfiaSkill.all.includes(:careers)
    # sfia_skills.each do |sfia_skill|
    #   nodes << { id: "sfia_skill_#{sfia_skill.id}", label: sfia_skill.title,
    #              x: rand(-5.0..5.0), y: rand(-5.0..5.0),
    #              size: 10,
    #              color: 'red',
    #              sfia_skill_id: sfia_skill.id }

    #   sfia_skill.careers.each do |career|
    #     edges << { id: "edge_#{sfia_skill.id}_#{career.id}", source: "sfia_skill_#{sfia_skill.id}",
    #                target: "career_#{career.id}", label: 'Skill' }
    #   end
    # end

    @careers.each do |career|
      nodes << { id: "career_#{career.id}", label: career.name,
                 x: rand(-5.0..5.0), y: rand(-5.0..5.0),
                 size: 10,
                 color: 'red',
                 career_id: career.id }

      career.successors.each do |successor|
        edges << { id: "edge_#{career.id}_#{successor.id}", source: "career_#{career.id}",
                   target: "career_#{successor.id}", label: 'Successor' }
      end

      # career.adjacent_careers.each do |adjacent|
      #   edges << { id: "edge_#{career.id}_#{adjacent.id}", source: "career_#{career.id}",
      #              target: "career_#{adjacent.id}", label: 'Adjacent' }
      # end
    end

    @graph_data = {
      nodes: nodes,
      edges: edges
    }

    @graph_data
  end
end

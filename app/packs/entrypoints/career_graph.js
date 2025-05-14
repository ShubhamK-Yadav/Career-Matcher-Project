"use strict";

import { 
  select, 
  zoom, 
  zoomTransform, 
  forceSimulation, 
  forceLink, 
  forceManyBody, 
  forceCenter, 
  forceX, 
  forceY, 
  forceCollide,
  drag
} from "d3";


const generateBadge = (className, text) => {
  return `<span class="badge ${className}">${text}</span>`;
};

const generateAlert = (className, message) => {
  return `<div class="alert ${className} py-2 small">${message}</div>`;
};

document.addEventListener("DOMContentLoaded", () => {

  // Loads graph data and parses career info
  const graphElement = document.getElementById("career-graph");

  if (!graphElement) return console.error("Graph element not found");

  const graphData = JSON.parse(graphElement.dataset.chartData || "null");
  if (!graphData) return console.error("Graph data not found");

  const userCareerIdNum = parseInt(graphElement.dataset.userCareerId);
  const userCareerNodeId = `career_${userCareerIdNum}`;
  const careerGoalIdNum = parseInt(graphElement.dataset.careerGoalId);
  const careerGoalNodeId = careerGoalIdNum ? `career_${careerGoalIdNum}` : null;
  const maxHopDistance = parseInt(graphElement.dataset.maxHops) || 3;
  
  // Track last selected node
  let lastSelectedNode = null;

  // Set main-content ID based on conditions
  const setMainContentId = () => {
    const svg = document.getElementById('career-graph-svg');
    if (!svg) return;

    // Remove any existing main-content ID
    const existingMainContent = document.getElementById('main-content');
    if (existingMainContent) {
      existingMainContent.removeAttribute('id');
    }

    if (userCareerIdNum) {
      // If user career is set, put ID on the user career node
      const userNode = document.getElementById(`career-node-${userCareerIdNum}`);
      if (userNode) {
        userNode.id = 'main-content';
      }
    } else if (careerGoalIdNum) {
      // If no user career but goal is set, put ID on the goal node
      const goalNode = document.getElementById(`career-node-${careerGoalIdNum}`);
      if (goalNode) {
        goalNode.id = 'main-content';
      }
    } else {
      // If neither is set, put ID on the SVG
      svg.id = 'main-content';
    }
  };

  // Parse user skills and qualifications data
  const userSkills = JSON.parse(graphElement.dataset.userSkills || "[]");
  const userQualifications = JSON.parse(graphElement.dataset.userQualifications || "[]");
  
  console.log("User Skills:", userSkills);
  console.log("User Qualifications:", userQualifications);
  console.log("Career Goal ID:", careerGoalIdNum);

  // Initialize career info panel in a hidden state
  const initializeInfoPanel = () => {
    const careerInfoPanel = document.getElementById('career-info-panel');
    if (!careerInfoPanel) return;
    
    // Clear any existing classes that might interfere
    careerInfoPanel.classList.remove('active');
    
    // Set initial position based on screen size
    if (window.innerWidth >= 768) {
      careerInfoPanel.classList.remove('mobile');
      careerInfoPanel.classList.add('desktop');
    } else {
      careerInfoPanel.classList.remove('desktop');
      careerInfoPanel.classList.add('mobile');
    }
    
    // Make default message visible, career content hidden
    const defaultMessage = careerInfoPanel.querySelector('.default-message');
    const careerContent = careerInfoPanel.querySelector('.career-content');
    
    if (defaultMessage) defaultMessage.classList.remove('d-none');
    if (careerContent) careerContent.classList.add('d-none');
    
    // Handle window resize
    window.addEventListener('resize', () => {
      const isActive = careerInfoPanel.classList.contains('active');
      
      if (window.innerWidth >= 768) {
        careerInfoPanel.classList.remove('mobile');
        careerInfoPanel.classList.add('desktop');
      } else {
        careerInfoPanel.classList.remove('desktop');
        careerInfoPanel.classList.add('mobile');
      }
    });
    
    // Add close button event listener
    const closeButton = careerInfoPanel.querySelector('.btn-close');
    if (closeButton) {
      closeButton.addEventListener('click', (event) => {
        event.preventDefault();
        event.stopPropagation();
        updateCareerInfo(null);
      });
    }
  };
  
  // Call initialization
  initializeInfoPanel();

    const width = graphElement.clientWidth;
    const height = graphElement.clientHeight;
  const centerX = width / 2;
  const centerY = height / 2;
  const baseRadius = Math.min(width, height) * 0.3;
  const baseSize = Math.min(width, height) / 2;
  const nodeRadius = baseSize * 0.5;
  const fontSize = baseSize * 0.08;

  const getHopDistance = d => {
    const hop = d.hop_distance === -1 ? maxHopDistance + 1 : (d.hop_distance || 6);
    console.log(`Node ${d.name}: hop_distance = ${hop}`);
    return hop;
  };

  const calculateSizeMultiplier = hop => {
    // If hop is maxHopDistance + 1 (no connection), return minimum size
    if (hop === maxHopDistance + 1) return 0.3;
    // For managing roles (furthest away), use minimum size
    if (hop === maxHopDistance) return 0.3;
    // For other roles, calculate size based on hop distance - closer nodes are larger
    // Use a steeper decay curve to make size differences more pronounced
    const size = Math.max(1.2 * Math.exp(-0.6 * hop), 0.3);
    console.log(`Hop ${hop}: size multiplier = ${size}`);
    return size;
  };

  const isUserNode = d => {
    const nodeId = typeof d === 'object' ? d.id : d;
    return nodeId === userCareerIdNum;
  };
  const isCareerGoalNode = d => {
    if (!careerGoalIdNum) return false;
    const nodeId = typeof d === 'object' ? d.id : d;
    return nodeId === careerGoalIdNum;
  };

    const nodesByHop = {};
    graphData.nodes.forEach(node => {
    const hop = getHopDistance(node);
    (nodesByHop[hop] = nodesByHop[hop] || []).push(node);
  });

    graphData.nodes.forEach(node => {
    if (isUserNode(node)) {
      Object.assign(node, { x: centerX, y: centerY, fx: centerX, fy: centerY });
        } else {
      const hop = getHopDistance(node);
      const index = nodesByHop[hop].indexOf(node);
      const angle = (index / nodesByHop[hop].length) * 2 * Math.PI;
            const radius = baseRadius * (hop + 1);
      Object.assign(node, {
        x: centerX + radius * Math.cos(angle),
        y: centerY + radius * Math.sin(angle),
        fx: null,
        fy: null
      });
        }
    });

    // Create SVG element to contain the graph
    const svg = select(graphElement)
    .append("svg")
    .attr("width", width)
    .attr("height", height)
    .attr("tabindex", 0)
    .attr("role", "graph")
    .attr("id", "career-graph-svg")
    .attr("aria-label", "Career graph visualization")
    .on('click', function (event) {
        // Only hide if the click target is the SVG background itself
        // and not during drag operations
        if (event.target === this && !event.defaultPrevented) {
            event.preventDefault();
            event.stopPropagation();
            
            // Hide the info panel using the updateCareerInfo function
            updateCareerInfo(null);
        }
      });

  const g = svg.append("g");

  // Handles the zooming and panning of the graph
  const zoomBehavior = zoom()
  .scaleExtent([0.1, 4])
  .on("zoom", event => {
    g.attr("transform", event.transform);
    // Update zoom level indicator when zooming
    updateZoomLevelIndicator(event.transform.k);
  });

svg.call(zoomBehavior);

  // Add zoom level indicator in top left corner
  const zoomLevelIndicator = svg.append("text")
    .attr("x", 15)
    .attr("y", 25)
    .attr("class", "zoom-level-indicator")
    .attr("text-anchor", "start")
    .text("Zoom: 100%");

  // Function to update zoom level indicator
  const updateZoomLevelIndicator = (zoomLevel) => {
    const percentage = Math.round(zoomLevel * 100);
    zoomLevelIndicator.text(`Zoom: ${percentage}%`);
  };

  // Add keyboard event listener for zooming
  document.addEventListener('keydown', (event) => {
    // Check if an input field is active/focused
    if (event.target.tagName === 'INPUT' || event.target.tagName === 'TEXTAREA') return;
        
        if (event.key === '+' || event.key === '=') {
            event.preventDefault();
      const currentTransform = zoomTransform(svg.node());
      svg.transition().duration(200).call(zoomBehavior.scaleTo, currentTransform.k * 1.2);
        } else if (event.key === '-') {
            event.preventDefault();
      const currentTransform = zoomTransform(svg.node());
      svg.transition().duration(200).call(zoomBehavior.scaleTo, currentTransform.k / 1.2);
    }
  });

  // Add keyboard event listener for R key toggle
  document.addEventListener('keydown', (event) => {
    // Check if an input field is active/focused
    if (event.target.tagName === 'INPUT' || event.target.tagName === 'TEXTAREA') return;
    
    if (event.key.toLowerCase() === 'r') {
      event.preventDefault();
      
      const careerInfoPanel = document.getElementById('career-info-panel');
      const isPanelVisible = careerInfoPanel && !careerInfoPanel.querySelector('.career-content').classList.contains('d-none');
      
      if (isPanelVisible && lastSelectedNode) {
        // If panel is visible and we have a last selected node, toggle focus
        const currentlyFocused = document.activeElement;
        const lastNodeElement = document.getElementById(`career-node-${lastSelectedNode.id}`);
        const panelElement = careerInfoPanel.querySelector('.card-body');
        
        if (currentlyFocused === lastNodeElement) {
          // If node is focused, focus the panel
          panelElement.focus();
        } else {
          // If panel or something else is focused, focus the last node
          lastNodeElement.focus();
        }
      }
    }
  });

  // Converts the graph edges into links, so we can see connections between nodes
    if (graphData.edges && !graphData.links) {
        graphData.links = graphData.edges.map(edge => ({
            source: edge.source,
            target: edge.target,
            type: edge.type,
      dashed: edge.type === "adjacent",
            fromUserCareer: edge.source === userCareerIdNum,
            toUserCareer: edge.target === userCareerIdNum
        }));
    } else {
        graphData.links = graphData.links || [];
    }

  // We have different colour arrow markers that correspond to the type of link

  const defs = svg.append("defs");
  const markerTypes = [
    { id: "successor", fill: "#3498db" }, // Blue for successors
    { id: "adjacent", fill: "#2ecc71" }, // Green for adjacent
    { id: "user", fill: "#2ecc71" }, // Green for current
    { id: "goal", fill: "#f1c40f" } // Golden for goal path
  ];

  // Markers also differ in size depending on if goal, user or else
  markerTypes.forEach(({ id, fill }) => {
    defs.append("marker")
      .attr("id", `arrowhead-${id}`)
      .attr("viewBox", "0 -5 10 10")
      .attr("refX", 17)
      .attr("refY", 0)
      .attr("markerWidth", d => {
        if (id === "goal") return 14; // Larger for goal path
        if (id === "user") return 12; // Medium for current career
        return 10; // Smaller for others
      })
      .attr("markerHeight", d => {
        if (id === "goal") return 14;
        if (id === "user") return 12;
        return 10;
      })
      .attr("orient", "auto")
      .append("path")
      .attr("d", "M0,-6L10,0L0,6")
      .attr("fill", fill)
      .attr("stroke", d => {
        if (id === "goal") return "#f39c12"; // Darker gold for goal
        if (id === "user") return "#27ae60"; // Darker green for current
        if (id === "adjacent") return "#27ae60"; // Darker green for adjacent
        return "#2980b9"; // Darker blue for successors
      })
      .attr("stroke-width", 0.5);
  });

  const isGoalPath = (d) => {
    const sourceId = typeof d.source === 'object' ? d.source.id : d.source;
    const targetId = typeof d.target === 'object' ? d.target.id : d.target;
    
    const sourceIsCurrent = sourceId === userCareerIdNum;
    const targetIsCurrent = targetId === userCareerIdNum;
    const sourceIsGoal = careerGoalIdNum && sourceId === careerGoalIdNum;
    const targetIsGoal = careerGoalIdNum && targetId === careerGoalIdNum;
    
    return (sourceIsCurrent && targetIsGoal) || (sourceIsGoal && targetIsCurrent);
  };

  const getPathColor = (d, hop) => {
    if (isGoalPath(d)) {
      return "#f1c40f"; // Golden for goal path
    } else if (d.fromUserCareer) {
      // For paths from current career, use green for adjacent, blue for successor
      if (d.type === "adjacent") {
        return "#2ecc71"; // Green for adjacent paths
      } else {
        return "#3498db"; // Blue for successor paths
      }
    } else {
      // For other paths, use a faded version of the base color
      const fadeFactor = Math.max(0, 1 - (hop * 0.3));
      if (d.type === "adjacent") {
        const green = Math.round(46 + (199 - 46) * fadeFactor);
        return `rgb(0, ${green}, 0)`; // Faded green for adjacent paths
      } else {
        const blue = Math.round(52 + (155 - 52) * fadeFactor);
        return `rgb(0, 0, ${blue})`; // Faded blue for successor paths
      }
    }
  };

  const link = g.append("g")
    .attr("class", "links")
    .selectAll("path")
    .data(graphData.links)
    .enter()
    .append("path")
    .attr("id", d => {
      const sourceId = typeof d.source === 'object' ? d.source.id : d.source;
      const targetId = typeof d.target === 'object' ? d.target.id : d.target;
      return `career-link-${sourceId}-${targetId}`;
    })
    .attr("class", d => {
      let classes = '';
      
      if (isGoalPath(d)) {
        classes += 'goal-path';
      } else if (d.fromUserCareer) {
        classes += 'user-path';
        classes += d.type === "adjacent" ? ' adjacent' : ' successor';
      } else {
        classes += 'regular-path';
        classes += d.type === "adjacent" ? ' adjacent' : ' successor';
        
        // Styles the path based on the hop distance
        const sourceNode = graphData.nodes.find(n => n.id === (typeof d.source === 'object' ? d.source.id : d.source));
        const targetNode = graphData.nodes.find(n => n.id === (typeof d.target === 'object' ? d.target.id : d.target));
        
        if (sourceNode && targetNode) {
          const sourceHop = getHopDistance(sourceNode);
          const targetHop = getHopDistance(targetNode);
          const minHop = Math.min(sourceHop, targetHop);
          
          if (minHop <= 3) {
            classes += ` hop-${minHop}`;
          }
        }
      }
      
      return classes;
    })
    .attr("fill", "none")
    .attr("stroke", d => {
      // Depending on the type of path, we set the color
      const sourceNode = graphData.nodes.find(n => n.id === (typeof d.source === 'object' ? d.source.id : d.source));
      const targetNode = graphData.nodes.find(n => n.id === (typeof d.target === 'object' ? d.target.id : d.target));
      
      if (isGoalPath(d)) {
        return "#f1c40f"; // Golden for goal path
      } else if (d.fromUserCareer) {
        // For paths from current career, use green for adjacent, blue for successor
        if (d.type === "adjacent") {
          return "#2ecc71"; // Green for adjacent paths
        } else {
          return "#3498db"; // Blue for successor paths
        }
      } else if (sourceNode && targetNode) {
        // For other paths, use a faded version of the base color
        const sourceHop = getHopDistance(sourceNode);
        const targetHop = getHopDistance(targetNode);
        const hop = Math.min(sourceHop, targetHop);
        const fadeFactor = Math.max(0, 1 - (hop * 0.3));
        
        if (d.type === "adjacent") {
          const green = Math.round(46 + (199 - 46) * fadeFactor);
          return `rgb(0, ${green}, 0)`; // Faded green for adjacent paths
        } else {
          const blue = Math.round(52 + (155 - 52) * fadeFactor);
          return `rgb(0, 0, ${blue})`; // Faded blue for successor paths
        }
      }
      
      return d.type === "adjacent" ? "#2ecc71" : "#3498db";
    })
    .attr("stroke-width", d => {
      if (isGoalPath(d)) {
        return 8; // Thicker line for goal path
      } else if (d.type === "successor") {
        return 5;
      } else {
        return 4;
      }
    })
    .attr("stroke-dasharray", d => {
      if (isGoalPath(d)) {
        return "none"; // Solid line for goal path
      } else {
        return d.type === "adjacent" || d.dashed ? "8,8" : "none";
      }
    })
    .attr("marker-end", d => {
      if (isGoalPath(d)) {
        return `url(#arrowhead-goal)`;
      } else if (d.toUserCareer) {
        return "";
      } else {
        return `url(#arrowhead-${d.fromUserCareer ? "user" : d.type})`;
      }
    });

    const node = g.append("g")
    .attr("class", "nodes")
    .selectAll("g")
        .data(graphData.nodes)
        .enter()
    .append("g")
    .attr("class", "node-group career-node")
    .attr("id", d => `career-node-${d.id}`)
    .attr("tabindex", d => {
      if (isUserNode(d)) return 0;
      if (isCareerGoalNode(d)) return 0;
      return 0; // All nodes should be in natural tab order
    })
    .attr("role", "button")
    .on("click", (event, d) => {
        event.preventDefault();
        event.stopPropagation();
        updateCareerInfo(d);
    })
    .on("keydown", (event, d) => {
      if (event.key === "Enter" || event.key === " ") {
            event.preventDefault();
            event.stopPropagation();
            updateCareerInfo(d);
        }
    })
    .call(drag()
      .on("start", dragstarted)
      .on("drag", dragged)
      .on("end", dragended));

  // Create background circle (partially transparent so arrows can be seen)
  node.append("circle")
    .attr("class", d => {
      let classes = 'background-circle';
      if (isUserNode(d)) classes += ' user';
      else if (isCareerGoalNode(d)) classes += ' goal';
      return classes;
    })
    .attr("r", d => {
      const hop = getHopDistance(d);
      if (isUserNode(d)) return nodeRadius * 1.4;
      if (isCareerGoalNode(d)) return nodeRadius * 0.8;
      // Use hop distance to identify managing roles
      if (hop === maxHopDistance) return 45;
      return nodeRadius * calculateSizeMultiplier(hop);
    })
    .attr("fill", d => {
      if (isUserNode(d)) return "#27ae60"; // Darker green for user's halo
      if (isCareerGoalNode(d)) return "#f39c12"; // Darker gold for goal's halo
      
      const hop = getHopDistance(d);
      const fadeFactor = Math.max(0, 1 - (hop * 0.3));
      const blue = Math.round(52 + (199 - 52) * fadeFactor);
      const gray = Math.round(122 + (199 - 122) * fadeFactor);
      return `rgb(${gray}, ${gray}, ${blue})`;
    })
    .style("opacity", 0.7);

  // Create main circle (foreground)
  node.append("circle")
    .attr("class", d => {
      let classes = 'main-circle';
      if (isUserNode(d)) classes += ' user';
      else if (isCareerGoalNode(d)) classes += ' goal';
      else classes += ' regular';
      return classes;
    })
    .attr("r", d => {
      if (isUserNode(d)) return nodeRadius * 1.5;
      if (isCareerGoalNode(d)) return nodeRadius * 1.2;
      const hop = getHopDistance(d);
      // Use hop distance to identify managing roles
      if (hop === maxHopDistance) return 45;
      return nodeRadius * calculateSizeMultiplier(hop);
    })
    .attr("stroke", d => {
      if (isUserNode(d)) return "#27ae60"; // Darker green for user
      if (isCareerGoalNode(d)) return "#f39c12"; // Darker gold for goal
      return "#95a5a6"; // Gray for regular nodes
    })
    .attr("stroke-width", d => {
      if (isUserNode(d)) return 3;
      if (isCareerGoalNode(d)) return 2;
      return 1;
    })
    .attr("fill", d => {
      if (isUserNode(d)) return "#2ecc71"; // Explicit fill for user node
      if (isCareerGoalNode(d)) return "#f1c40f"; // Explicit fill for goal node
      
      const hop = getHopDistance(d);
      const fadeFactor = Math.max(0, 1 - (hop * 0.3));
      const blue = Math.round(52 + (199 - 52) * fadeFactor);
      const gray = Math.round(152 + (199 - 152) * fadeFactor);
      return `rgb(${gray}, ${gray}, ${blue})`;
    })
    .style("opacity", 0.9);

  node.append("text")
    .attr("class", "node-text")
    .text(d => d.name)
    .attr("font-size", d => {
      if (isUserNode(d)) {
        return fontSize * 1.5; // Make text larger for user node
      }
      const hop = getHopDistance(d);
      // Use hop distance to identify managing roles
      if (hop === maxHopDistance) return 24;
      return fontSize * calculateSizeMultiplier(hop);
    })
    .attr("text-anchor", "middle")
    .attr("dominant-baseline", "middle")
    .attr("dy", "0.35em");

const simulation = forceSimulation(graphData.nodes)
    .force("link", forceLink(graphData.links).id(d => d.id).distance(300).strength(0.2))
    .force("charge", forceManyBody().strength(-8000))
    .force("center", forceCenter(centerX, centerY))
    .force("x", forceX(centerX).strength(0.03))
    .force("y", forceY(centerY).strength(0.03))
    .force("collision", forceCollide().radius(d => {
      if (isUserNode(d)) return nodeRadius * 1.5 + 20;
      const hop = getHopDistance(d);
      if (hop === maxHopDistance + 1) return nodeRadius * 0.3 + 15;
      return nodeRadius * calculateSizeMultiplier(hop) + 15;
        }))
        .alpha(1)
        .alphaDecay(0.005)
        .alphaMin(0.001)
        .velocityDecay(0.1);

  // Helper function to update career info panel
  const updateCareerInfo = (career) => {
    if (career) {
      lastSelectedNode = career;
    }
    
    const careerInfoPanel = document.getElementById('career-info-panel');
    const defaultMessage = careerInfoPanel.querySelector('.default-message');
    const careerContent = careerInfoPanel.querySelector('.career-content');
    const panelElement = careerInfoPanel.querySelector('.card-body');
    const graph = document.getElementById('career-graph');
    
    if (!career) {
      // Add transition class for animation
      careerInfoPanel.classList.add('closing');
      careerInfoPanel.classList.remove('active');
      
      // Make sure the right responsive class is applied
      if (window.innerWidth >= 768) {
        careerInfoPanel.classList.remove('mobile');
        careerInfoPanel.classList.add('desktop');
      } else {
        careerInfoPanel.classList.remove('desktop');
        careerInfoPanel.classList.add('mobile');
      }
      
      // Adds a delay before showing the default message
      setTimeout(() => {
        defaultMessage.classList.remove('d-none');
        careerContent.classList.add('d-none');
        // Remove focus from panel when hiding
        panelElement.blur();
      }, 300); 
      
      // Remove transition class after animation completes
      setTimeout(() => {
        careerInfoPanel.classList.remove('closing');
      }, 300);
      
      return;
    }

    // Remove closing class if it exists
    careerInfoPanel.classList.remove('closing');
    
    // Update content before showing panel
    careerContent.querySelector('.career-name').textContent = career.name;
    defaultMessage.classList.add('d-none');
    careerContent.classList.remove('d-none');
    
    // Make sure the right responsive class is applied
    if (window.innerWidth >= 768) {
      careerInfoPanel.classList.remove('mobile');
      careerInfoPanel.classList.add('desktop');
    } else {
      careerInfoPanel.classList.remove('desktop');
      careerInfoPanel.classList.add('mobile');
    }
    
    // Add active class to trigger the animation
    careerInfoPanel.classList.add('active');

    // Focus the panel when it becomes visible
    setTimeout(() => {
      panelElement.focus();
    }, 300);

    const statusDiv = careerContent.querySelector('.career-status');
  // This is messy but it's because technicallythe code can have multiple badges at some point so it keeps it modular
  if (isUserNode(career)) {
    // This is the user's current role
    statusDiv.innerHTML = generateBadge('bg-primary', 'Current Role');
  } else if (isCareerGoalNode(career)) {
    // This is the user's desired goal
    statusDiv.innerHTML = generateBadge('bg-warning text-dark', 'Desired Goal');
  } else if (career.accessible_with_skills) {
    statusDiv.innerHTML = generateBadge('bg-success', 'Qualified');
  } else if (career.accessible_needs_skills) {
    statusDiv.innerHTML = generateBadge('bg-warning text-dark', 'Needs Requirements');
  } else if (career.below_grade) {
    statusDiv.innerHTML = generateBadge('bg-info', 'Below Current Level');
  } else {
    statusDiv.innerHTML = generateBadge('bg-danger', 'Not Qualified');
  }

      const requirementsDiv = careerContent.querySelector('.career-requirements');
      if (career.sfia_skills && career.sfia_skills.length > 0) {
    // Add a section comparing user skills with career skills
    let matchingSkills = [];
    let missingSkills = [];
    
    if (userSkills.length > 0) {
      // Create a map of user skills for faster lookup
      const userSkillsMap = {};
      userSkills.forEach(skill => {
        userSkillsMap[skill.id] = skill;
      });
      
      career.sfia_skills.forEach(careerSkill => {
        const userSkill = userSkillsMap[careerSkill.id];
        if (userSkill) {
          const hasRequiredLevel = userSkill.level >= careerSkill.level;
          matchingSkills.push({
            title: careerSkill.title,
            userLevel: userSkill.level,
            requiredLevel: careerSkill.level,
            hasRequiredLevel
          });
        } else {
          missingSkills.push(careerSkill);
        }
      });
    } else {
      // No user skills, all career skills are missing
      missingSkills = career.sfia_skills;
    }
    
    let skillsHtml = '';
    
    if (matchingSkills.length > 0) {
      skillsHtml += '<h6 class="small text-muted">Skills You Have:</h6>';
      skillsHtml += '<ul class="list-unstyled small mb-2">';
      matchingSkills.forEach(skill => {
        const icon = skill.hasRequiredLevel ? 
          '<i class="fas fa-check-circle text-success me-1"></i>' : 
          '<i class="fas fa-exclamation-circle text-warning me-1"></i>';
        skillsHtml += `<li>${icon}${skill.title} (Your Level: ${skill.userLevel}, Required: ${skill.requiredLevel})</li>`;
      });
      skillsHtml += '</ul>';
    }
    
    if (missingSkills.length > 0) {
      skillsHtml += '<h6 class="small text-muted mt-2">Skills You Need:</h6>';
      skillsHtml += '<ul class="list-unstyled small mb-2">';
      missingSkills.forEach(skill => {
        skillsHtml += `<li><i class="fas fa-times-circle text-danger me-1"></i>${skill.title} (Level ${skill.level})</li>`;
          });
          skillsHtml += '</ul>';
    }
    
    // Add a summary of qualification status
    if (isUserNode(career)) {
      // Don't add qualification status if it's the current role
    } else if (missingSkills.length === 0 && matchingSkills.every(s => s.hasRequiredLevel)) {
      skillsHtml += generateAlert('alert-success', 'You have all the required skills for this role.');
    } else if (missingSkills.length > 0 && matchingSkills.length === 0) {
      skillsHtml += generateAlert('alert-danger', 'You need to acquire all the required skills for this role.');
    } else {
      skillsHtml += generateAlert('alert-warning', 'You need to improve or acquire some skills for this role.');
    }
          requirementsDiv.innerHTML = skillsHtml;
      } else {
          requirementsDiv.innerHTML = '<p class="small mb-0">No specific skill requirements.</p>';
      }

      const linkElement = careerContent.querySelector('.career-page-link');
  if (linkElement) {
      linkElement.href = `/careers/${career.id}`;
  }
};

  // Call setMainContentId after the graph is fully rendered
  simulation.on("end", () => {
    setMainContentId();
  });

  // Also call setMainContentId when nodes are updated
  simulation.on("tick", () => {
    node.attr("transform", d => `translate(${d.x},${d.y})`);
    link.attr("d", d => {
      const source = typeof d.source === "object" ? d.source : graphData.nodes.find(n => n.id === d.source);
      const target = typeof d.target === "object" ? d.target : graphData.nodes.find(n => n.id === d.target);
      if (!source || !target) return "";
      
      const dx = target.x - source.x;
      const dy = target.y - source.y;
      const distance = Math.sqrt(dx * dx + dy * dy);
              
      const normX = dx / distance;
      const normY = dy / distance;
      const cpX = (source.x + target.x) / 2 + (-normY) * distance * 0.5;
      const cpY = (source.y + target.y) / 2 + (normX) * distance * 0.5;
      
      return `M${source.x},${source.y} Q${cpX},${cpY} ${target.x},${target.y}`;
    });
  });

  // Add drag event handlers
  function dragstarted(event, d) {
    if (!event.active) simulation.alphaTarget(0.3).restart();
    d.fx = d.x;
    d.fy = d.y;
  }
  
  function dragged(event, d) {
    d.fx = event.x;
    d.fy = event.y;
  }
  
  function dragended(event, d) {
    if (!event.active) simulation.alphaTarget(0);
    // Only release non-user nodes
    if (!isUserNode(d)) {
      d.fx = null;
      d.fy = null;
    }
  }
});

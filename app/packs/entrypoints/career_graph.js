"use strict";

import * as bootstrap from "bootstrap";

// =============================================
// Constants and Configuration
// =============================================
const COLORS = {
  // Base colors
  SUCCESSOR: "#c26a77", // Light Pink Purl from Paul Tol's Bright Colourblind Safe Palettee
  ADJACENT: "#2d2585", // Dark Purple from Paul Tol's Bright Colourblind Safe Palettee
  
  // Darker variants
  SUCCESSOR_DARK: "#8a3b47", // Darker blue for successors
  ADJACENT_DARK: "#1f1870", // Darker green for adjacent
  
  // Node colors
  NODE_GRAY: "#95a5a6", // Gray for regular nodes
};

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

// =============================================
// Utility Functions
// =============================================
const generateBadge = (className, text) => {
  return `<span class="badge ${className}">${text}</span>`;
};

const generateAlert = (className, message) => {
  return `<div class="alert ${className} py-2 small">${message}</div>`;
};

// =============================================
// Panel Management
// =============================================
const initializeInfoPanel = () => {
  const careerInfoPanel = document.getElementById('career-info-panel');
  if (!careerInfoPanel) return;
  
  careerInfoPanel.classList.remove('active');
  
  if (window.innerWidth >= 768) {
    careerInfoPanel.classList.remove('mobile');
    careerInfoPanel.classList.add('desktop');
  } else {
    careerInfoPanel.classList.remove('desktop');
    careerInfoPanel.classList.add('mobile');
  }
  
  const defaultMessage = careerInfoPanel.querySelector('.default-message');
  const careerContent = careerInfoPanel.querySelector('.career-content');
  
  if (defaultMessage) defaultMessage.classList.remove('d-none');
  if (careerContent) careerContent.classList.add('d-none');
  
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
  
  const closeButton = careerInfoPanel.querySelector('.btn-close');
  if (closeButton) {
    closeButton.addEventListener('click', (event) => {
      event.preventDefault();
      event.stopPropagation();
      updateCareerInfo(null);
    });
  }
};

const setMainContentId = () => {
  const svg = document.getElementById('career-graph-svg');
  if (!svg) return;

  const existingMainContent = document.getElementById('main-content');
  if (existingMainContent) {
    existingMainContent.removeAttribute('id');
  }

  if (userCareerIdNum) {
    const userNode = document.getElementById(`career-node-${userCareerIdNum}`);
    if (userNode) {
      userNode.id = 'main-content';
    }
  } else if (careerGoalIdNum) {
    const goalNode = document.getElementById(`career-node-${careerGoalIdNum}`);
    if (goalNode) {
      goalNode.id = 'main-content';
    }
  } else {
    svg.id = 'main-content';
  }
};

// =============================================
// Main Initialization
// =============================================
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

  // Track the last focused node globally
  window.lastFocusedNode = null;

  // Parse user skills and qualifications data
  const userSkills = JSON.parse(graphElement.dataset.userSkills || "[]");
  const userQualifications = JSON.parse(graphElement.dataset.userQualifications || "[]");
  
  console.log("User Skills:", userSkills);
  console.log("User Qualifications:", userQualifications);
  console.log("Career Goal ID:", careerGoalIdNum);

  // =============================================
  // Graph Utility Functions
  // =============================================
  const getHopDistance = d => {
    const hop = d.hop_distance === -1 ? maxHopDistance + 1 : (d.hop_distance || 6);
    console.log(`Node ${d.name}: hop_distance = ${hop}`);
    return hop;
  };

  const calculateSizeMultiplier = hop => {
    if (hop === maxHopDistance + 1) return 0.3;
    if (hop === maxHopDistance) return 0.3;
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

  // Initialize components
  initializeInfoPanel();

  const width = graphElement.clientWidth;
  const height = graphElement.clientHeight;
  const centerX = width / 2;
  const centerY = height / 2;
  const baseRadius = Math.min(width, height) * 0.3;
  const baseSize = Math.min(width, height) / 2;
  const nodeRadius = baseSize * 0.5;
  const fontSize = baseSize * 0.08;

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
      if (event.target === this && !event.defaultPrevented) {
        event.preventDefault();
        event.stopPropagation();
        
        updateCareerInfo(null);
      }
    });

  const g = svg.append("g");

  // Handles the zooming and panning of the graph
  const zoomBehavior = zoom()
    .scaleExtent([0.1, 4])
    .on("zoom", event => {
      g.attr("transform", event.transform);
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
    { id: "successor" },
    { id: "adjacent" },
    { id: "user" },
    { id: "goal" }
  ];

  // Markers also differ in size depending on if goal, user or else
  markerTypes.forEach(({ id }) => {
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
      .attr("d", "M0,-6L10,0L0,6");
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
      return classes.trim();
    })
    .attr("fill", "none")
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
    .attr("class", d => {
      let classes = 'node-group career-node';
      if (isUserNode(d)) classes += ' user';
      else if (isCareerGoalNode(d)) classes += ' goal';
      else classes += ' regular-node';
      return classes;
    })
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
      window.lastFocusedNode = event.currentTarget;
      updateCareerInfo(d);
    })
    .on("keydown", (event, d) => {
      if (event.key === "Enter" || event.key === " ") {
        event.preventDefault();
        event.stopPropagation();
        window.lastFocusedNode = event.currentTarget;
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
      if (hop === maxHopDistance) return 45;
      return nodeRadius * calculateSizeMultiplier(hop);
    })
    .attr("fill", d => {
      if (isUserNode(d)) return COLORS.USER_DARK; // Darker green for user's halo
      if (isCareerGoalNode(d)) return COLORS.GOAL_DARK; // Darker gold for goal's halo
      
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
      if (hop === maxHopDistance) return 45;
      return nodeRadius * calculateSizeMultiplier(hop);
    })
    .attr("fill", d => {
      const hop = getHopDistance(d);
      const fadeFactor = Math.max(0, 1 - (hop * 0.3));
      const blue = Math.round(52 + (199 - 52) * fadeFactor);
      const gray = Math.round(152 + (199 - 152) * fadeFactor);
      return `rgb(${gray}, ${gray}, ${blue})`;
    })
    .style("opacity", 0.9);

  // Add node text
  node.append("text")
    .attr("class", "node-text")
    .text(d => d.name)
    .attr("font-size", d => {
      if (isUserNode(d)) {
        return fontSize * 1.5; // Make text larger for user node
      }
      if (isCareerGoalNode(d)) {
        return fontSize * 1.3; // Make text larger for goal node
      }
      const hop = getHopDistance(d);
      // Use hop distance to identify managing roles
      if (hop === maxHopDistance) return 24;
      return fontSize * calculateSizeMultiplier(hop);
    })
    .attr("text-anchor", "middle")
    .attr("dominant-baseline", "middle")
    .attr("dy", "0")
    .attr("transform", d => {
      const hop = getHopDistance(d);
      const yOffset = isUserNode(d) ? 0 : (hop === maxHopDistance ? 0 : 0);
      return `translate(0,${yOffset})`;
    });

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

  // =============================================
  // Drag Event Handlers
  // =============================================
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
    if (!isUserNode(d)) {
      d.fx = null;
      d.fy = null;
    }
  }

  // =============================================
  // Career Info Management
  // =============================================
  const generateCareerStatus = (career) => {
    if (isUserNode(career)) {
      return generateBadge('bg-primary', 'Current Role');
    } else if (isCareerGoalNode(career)) {
      return generateBadge('bg-warning text-dark', 'Desired Goal');
    } else if (career.accessible_with_skills) {
      return generateBadge('bg-success', 'Qualified');
    } else if (career.accessible_needs_skills) {
      return generateBadge('bg-warning text-dark', 'Needs Requirements');
    } else if (career.below_grade) {
      return generateBadge('bg-info', 'Below Current Level');
    } else {
      return generateBadge('bg-danger', 'Not Qualified');
    }
  };

  const generateCareerDetails = (career) => {
    let html = '<div class="career-details mb-3">';
    html += `<p class="mb-2"><strong>Salary Range:</strong> £${career.salary_lower.toLocaleString()} - £${career.salary_upper.toLocaleString()}</p>`;
    html += '</div>';
    return html;
  };

  const generateSkillsSection = (career) => {
    if (!career.sfia_skills || career.sfia_skills.length === 0) return '';

    const { matchingSkills, missingSkills } = categorizeSkills(career);
    let html = '<div class="skills-section mb-4">';
    
    html += generateMatchingSkillsList(matchingSkills);
    html += generateMissingSkillsList(missingSkills);
    html += generateSkillsSummary(career, matchingSkills, missingSkills);
    
    html += '</div>';
    return html;
  };

  const categorizeSkills = (career) => {
    let matchingSkills = [];
    let missingSkills = [];
    
    if (userSkills.length > 0) {
      const userSkillsMap = {};
      userSkills.forEach(skill => { userSkillsMap[skill.id] = skill; });
      career.sfia_skills.forEach(careerSkill => {
        const userSkill = userSkillsMap[careerSkill.id];
        if (userSkill) {
          matchingSkills.push({
            title: careerSkill.title,
            userLevel: userSkill.level,
            requiredLevel: careerSkill.level,
            hasRequiredLevel: userSkill.level >= careerSkill.level,
            link: careerSkill.link,
            time_estimation_in_weeks: careerSkill.time_estimation_in_weeks
          });
        } else {
          missingSkills.push(careerSkill);
        }
      });
    } else {
      missingSkills = career.sfia_skills;
    }
    
    return { matchingSkills, missingSkills };
  };

  const generateMatchingSkillsList = (matchingSkills) => {
    if (matchingSkills.length === 0) return '';
    
    let html = '<h6 class="small text-muted">Skills You Have:</h6>';
    html += '<ul class="list-unstyled small mb-2">';
    matchingSkills.forEach(skill => {
      const icon = skill.hasRequiredLevel ? 
        '<i class="fas fa-check-circle text-success me-1"></i>' : 
        '<i class="fas fa-exclamation-circle text-warning me-1"></i>';
      const skillLink = skill.link ? 
        `<a href="${skill.link}" target="_blank" class="text-decoration-none" title="View SFIA skill details"><i class="fas fa-external-link-alt me-1"></i>${skill.title}</a>` :
        skill.title;
      html += `<li>${icon}${skillLink} (Your Level: ${skill.userLevel}, Required: ${skill.requiredLevel})</li>`;
    });
    html += '</ul>';
    return html;
  };

  const generateMissingSkillsList = (missingSkills) => {
    if (missingSkills.length === 0) return '';
    
    let html = '<h6 class="small text-muted mt-2">Skills You Need:</h6>';
    html += '<ul class="list-unstyled small mb-2">';
    let totalTimeToAcquire = 0;
    
    missingSkills.forEach(skill => {
      const skillLink = skill.link ? 
        `<a href="${skill.link}" target="_blank" class="text-decoration-none" title="View SFIA skill details"><i class="fas fa-external-link-alt me-1"></i>${skill.title}</a>` :
        skill.title;
      const timeEstimation = skill.time_estimation_in_weeks ? 
        `<span class="text-muted"> (${skill.time_estimation_in_weeks} weeks to acquire)</span>` : '';
      totalTimeToAcquire += skill.time_estimation_in_weeks || 0;
      html += `<li><i class="fas fa-times-circle text-danger me-1"></i>${skillLink} (Level ${skill.level})${timeEstimation}</li>`;
    });
    html += '</ul>';
    
    if (totalTimeToAcquire > 0) {
      html += generateTimeEstimationAlert(totalTimeToAcquire);
    }
    
    return html;
  };

  const generateTimeEstimationAlert = (totalWeeks) => {
    const months = Math.floor(totalWeeks / 4);
    const remainingWeeks = totalWeeks % 4;
    let timeEstimationText = '';
    
    if (months > 0) {
      timeEstimationText += `${months} month${months > 1 ? 's' : ''}`;
      if (remainingWeeks > 0) {
        timeEstimationText += ` and ${remainingWeeks} week${remainingWeeks > 1 ? 's' : ''}`;
      }
    } else {
      timeEstimationText += `${remainingWeeks} week${remainingWeeks > 1 ? 's' : ''}`;
    }
    
    return `<div class="alert alert-info mt-2 mb-3"><i class="fas fa-clock me-2"></i>Estimated time to acquire all missing skills: ${timeEstimationText}</div>`;
  };

  const generateSkillsSummary = (career, matchingSkills, missingSkills) => {
    if (isUserNode(career)) return '';
    
    if (missingSkills.length === 0 && matchingSkills.every(s => s.hasRequiredLevel)) {
      return generateAlert('alert-success', 'You have all the required skills for this role.');
    } else if (missingSkills.length > 0 && matchingSkills.length === 0) {
      return generateAlert('alert-danger', 'You need to acquire all the required skills for this role.');
    } else {
      return generateAlert('alert-warning', 'You need to improve or acquire some skills for this role.');
    }
  };

  const generateQualificationsSection = (career) => {
    if (!career.qualifications || career.qualifications.length === 0) return '';

    const { matchingQualifications, highlyRecommendedQualifications } = categorizeQualifications(career);
    let html = '<div class="qualifications-section mb-4">';
    
    html += generateMatchingQualificationsList(matchingQualifications);
    html += generateRecommendedQualificationsList(highlyRecommendedQualifications);
    html += generateQualificationsSummary(career, matchingQualifications, highlyRecommendedQualifications);
    
    html += '</div>';
    return html;
  };

  const categorizeQualifications = (career) => {
    let matchingQualifications = [];
    let highlyRecommendedQualifications = [];
    
    if (userQualifications.length > 0) {
      const userQualsMap = {};
      userQualifications.forEach(qual => { userQualsMap[qual.id] = qual; });
      career.qualifications.forEach(careerQual => {
        if (careerQual.highly_recommended) {
          if (userQualsMap[careerQual.id]) {
            matchingQualifications.push(careerQual);
          } else {
            highlyRecommendedQualifications.push(careerQual);
          }
        }
      });
    } else {
      career.qualifications.forEach(careerQual => {
        if (careerQual.highly_recommended) {
          highlyRecommendedQualifications.push(careerQual);
        }
      });
    }
    
    return { matchingQualifications, highlyRecommendedQualifications };
  };

  const generateMatchingQualificationsList = (matchingQualifications) => {
    if (matchingQualifications.length === 0) return '';
    
    let html = '<h6 class="small text-muted">Useful Qualifications You Have:</h6>';
    html += '<div class="mb-3">';
    
    const qualificationsByLevel = groupQualificationsByLevel(matchingQualifications);
    html += generateQualificationsByLevelList(qualificationsByLevel);
    
    html += '</div>';
    return html;
  };

  const groupQualificationsByLevel = (qualifications) => {
    return qualifications.reduce((acc, qual) => {
      const level = qual.education_level || 0;
      if (!acc[level]) acc[level] = [];
      acc[level].push(qual);
      return acc;
    }, {});
  };

  const getEducationLevelName = (level) => {
    const levelNames = {
      0: 'Professional Certifications',
      2: 'GCSE',
      3: 'A-Level/BTEC',
      6: 'Bachelor\'s Degree',
      7: 'Master\'s Degree',
      8: 'Doctoral Degree'
    };
    return levelNames[level] || `Level ${level}`;
  };

  const generateQualificationsByLevelList = (qualificationsByLevel) => {
    let html = '';
    Object.entries(qualificationsByLevel)
      .sort(([levelA], [levelB]) => parseInt(levelA) - parseInt(levelB))
      .forEach(([level, quals]) => {
        const levelName = getEducationLevelName(level);
        html += `<div class="mb-2"><strong>${levelName}:</strong> `;
        html += quals
          .sort((a, b) => a.prefix.localeCompare(b.prefix))
          .map(qual => `${qual.prefix} ${qual.title}`)
          .join(', ');
        html += '</div>';
      });
    return html;
  };

  const generateRecommendedQualificationsList = (highlyRecommendedQualifications) => {
    if (highlyRecommendedQualifications.length === 0) return '';
    
    let html = '<h6 class="small text-muted mt-2">Highly Recommended Qualifications:</h6>';
    html += '<div class="accordion" id="recommendedQualificationsAccordion">';
    
    const recommendedByLevel = groupQualificationsByLevel(highlyRecommendedQualifications);
    html += generateQualificationsAccordion(recommendedByLevel);
    
    html += '</div>';
    return html;
  };

  const generateQualificationsAccordion = (recommendedByLevel) => {
    return Object.entries(recommendedByLevel)
      .sort(([levelA], [levelB]) => parseInt(levelA) - parseInt(levelB))
      .map(([level, quals]) => {
        const levelName = getEducationLevelName(level);
        return `
          <div class="accordion-item">
            <h2 class="accordion-header">
              <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" 
                data-bs-target="#recommendedLevel${level}" aria-expanded="false" aria-controls="recommendedLevel${level}">
                ${levelName}
              </button>
            </h2>
            <div id="recommendedLevel${level}" class="accordion-collapse collapse" data-bs-parent="#recommendedQualificationsAccordion">
              <div class="accordion-body">
                <ul class="list-unstyled small mb-2">
                  ${quals.sort((a, b) => a.prefix.localeCompare(b.prefix))
                    .map(qual => `
                      <li>
                        <i class="fas fa-star text-warning me-1"></i>
                        <span class="badge bg-secondary me-2">${qual.prefix}</span>
                        ${qual.title}
                      </li>
                    `).join('')}
                </ul>
              </div>
            </div>
          </div>`;
      }).join('');
  };

  const generateQualificationsSummary = (career, matchingQualifications, highlyRecommendedQualifications) => {
    if (isUserNode(career)) return '';
    
    if (highlyRecommendedQualifications.length > 0) {
      if (matchingQualifications.length === 0) {
        return generateAlert('alert-danger', 'You don\'t have any specific qualifications for this role.');
      } else {
        return generateAlert('alert-warning', 'You have some qualifications that could be useful, but here are some more:');
      }
    }
    return '';
  };

  const updateCareerInfo = (career) => {
    console.log('updateCareerInfo called with:', career);
    const modal = document.getElementById('career-info-modal');
    const modalLabel = modal.querySelector('#careerInfoModalLabel');
    const careerContent = modal.querySelector('.career-content');
    const nameEl = careerContent.querySelector('.career-name');
    const statusDiv = careerContent.querySelector('.career-status');
    const requirementsDiv = careerContent.querySelector('.career-requirements');
    const linkElement = careerContent.querySelector('.career-page-link');

    const bsModal = bootstrap.Modal.getOrCreateInstance(modal);
    bsModal.hide();

    if (!career) {
      nameEl.textContent = '';
      statusDiv.innerHTML = '';
      requirementsDiv.innerHTML = '';
      linkElement.href = '#';
      return;
    }

    // Update name and status
    nameEl.textContent = career.name;
    statusDiv.innerHTML = generateCareerStatus(career);

    // Generate content
    const detailsHtml = generateCareerDetails(career);
    const skillsHtml = generateSkillsSection(career);
    const qualificationsHtml = generateQualificationsSection(career);
    
    // Combine all sections
    requirementsDiv.innerHTML = detailsHtml + skillsHtml + qualificationsHtml;

    // Update link
    if (linkElement) {
      linkElement.href = `/careers/${career.id}`;
    }
    
    bsModal.show();
  };

  // Set up event listeners
  const modal = document.getElementById('career-info-modal');
  modal.addEventListener('hidden.bs.modal', function () {
    if (window.lastFocusedNode) {
      window.lastFocusedNode.focus();
    }
  });
  
  // Set up simulation
  simulation.on("end", () => {
    setMainContentId();
  });
  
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
});

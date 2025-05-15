export function setupAddSkillButton(containerId = "skills-container", buttonId = "add-skill") {
  const addSkillButton = document.getElementById(buttonId);
  const skillsContainer = document.getElementById(containerId);

  if (!addSkillButton || !skillsContainer) return;

  let index = skillsContainer.querySelectorAll(".nested-skill").length;

  function updateSkillDropdowns() {
    const selectedIds = Array.from(skillsContainer.querySelectorAll("select[name*='sfia_skill_id']"))
      .map((s) => s.value)
      .filter((val) => val !== "");

    skillsContainer.querySelectorAll("select[name*='sfia_skill_id']").forEach((dropdown) => {
      const currentValue = dropdown.value;
      const options = Array.from(dropdown.options);

      options.forEach((opt) => {
        if (opt.value === "" || opt.value === currentValue) {
          opt.hidden = false;
        } else {
          opt.hidden = selectedIds.includes(opt.value);
        }
      });
    });
  }

  // Add New Skill Block
  addSkillButton.addEventListener("click", () => {
    const template = skillsContainer.querySelector(".nested-skill");
    if (!template) return;

    const clone = template.cloneNode(true);

    // Reset select names/ids and set default values
    clone.querySelectorAll("select").forEach((select) => {
      const name = select.getAttribute("name");
      const newName = name.replace(/\d+/, index);
      select.setAttribute("name", newName);
      select.setAttribute(
        "id",
        `user_user_sfia_skills_attributes_${index}_${select.getAttribute("name").split("[").pop().split("]")[0]}`
      );
      
      // Set default value to first option
      if (select.options.length > 0) {
        select.value = select.options[0].value;
      }
    });

    // Reset _destroy hidden field
    const destroyInput = clone.querySelector("input[name*='_destroy']");
    if (destroyInput) destroyInput.value = "false";

    skillsContainer.appendChild(clone);
    index += 1;

    updateSkillDropdowns();
  });

  // Remove Skill Block
  skillsContainer.addEventListener("click", (event) => {
    if (event.target.classList.contains("remove-skill")) {
      const skillBlock = event.target.closest(".nested-skill");

      const destroyField = skillBlock.querySelector("input[name*='_destroy']");
      if (destroyField) {
        destroyField.value = "1";
        skillBlock.style.display = "none";
      } else {
        skillBlock.remove();
      }

      updateSkillDropdowns();
    }
  });

  // Watch for changes in selects
  skillsContainer.addEventListener("change", (e) => {
    if (e.target.name.includes("sfia_skill_id")) {
      updateSkillDropdowns();
    }
  });

  updateSkillDropdowns(); // Initial run
}

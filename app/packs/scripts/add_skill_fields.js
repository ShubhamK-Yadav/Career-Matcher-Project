export function setupAddSkillButton(containerId = "skills-container", buttonId = "add-skill") {
  const addSkillButton = document.getElementById(buttonId);
  const skillsContainer = document.getElementById(containerId);

  if (!addSkillButton || !skillsContainer) return;

  let index = skillsContainer.querySelectorAll(".nested-skill").length;

  // Add New Skill Block
  addSkillButton.addEventListener("click", () => {
    const template = skillsContainer.querySelector(".nested-skill");
    if (!template) return;

    const clone = template.cloneNode(true);

    // Reset select names/ids
    clone.querySelectorAll("select").forEach((select) => {
      const name = select.getAttribute("name");
      const newName = name.replace(/\d+/, index);
      select.setAttribute("name", newName);
      select.setAttribute(
        "id",
        `user_user_sfia_skills_attributes_${index}_${select.getAttribute("name").split("[").pop().split("]")[0]}`
      );
      select.value = "";
    });

    // Reset _destroy hidden field
    const destroyInput = clone.querySelector("input[name*='_destroy']");
    if (destroyInput) destroyInput.value = "false";

    skillsContainer.appendChild(clone);
    index += 1;
  });

  // Remove Skill Block
  skillsContainer.addEventListener("click", (event) => {
    if (event.target.classList.contains("remove-skill")) {
      const skillBlock = event.target.closest(".nested-skill");

      const destroyField = skillBlock.querySelector("input[name*='_destroy']");
      if (destroyField) {
        destroyField.value = "1";
        skillBlock.style.display = "none"; // hide instead of removing from DOM
      } else {
        skillBlock.remove(); // fallback for new (unsaved) fields
      }
    }
  });
}

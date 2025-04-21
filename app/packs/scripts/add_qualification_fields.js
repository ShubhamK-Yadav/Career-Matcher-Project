export function setupAddQualificationButton(containerId = "qualifications-container", buttonId = "add-qualification") {
  const addQualificationButton = document.getElementById(buttonId);
  const qualificationsContainer = document.getElementById(containerId);

  if (!addQualificationButton || !qualificationsContainer) return;

  let index = qualificationsContainer.querySelectorAll(".nested-qualification").length;

  function updateQualificationDropdowns() {
    const selectedIds = Array.from(qualificationsContainer.querySelectorAll("select[name*='qualification_id']"))
      .map((s) => s.value)
      .filter((val) => val !== "");

    qualificationsContainer.querySelectorAll("select[name*='qualification_id']").forEach((dropdown) => {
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

  // Add New Qualification Block
  addQualificationButton.addEventListener("click", () => {
    const template = qualificationsContainer.querySelector(".nested-qualification");
    if (!template) return;

    const clone = template.cloneNode(true);

    // Reset select names/ids
    clone.querySelectorAll("select").forEach((select) => {
      const name = select.getAttribute("name");
      const newName = name.replace(/\d+/, index);
      select.setAttribute("name", newName);
      select.setAttribute(
        "id",
        `user_user_qualifications_attributes_${index}_${select.getAttribute("name").split("[").pop().split("]")[0]}`
      );
      select.value = "";
    });

    // Reset _destroy hidden field
    const destroyInput = clone.querySelector("input[name*='_destroy']");
    if (destroyInput) destroyInput.value = "false";

    qualificationsContainer.appendChild(clone);
    index += 1;

    updateQualificationDropdowns();
  });

  // Remove Qualification Block
  qualificationsContainer.addEventListener("click", (event) => {
    if (event.target.classList.contains("remove-qualification")) {
      const qualificationBlock = event.target.closest(".nested-qualification");

      const destroyField = qualificationBlock.querySelector("input[name*='_destroy']");
      if (destroyField) {
        destroyField.value = "1";
        qualificationBlock.style.display = "none";
      } else {
        qualificationBlock.remove();
      }

      updateQualificationDropdowns();
    }
  });

  // Watch for changes in selects
  qualificationsContainer.addEventListener("change", (e) => {
    if (e.target.name.includes("qualification_id")) {
      updateQualificationDropdowns();
    }
  });

  updateQualificationDropdowns(); // Initial run
}

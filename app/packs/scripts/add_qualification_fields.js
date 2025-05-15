export function setupAddQualificationButton(containerId = "qualifications-container", buttonId = "add-qualification") {
  const addQualificationButton = document.getElementById(buttonId);
  const container = document.getElementById(containerId);
  if (!addQualificationButton || !container) return;
  let index = container.getElementsByClassName("nested-qualification").length;

  // Check if this is a career qualification form
  const isCareerQualification = container.closest('form').querySelector('input[name*="career_qualifications"]') !== null;

  function updateGradeInputs(qualificationSelect) {
    const qualificationBlock = qualificationSelect.closest('.nested-qualification');
    const gradeInputs = qualificationBlock.querySelectorAll('.grade-input');
    const gradeFormats = JSON.parse(qualificationSelect.dataset.gradeFormats || '{}');
    const selectedQualification = qualificationSelect.value;
    const gradeFormat = gradeFormats[selectedQualification];

    // Hide all grade inputs first
    gradeInputs.forEach(input => input.style.display = 'none');

    // Show the appropriate grade input
    if (gradeFormat !== undefined) {
      const targetInput = qualificationBlock.querySelector(`.grade-format-${gradeFormat}`);
      if (targetInput) {
        targetInput.style.display = 'block';
        // Set the grade select to its first option if it exists
        const gradeSelect = targetInput.querySelector('select');
        if (gradeSelect && gradeSelect.options.length > 0) {
          gradeSelect.value = gradeSelect.options[0].value;
        }
      }
    }
  }

  // Enables the remove buttons for existing qualifications
  container.querySelectorAll(".remove-qualification").forEach(button => {
    button.addEventListener("click", function() {
      const qualificationBlock = this.closest(".nested-qualification");
      const destroyInput = qualificationBlock.querySelector("input[name*='[_destroy]']");
      if (destroyInput) {
        destroyInput.value = "1";
        qualificationBlock.style.display = "none";
        
        // Also disable the inputs to prevent validation errors
        qualificationBlock.querySelectorAll("input:not([type='hidden']), select").forEach(input => {
          input.disabled = true;
        });
      } else {
        qualificationBlock.remove();
      }
    });
  });

  function updateQualificationDropdowns() {
    const selectedIds = Array.from(container.querySelectorAll(".nested-qualification:not(#qualification-template) select[name*='qualification_id']"))
      .map((s) => s.value)
      .filter((val) => val !== "");

    container.querySelectorAll(".nested-qualification:not(#qualification-template) select[name*='qualification_id']").forEach((dropdown) => {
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

  // Format qualification options to include prefix
  function formatQualificationOptions() {
    container.querySelectorAll(".nested-qualification select[name*='qualification_id']").forEach((select) => {
      Array.from(select.options).forEach((option) => {
        if (option.value && !option.text.includes(':')) {
          const prefix = option.closest('optgroup')?.label;
          if (prefix) {
            option.text = `${prefix}: ${option.text}`;
          }
        }
      });
    });
  }

  // Adds a New Qualification Block by cloning the template
  addQualificationButton.addEventListener("click", () => {
    const template = container.querySelector(".nested-qualification");
    if (!template) {
      console.error("No qualification template found to clone");
      return;
    }

    const clone = template.cloneNode(true);
    clone.removeAttribute("id");
    clone.classList.remove("d-none");

    // Enable all form elements
    clone.querySelectorAll("input, select, button").forEach((element) => {
      element.disabled = false;
    });

    // Updates the remove button functionality
    const removeButton = clone.querySelector(".remove-qualification");
    if (removeButton) {
      removeButton.addEventListener("click", function() {
        const qualificationBlock = this.closest(".nested-qualification");
        const destroyInput = qualificationBlock.querySelector("input[name*='[_destroy]']");
        if (destroyInput) {
          destroyInput.value = "1";
          qualificationBlock.style.display = "none";
        } else {
          qualificationBlock.remove();
        }
        updateQualificationDropdowns();
      });
    }

    // Resets the select names/ids and sets default values
    clone.querySelectorAll("select").forEach((select) => {
      const name = select.getAttribute("name");
      if (!name) return;
      const newName = name.replace(/\d+/, index);
      select.setAttribute("name", newName);
      select.setAttribute(
        "id",
        `career_career_qualifications_attributes_${index}_${select.getAttribute("name").split("[").pop().split("]")[0]}`
      );
      // Set to first option if available
      if (select.options.length > 0) {
        select.value = select.options[0].value;
      }
    });

    // Resets the checkboxes and hidden fields
    clone.querySelectorAll("input[type='checkbox'], input[type='hidden']").forEach((input) => {
      const name = input.getAttribute("name");
      if (!name) return;
      const newName = name.replace(/\d+/, index);
      input.setAttribute("name", newName);
      
      const fieldName = input.getAttribute("name").split("[").pop().split("]")[0];
      input.setAttribute(
        "id",
        `career_career_qualifications_attributes_${index}_${fieldName}`
      );

      // Handle highly_recommended checkbox only for career qualifications
      if (isCareerQualification && fieldName === 'highly_recommended') {
        if (input.type === 'checkbox') {
          input.checked = false;
        } else if (input.type === 'hidden') {
          input.value = '0';  // Default value for unchecked
        }
      } else if (fieldName === '_destroy') {
        input.value = '0';
      }
    });

    // Adds the new qualification block to the container
    container.appendChild(clone);
    index++;

    // Update grade inputs for the new qualification
    const newQualificationSelect = clone.querySelector("select[name*='qualification_id']");
    if (newQualificationSelect) {
      updateGradeInputs(newQualificationSelect);
    }

    updateQualificationDropdowns();
    formatQualificationOptions();
  });

  // Watch for changes in qualification selects
  container.addEventListener("change", (e) => {
    if (e.target.name && e.target.name.includes("qualification_id")) {
      updateGradeInputs(e.target);
      updateQualificationDropdowns();
      formatQualificationOptions();
    }
  });

  // Initialize grade inputs for existing qualifications
  container.querySelectorAll(".nested-qualification:not(#qualification-template)").forEach(block => {
    const qualificationSelect = block.querySelector("select[name*='qualification_id']");
    if (qualificationSelect && qualificationSelect.value) {
      updateGradeInputs(qualificationSelect);
    }
  });

  updateQualificationDropdowns(); // Initial run
  formatQualificationOptions();
}

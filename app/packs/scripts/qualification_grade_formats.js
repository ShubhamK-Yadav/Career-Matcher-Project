export function setupQualificationGradeFormats() {
  const qualificationsContainer = document.getElementById('qualifications-container');
  if (!qualificationsContainer) return;

  // Function that shows the appropriate grade input based on selected qualification
  function updateGradeInputs(qualificationSelect) {
    const selectedQualId = qualificationSelect.value;
    if (!selectedQualId) return;

    const qualRow = qualificationSelect.closest('.row');
    const gradeFormatsData = JSON.parse(qualificationSelect.dataset.gradeFormats || '{}');
    const selectedFormat = gradeFormatsData[selectedQualId];
    
    // Hides all grade inputs aren't associated with the qualification
    qualRow.querySelectorAll('.grade-input').forEach(container => {
      container.style.display = 'none';
      // Disables all these grade inputs also
      container.querySelectorAll('input, select').forEach(input => {
        input.disabled = true;
      });
    });
    
    // Show the appropriate container and enable its inputs
    const gradeInput = qualRow.querySelector(`.grade-format-${selectedFormat}`);
    if (gradeInput) {
      gradeInput.style.display = 'block';
      // Enable inputs in the visible container
      gradeInput.querySelectorAll('input, select').forEach(input => {
        input.disabled = false;
      });
    }
  }

  // On page load sets up the qualification selectors
  qualificationsContainer.querySelectorAll('.qualification-selector').forEach(select => {
    updateGradeInputs(select);
  });

  // Adds an event listener for qualification selection changes
  qualificationsContainer.addEventListener('change', (event) => {
    if (event.target.classList.contains('qualification-selector')) {
      updateGradeInputs(event.target);
    }
  });

  // Handle new qualification rows added dynamically
  const addQualButton = document.getElementById('add-qualification');
  if (addQualButton) {
    const originalAddClickListener = addQualButton.onclick;
    
    addQualButton.onclick = function(e) {
      // Checks if the listener exists and calls it if so
      if (typeof originalAddClickListener === 'function') {
        originalAddClickListener.call(this, e);
      }
      
      // Needs a setTimeout delay to let the DOM update before trying to access the new row
      setTimeout(() => {
        // Sets up the new qualification row with the grade inputs configured
        const newRows = qualificationsContainer.querySelectorAll('.nested-qualification');
        const lastRow = newRows[newRows.length - 1];
        if (lastRow) {
          const newSelect = lastRow.querySelector('.qualification-selector');
          if (newSelect) {
            // Copies the grade formats data from the first selector
            const firstSelect = qualificationsContainer.querySelector('.qualification-selector');
            if (firstSelect && firstSelect.dataset.gradeFormats) {
              newSelect.dataset.gradeFormats = firstSelect.dataset.gradeFormats;
              updateGradeInputs(newSelect);
            }
          }
        }
      }, 50);
    };
  }
} 
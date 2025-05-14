import Choices from 'choices.js';

export function setupChoices() {
  // Initialize Choices.js on all select elements
  document.querySelectorAll('select').forEach(select => {
    // Skip if the select is already initialized with Choices
    if (select.classList.contains('choices__input')) return;

    // Skip if the select is a multiple select (these are handled differently)
    if (select.multiple) return;

    // Skip if the select has the bypass class
    if (select.classList.contains('no-preload-choices')) return;

    // Initialize Choices.js
    new Choices(select, {
      searchEnabled: true,
      itemSelectText: '',
      shouldSort: false,
    });
  });
} 
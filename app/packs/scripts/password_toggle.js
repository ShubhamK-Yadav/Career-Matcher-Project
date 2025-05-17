document.addEventListener('DOMContentLoaded', () => {
  // This will scan for all password toggle triggers and attach handlers
  document.querySelectorAll('[data-toggle-password]').forEach(toggle => {
    const inputId = toggle.getAttribute('data-toggle-password');
    const input = document.getElementById(inputId);

    if (input) {
      console.log(`Toggle set up for input: #${inputId}`);
      toggle.addEventListener('click', () => {
        const icon = toggle.querySelector('i');
        const isPassword = input.type === 'password';
        input.type = isPassword ? 'text' : 'password';

        if (icon) {
          icon.classList.toggle('bi-eye-slash', !isPassword);
          icon.classList.toggle('bi-eye', isPassword);
        }
      });
    }
  });
});

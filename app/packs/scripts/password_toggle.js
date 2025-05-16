export function setupToggleVisibility() {
  const toggles = document.querySelectorAll('.password-toggle');
  
  toggles.forEach(toggle => {
    const input = toggle.closest('.input-group').querySelector('input[type="password"], input[type="text"]');
    
    if (toggle && input) {
      toggle.addEventListener('click', function () {
        const icon = this.querySelector('i');
        const type = input.getAttribute('type') === 'password' ? 'text' : 'password';
        input.setAttribute('type', type);
        icon.classList.toggle('bi-eye');
        icon.classList.toggle('bi-eye-slash');
      });
    }
  });
}

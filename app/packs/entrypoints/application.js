import Rails from "@rails/ujs";
import "bootstrap";
// import "@hotwired/turbo-rails";
import { setupAddSkillButton } from "../scripts/add_skill_fields";
import { setupAddQualificationButton } from "../scripts/add_qualification_fields";
import { setupQualificationGradeFormats } from "../scripts/qualification_grade_formats";
import { setupToggleVisibility } from "../scripts/password_toggle";

// Turbo.session.drive = false
Rails.start();

document.addEventListener("DOMContentLoaded", () => {
  setupAddSkillButton();
  console.log("setupAddSkillButton() loaded and ready!");
  setupAddQualificationButton();
  console.log("setupAddQualificationButton() loaded and ready!");
  setupQualificationGradeFormats();
  console.log("setupQualificationGradeFormats() loaded and ready!");

  // Setup password toggle functionality
  setupToggleVisibility('togglePassword', 'password');
  setupToggleVisibility('toggleNewPassword', 'newPassword');
  setupToggleVisibility('toggleConfirmPassword', 'confirmPassword');
  setupToggleVisibility('toggleCurrentPassword', 'currentPassword');
  console.log("Password toggle functionality loaded and ready!");
});
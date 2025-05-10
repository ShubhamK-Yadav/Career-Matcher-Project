import Rails from "@rails/ujs";
import "bootstrap";
// import "@hotwired/turbo-rails";
import { setupAddSkillButton } from "../scripts/add_skill_fields";

// Turbo.session.drive = false
Rails.start();

document.addEventListener("DOMContentLoaded", () => {
  setupAddSkillButton();
  console.log("setupAddSkillButton() loaded and ready!");
});
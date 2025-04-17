import Rails from "@rails/ujs";
import "bootstrap";
import { setupAddSkillButton } from "../scripts/add_skill_fields";

Rails.start();

document.addEventListener("DOMContentLoaded", () => {
  setupAddSkillButton();
  console.log("setupAddSkillButton() loaded and ready!");
});
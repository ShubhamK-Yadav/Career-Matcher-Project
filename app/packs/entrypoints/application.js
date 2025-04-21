import Rails from "@rails/ujs";
import "bootstrap";
import "@hotwired/turbo-rails";
import { setupAddSkillButton } from "../scripts/add_skill_fields";
import { setupAddQualificationButton } from "../scripts/add_qualification_fields";

Turbo.session.drive = false
Rails.start();

document.addEventListener("DOMContentLoaded", () => {
  setupAddSkillButton();
  setupAddQualificationButton();
  console.log("setupAddSkillButton() and setupAddQualificationButton() loaded and ready!");
});
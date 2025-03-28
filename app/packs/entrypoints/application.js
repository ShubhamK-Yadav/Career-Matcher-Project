import Rails from "@rails/ujs";
import "bootstrap";

Rails.start();

import TomSelect from "tom-select";
import "tom-select/dist/css/tom-select.css";

function initializeTomSelect() {
    document.querySelectorAll(".sfia-select").forEach((select) => {
      if (select.tomselect) {
        select.tomselect.destroy();
      }
  
      new TomSelect(select, {
        plugins: ["remove_button", "dropdown_input"],
        maxItems: null,
        placeholder: select.dataset.placeholder || "Select your skills...",
        create: false,
      });

      select.style.display = "none";
    });
}
  

document.addEventListener("DOMContentLoaded", initializeTomSelect);
document.addEventListener("turbo:load", initializeTomSelect);

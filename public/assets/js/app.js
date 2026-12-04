"use strict";

// Delegate once: listeners survive swaps without reinitialization.
document.addEventListener("htmx:responseError", reportRequestFailure);
document.addEventListener("htmx:sendError", reportRequestFailure);

// Display a safe, recoverable status message for the demo target only.
function reportRequestFailure(event) {
  const target = event.detail && event.detail.target;
  if (!(target instanceof HTMLElement) || target.id !== "status-result") {
    return;
  }
  const message = document.createElement("p");
  message.textContent = "The request could not be completed. Use the Status link to try again.";
  target.replaceChildren(message);
}

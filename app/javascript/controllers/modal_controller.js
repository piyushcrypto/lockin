import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal"]

  connect() {
    // Close modal on escape key
    document.addEventListener("keydown", this.handleEscape.bind(this))
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleEscape.bind(this))
  }

  open(event) {
    const modalId = event.currentTarget.dataset.modalTarget
    const modal = document.getElementById(modalId)
    if (modal) {
      modal.classList.remove("hidden")
      modal.classList.add("flex")
      document.body.style.overflow = "hidden"
    }
  }

  close() {
    const modal = this.element
    if (modal) {
      modal.classList.add("hidden")
      modal.classList.remove("flex")
      document.body.style.overflow = ""
    }
  }

  // Close when clicking backdrop
  closeOnBackdrop(event) {
    if (event.target === this.element) {
      this.close()
    }
  }

  // Prevent closing when clicking inside modal content
  stopPropagation(event) {
    event.stopPropagation()
  }

  handleEscape(event) {
    if (event.key === "Escape") {
      this.close()
    }
  }
}


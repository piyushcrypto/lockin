import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    this.autoResize()
  }

  reset() {
    if (this.hasInputTarget) {
      this.inputTarget.value = ""
      this.autoResize()
    }
  }

  submitOnEnter(event) {
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      this.element.requestSubmit()
    }
  }

  autoResize() {
    if (this.hasInputTarget) {
      const input = this.inputTarget
      input.style.height = "auto"
      input.style.height = Math.min(input.scrollHeight, 150) + "px"
    }
  }
}


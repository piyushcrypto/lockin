import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["hero"]

  connect() {
    // The hero section is sticky, so as you scroll, 
    // the next sections slide up over it
    // This creates the effect seen on ctrl.xyz
  }
}


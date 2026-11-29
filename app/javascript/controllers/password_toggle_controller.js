import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "icon"]

  toggle(event) {
    const show = this.inputTarget.type === "password"
    this.inputTarget.type = show ? "text" : "password"
    this.iconTarget.className = show ? "bi bi-eye-slash" : "bi bi-eye"
    event.currentTarget.setAttribute("aria-pressed", String(show))
    event.currentTarget.setAttribute("aria-label", show ? "Hide password" : "Show password")
  }
}
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { duration: { type: Number, default: 2500 } }

  connect() {
    this.timer = setTimeout(() => this.close(), this.durationValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  close() {
    clearTimeout(this.timer)
    this.element.classList.add("is-leaving")
    setTimeout(() => this.element.remove(), 300)
  }
}
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "item", "grid", "count", "empty", "cardBtn", "listBtn"]
  static values = {
    singular: { type: String, default: "item" },
    plural: { type: String, default: "items" },
    storageKey: { type: String, default: "" }
  }

  connect() {
    if (this.storageKeyValue && this.hasGridTarget) {
      const saved = localStorage.getItem(`viewMode:${this.storageKeyValue}`)
      if (saved === "list") this.applyView("list")
    }
    this.filter()
  }

  filter() {
    const query = this.hasInputTarget ? this.inputTarget.value.trim().toLowerCase() : ""
    let visible = 0

    this.itemTargets.forEach((el) => {
      const text = (el.dataset.filterText || el.textContent || "").toLowerCase()
      const match = !query || text.includes(query)
      el.hidden = !match
      if (match) visible += 1
    })

    if (this.hasCountTarget) {
      const noun = visible === 1 ? this.singularValue : this.pluralValue
      this.countTarget.textContent = `${visible} ${noun}`
    }

    if (this.hasEmptyTarget) {
      this.emptyTarget.hidden = visible > 0 || this.itemTargets.length === 0
    }
  }

  setCards() {
    this.applyView("cards")
  }

  setList() {
    this.applyView("list")
  }

  applyView(mode) {
    if (!this.hasGridTarget) return
    const isList = mode === "list"
    this.gridTarget.classList.toggle("is-list", isList)

    if (this.hasCardBtnTarget) {
      this.cardBtnTarget.classList.toggle("is-active", !isList)
      this.cardBtnTarget.setAttribute("aria-pressed", String(!isList))
    }
    if (this.hasListBtnTarget) {
      this.listBtnTarget.classList.toggle("is-active", isList)
      this.listBtnTarget.setAttribute("aria-pressed", String(isList))
    }

    if (this.storageKeyValue) {
      try {
        localStorage.setItem(`viewMode:${this.storageKeyValue}`, mode)
      } catch (_) {}
    }
  }
}

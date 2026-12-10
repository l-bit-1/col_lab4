// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

if (localStorage.getItem("sidebarCollapsed") === "1") {
  document.documentElement.classList.add("sidebar-collapsed")
}

document.addEventListener("click", (event) => {
  if (event.target.closest("[data-sidebar-toggle]")) {
    const collapsed = document.documentElement.classList.toggle("sidebar-collapsed")
    localStorage.setItem("sidebarCollapsed", collapsed ? "1" : "0")
  }
})

// Live-DOM FLIP Match & Move transitions (preserves live backdrop-filter blur on every frame)
let prevHeroRect = null
const EASING = "cubic-bezier(0.2, 0.9, 0.2, 1)"

document.addEventListener("turbo:before-render", () => {
  const hero = document.querySelector(".v-hero")
  if (!hero) {
    prevHeroRect = null
    return
  }
  const rect = hero.getBoundingClientRect()
  prevHeroRect = rect.width > 0 && rect.height > 0 ? { width: rect.width, height: rect.height } : null
})

document.addEventListener("turbo:render", () => {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    prevHeroRect = null
    return
  }

  const prev = prevHeroRect
  prevHeroRect = null

  const hero = document.querySelector(".v-hero")
  if (hero && prev) {
    const next = hero.getBoundingClientRect()
    const dw = Math.abs(prev.width - next.width)
    const dh = Math.abs(prev.height - next.height)

    if (dw > 2 || dh > 2) {
      hero.style.overflow = "hidden"
      hero.style.maxWidth = "none"

      const anim = hero.animate(
        [
          { width: `${prev.width}px`, height: `${prev.height}px` },
          { width: `${next.width}px`, height: `${next.height}px` }
        ],
        { duration: 250, easing: EASING }
      )

      const cleanup = () => {
        hero.style.overflow = ""
        hero.style.maxWidth = ""
      }
      anim.onfinish = cleanup
      anim.oncancel = cleanup
    }

    hero.querySelectorAll(":scope > :not(.v-hero__bg)").forEach((child) => {
      child.animate(
        [
          { opacity: 0.2, transform: "translateY(6px)" },
          { opacity: 1, transform: "translateY(0)" }
        ],
        { duration: 220, easing: EASING }
      )
    })
  }

  document.querySelectorAll(".v-page-stage .v-section").forEach((section, index) => {
    section.animate(
      [
        { opacity: 0, transform: "translateY(14px)" },
        { opacity: 1, transform: "translateY(0)" }
      ],
      { duration: 240, delay: Math.min(index * 30, 60), easing: EASING, fill: "backwards" }
    )
  })
})

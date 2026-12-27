// ---- mobile sidebar open / close ----
const sideMenu = document.querySelector("aside");
const menuBtn = document.querySelector("#menu_bar");
const closeBtn = document.querySelector("#close_bar");
if (menuBtn)
  menuBtn.addEventListener("click", () => (sideMenu.style.display = "block"));
if (closeBtn)
  closeBtn.addEventListener("click", () => (sideMenu.style.display = "none"));

// ---- light / dark theme (remembered in the browser) ----
const themeToggler = document.querySelector(".theme-toggler");
if (themeToggler) {
  const sun = themeToggler.querySelector(".fa-sun");
  const moon = themeToggler.querySelector(".fa-moon");
  if (localStorage.getItem("dashboard-theme") === "dark") {
    document.body.classList.add("dark-theme-variables");
    sun.classList.remove("active");
    moon.classList.add("active");
  }
  themeToggler.addEventListener("click", () => {
    document.body.classList.toggle("dark-theme-variables");
    sun.classList.toggle("active");
    moon.classList.toggle("active");
    localStorage.setItem(
      "dashboard-theme",
      document.body.classList.contains("dark-theme-variables")
        ? "dark"
        : "light",
    );
  });
}

// ---- popups (modals) ----
// A button with data-open="someId" opens the popup with that id.
document.querySelectorAll("[data-open]").forEach((btn) => {
  btn.addEventListener("click", () => {
    const m = document.getElementById(btn.dataset.open);
    if (m) m.style.display = "flex";
  });
});

// Closing: X / Cancel buttons (data-close) or clicking the dark background.
// If the popup has data-redirect (edit / order-view popups opened by the URL),
// we go to that address so the ?edit_id=... part disappears from the URL.
function closeModal(modal) {
  if (modal.dataset.redirect) {
    window.location.href = modal.dataset.redirect;
  } else {
    modal.style.display = "none";
  }
}
document.querySelectorAll(".modal-overlay").forEach((modal) => {
  modal.addEventListener("click", (e) => {
    if (e.target === modal || e.target.closest("[data-close]"))
      closeModal(modal);
  });
});

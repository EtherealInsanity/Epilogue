(() => {
  const root = document.documentElement;
  const themeToggle = document.getElementById("theme-toggle");
  const savedTheme = localStorage.getItem("epilogue-site-theme");

  if (savedTheme === "light" || savedTheme === "dark") {
    root.setAttribute("data-theme", savedTheme);
  }

  if (themeToggle) {
    themeToggle.addEventListener("click", () => {
      const next = root.getAttribute("data-theme") === "light" ? "dark" : "light";
      root.setAttribute("data-theme", next);
      localStorage.setItem("epilogue-site-theme", next);
    });
  }

  const preview = document.getElementById("reader-preview");
  const pills = document.querySelectorAll("[data-reader-theme].pill");

  pills.forEach((pill) => {
    pill.addEventListener("click", () => {
      const theme = pill.getAttribute("data-reader-theme");
      if (!theme || !preview) return;
      preview.setAttribute("data-reader-theme", theme);
      pills.forEach((p) => p.classList.toggle("active", p === pill));
    });
  });
})();

(function () {
  function setButtonState(button, isDark) {
    button.setAttribute('aria-pressed', String(isDark));
    button.textContent = isDark ? 'Ver tema claro' : 'Ver tema oscuro';
  }

  function resolveTargets(button) {
    var selector = button.getAttribute('data-theme-target') || '.app-shell';
    var scope = button.closest('.workspace') || document;
    return Array.prototype.slice.call(scope.querySelectorAll(selector));
  }

  function initializeToggle(button) {
    var targets = resolveTargets(button);
    if (!targets.length) return;

    setButtonState(button, targets.some(function (target) {
      return target.classList.contains('dark-app');
    }));

    button.addEventListener('click', function () {
      var shouldUseDarkTheme = !targets.some(function (target) {
        return target.classList.contains('dark-app');
      });

      targets.forEach(function (target) {
        target.classList.toggle('dark-app', shouldUseDarkTheme);
      });

      setButtonState(button, shouldUseDarkTheme);
    });
  }

  document.querySelectorAll('[data-theme-toggle]').forEach(initializeToggle);
})();

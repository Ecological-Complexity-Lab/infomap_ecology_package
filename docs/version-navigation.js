(function () {
  const legacyToCurrent = {
    'legacy.html': 'index.html',
    'bipartite.html': 'current_bipartite.html',
    'monolayer_heirarchical.html': 'current_hierarchical.html',
    'monolayer_node_attributes.html': 'current_node_attributes.html',
    'flows.html': 'current_flows.html',
    'hypothesis_test.html': 'current_hypothesis_test.html',
    'multilayer_relax_emln.html': 'current_relaxation.html',
    'multilayer_interlayer_emln.html': 'current_siberia.html'
  };
  const currentToLegacy = Object.fromEntries(
    Object.entries(legacyToCurrent).map(([legacy, current]) => [current, legacy])
  );
  const page = location.pathname.split('/').pop() || 'index.html';
  const isLegacy = Object.prototype.hasOwnProperty.call(legacyToCurrent, page);

  function initializeNavigation() {
    if (!isLegacy) {
      const link = document.querySelector('a[href="legacy.html"]');
      if (link) link.href = currentToLegacy[page] || 'legacy.html';
      return;
    }

    const navbar = document.querySelector('.navbar');
    if (!navbar) return;
    const nav = document.createElement('div');
    nav.className = 'navbar navbar-default navbar-fixed-top';
    nav.setAttribute('role', 'navigation');
    nav.setAttribute('aria-label', 'Legacy documentation');
    nav.innerHTML = `
      <div class="container-fluid">
        <div class="navbar-header">
          <button type="button" class="navbar-toggle collapsed" data-toggle="collapse"
                  data-target="#legacy-navbar" aria-controls="legacy-navbar" aria-expanded="false"
                  aria-label="Toggle navigation">
            <span class="icon-bar"></span><span class="icon-bar"></span><span class="icon-bar"></span>
          </button>
          <a class="navbar-brand" href="legacy.html">The infomapecology package website</a>
        </div>
        <div id="legacy-navbar" class="navbar-collapse collapse">
          <ul class="nav navbar-nav">
            <li><a href="legacy.html">Home</a></li>
            <li class="dropdown">
              <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" aria-expanded="false">Monolayer <span class="caret"></span></a>
              <ul class="dropdown-menu">
                <li><a href="bipartite.html">Bipartite monolayer</a></li>
                <li><a href="monolayer_heirarchical.html">Hierarchical food webs</a></li>
                <li><a href="monolayer_node_attributes.html">Node attributes</a></li>
              </ul>
            </li>
            <li class="dropdown">
              <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" aria-expanded="false">Multilayer <span class="caret"></span></a>
              <ul class="dropdown-menu">
                <li><a href="multilayer_relax_emln.html">Relaxation</a></li>
                <li><a href="multilayer_interlayer_emln.html">Interlayer links</a></li>
              </ul>
            </li>
            <li><a href="flows.html">Flow models</a></li>
            <li><a href="hypothesis_test.html">Hypothesis testing</a></li>
          </ul>
          <ul class="nav navbar-nav navbar-right">
            <li class="dropdown">
              <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" aria-expanded="false">Version: Legacy 2.0.3 <span class="caret"></span></a>
              <ul class="dropdown-menu"><li><a class="legacy-current-link">Current</a></li></ul>
            </li>
          </ul>
        </div>
      </div>`;
    nav.querySelector('.legacy-current-link').href = legacyToCurrent[page];
    navbar.replaceWith(nav);
    const banner = document.createElement('p');
    banner.style.cssText = 'padding:12px 20px;background:#fff3cd;color:#3d3100;margin:0';
    banner.textContent = 'Legacy documentation for infomapecology 2.0.3 and earlier. Examples require the standalone Infomap executable.';
    nav.after(banner);
  }
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initializeNavigation);
  } else {
    initializeNavigation();
  }
})();
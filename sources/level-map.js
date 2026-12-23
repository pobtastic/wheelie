// Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
(function () {
  function init() {
    var el = document.getElementById('level-map-viewer');
    if (!el || typeof OpenSeadragon === 'undefined') {
      return;
    }
    var viewer = OpenSeadragon({
      id: 'level-map-viewer',
      prefixUrl: '',
      tileSources: '../images/level-map.dzi',
      background: '#000000',
      showNavigationControl: false,
      showNavigator: true,
      navigatorPosition: 'BOTTOM_RIGHT',
      navigatorAutoFade: false,
      navigatorWidth: '444px',
      navigatorHeight: '60px',
      visibilityRatio: 0.8,
      constrainDuringPan: true,
      homeFillsViewer: false,
      minZoomImageRatio: 0.9,
      maxZoomPixelRatio: 4,
      immediateRender: true,
      animationTime: 0.3,
      imageSmoothingEnabled: false,
      gestureSettingsMouse: {
        clickToZoom: false,
        dblClickToZoom: true,
        flickEnabled: true
      }
    });
    viewer.addHandler('open', function () {
      var viewport = viewer.viewport;
      var image = viewer.world.getItemAt(0).getContentSize();
      var box = viewport.getContainerSize();
      // Start in the top left-hand corner, at the game's own size.
      viewport.fitBounds(
        new OpenSeadragon.Rect(0, 0, box.x / image.x, box.y / image.x), true);
    });
    if (viewer.drawer && viewer.drawer.setImageSmoothingEnabled) {
      viewer.drawer.setImageSmoothingEnabled(false);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();

// Copyright 2027 Paul Maddern (paul@arcadegeek.co.uk)
(function () {
  // The levels are very wide, so the overview is split into rows.
  var OVERVIEW_ROWS = 2;

  // Each row shows the next part of the level, and has its own copy of the
  // marker. Anything outside of the row is hidden, so a view which crosses from
  // one row to the next is marked on both.
  function addOverview(el, viewer, url) {
    var overview = document.createElement('div');
    overview.className = 'level-map-overview';
    el.parentNode.insertBefore(overview, el.nextSibling);
    var image = viewer.world.getItemAt(0).getContentSize();
    var height = image.y / image.x;
    var markers = [];

    function addRow(index) {
      var row = document.createElement('div');
      row.className = 'level-map-row';
      row.style.aspectRatio = image.x / OVERVIEW_ROWS + ' / ' + image.y;
      row.style.backgroundImage = 'url("' + url + '")';
      row.style.backgroundSize = OVERVIEW_ROWS * 100 + '% 100%';
      row.style.backgroundPosition =
        index * 100 / (OVERVIEW_ROWS - 1) + '% 0';
      var marker = document.createElement('div');
      marker.className = 'level-map-marker';
      row.appendChild(marker);
      overview.appendChild(row);
      markers.push(marker);

      function moveTo(event) {
        var box = row.getBoundingClientRect();
        var across = (event.clientX - box.left) / box.width;
        viewer.viewport.panTo(new OpenSeadragon.Point(
          (index + across) / OVERVIEW_ROWS,
          (event.clientY - box.top) / box.height * height));
        viewer.viewport.applyConstraints();
      }
      row.addEventListener('pointerdown', function (event) {
        if (event.button === 0) {
          event.preventDefault();
          row.setPointerCapture(event.pointerId);
          moveTo(event);
        }
      });
      row.addEventListener('pointermove', function (event) {
        if (row.hasPointerCapture(event.pointerId)) {
          moveTo(event);
        }
      });
    }

    function moveMarkers() {
      var view = viewer.viewport.getBounds(true);
      for (var i = 0; i < markers.length; i++) {
        var style = markers[i].style;
        style.left = (view.x * OVERVIEW_ROWS - i) * 100 + '%';
        style.width = view.width * OVERVIEW_ROWS * 100 + '%';
        style.top = view.y / height * 100 + '%';
        style.height = view.height / height * 100 + '%';
      }
    }

    for (var i = 0; i < OVERVIEW_ROWS; i++) {
      addRow(i);
    }
    viewer.addHandler('update-viewport', moveMarkers);
    moveMarkers();
  }

  function openViewer(el) {
    var img = el.querySelector('img');
    // The plain image is left in place if the viewer can't be used.
    if (!img || typeof OpenSeadragon === 'undefined') {
      return;
    }
    var url = img.src;
    el.removeChild(img);
    el.className += ' level-map-active';
    var viewer = OpenSeadragon({
      element: el,
      prefixUrl: '',
      drawer: 'canvas',
      tileSources: { type: 'image', url: url },
      background: '#000000',
      showNavigationControl: false,
      visibilityRatio: 1,
      constrainDuringPan: true,
      homeFillsViewer: false,
      minZoomImageRatio: 1,
      maxZoomPixelRatio: 6,
      minScrollDeltaTime: -1,
      immediateRender: true,
      animationTime: 0.3,
      imageSmoothingEnabled: false,
      gestureSettingsMouse: {
        clickToZoom: false,
        dblClickToZoom: true,
        flickEnabled: true
      }
    });
    // There are several viewers on the page, so the wheel only zooms while Ctrl
    // or Cmd is held down (or for a pinch). Otherwise it scrolls the page.
    viewer.addHandler('canvas-scroll', function (event) {
      var original = event.originalEvent;
      if (!original.ctrlKey && !original.metaKey) {
        event.preventDefaultAction = true;
        event.preventDefault = false;
      }
    });
    viewer.addHandler('open', function () {
      var viewport = viewer.viewport;
      var image = viewer.world.getItemAt(0).getContentSize();
      var box = viewport.getContainerSize();
      // Begin just before the tunnel opens, with the full height in view. The
      // first 352 pixels of every level are solid ground.
      var height = image.y / image.x;
      var left = 320 / image.x;
      viewport.fitBounds(
        new OpenSeadragon.Rect(left, 0, height * box.x / box.y, height), true);
      addOverview(el, viewer, url);
    });
  }

  function init() {
    var viewers = document.querySelectorAll('.level-map-viewer');
    for (var i = 0; i < viewers.length; i++) {
      openViewer(viewers[i]);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();

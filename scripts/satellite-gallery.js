(() => {
  const gallery = document.querySelector(".satellite-gallery");
  if (!gallery) return;

  const photos = JSON.parse(gallery.dataset.photos);
  const panels = Array.from(gallery.querySelectorAll(".satellite-panel"));
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
  const interval = 2000;

  function draw(choices) {
    return choices[Math.floor(Math.random() * choices.length)];
  }

  async function show(panel, src) {
    const previous = panel.querySelector("img:last-of-type");
    if (previous?.getAttribute("src") === src) return;

    const image = new Image();
    image.alt = "";
    image.src = src;
    try {
      await image.decode();
    } catch {
      return;
    }

    if (previous) {
      panel.replaceChildren(previous, image);
    } else {
      panel.replaceChildren(image);
    }
  }

  async function rotate() {
    if (!document.hidden && !reducedMotion.matches) {
      const selectedPanel = draw(panels);
      const visible = panels.map(panel => panel.lastElementChild?.getAttribute("src"));
      let available = photos.filter(src => !visible.includes(src));
      if (!available.length) {
        const current = selectedPanel.lastElementChild?.getAttribute("src");
        available = photos.filter(src => src !== current);
      }
      await show(selectedPanel, draw(available));
    }
    window.setTimeout(rotate, interval);
  }

  const initial = [];
  const ready = panels.map(panel => {
    const unused = photos.filter(src => !initial.includes(src));
    const src = draw(unused.length ? unused : photos);
    initial.push(src);
    return show(panel, src);
  });
  Promise.all(ready).then(() => {
    if (photos.length > 1) window.setTimeout(rotate, interval);
  });
})();

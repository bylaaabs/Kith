// ui/encuentro · TiempoRevelado (contacto 550 ms, identidad 950 ms).
(() => {
  const less = matchMedia('(prefers-reduced-motion: reduce)');
  const src = file => new URL(file, base);
  const base = document.currentScript.src;
  let active;
  window.kithReveal = function (complete) {
    if (active) return;
    if (less.matches) { complete(); return; }
    const scene = document.createElement('button');
    scene.type = 'button';
    scene.className = 'join-scene';
    scene.setAttribute('aria-label',document.documentElement.lang === 'en' ? 'Skip animation' : 'Saltar animación');
    scene.innerHTML = '<i></i><i></i><img alt=""><span></span>';
    scene.querySelector('img').src = src('cristal.png');
    for (let i=0;i<12;i++){
      const spark = document.createElement('b');
      spark.style.setProperty('--angle', i*30+'deg');
      scene.lastElementChild.append(spark);
    }
    const finish = () => {
      if (active !== scene) return;
      clearTimeout(timer);
      active = null;
      scene.remove();
      document.removeEventListener('keydown', onKey);
      complete();
    };
    const onKey = event => { if (event.key === 'Escape') finish(); };
    const timer = setTimeout(finish,950);
    active = scene;
    scene.addEventListener('click',finish);
    document.addEventListener('keydown',onKey);
    document.body.append(scene);
    scene.focus({preventScroll:true});
  };
  window.kithConfirm = function (button, next) {
    if (button.dataset.busy) return;
    button.dataset.busy = '1';
    const original = button.textContent;
    button.textContent = document.documentElement.lang === 'en' ? 'Confirmed' : 'Confirmada';
    const stamp = new Image(28,28);
    stamp.alt = '';
    stamp.src = src('verificado.svg');
    stamp.className = 'stamp';
    button.prepend(stamp);
    setTimeout(() => {
      button.textContent = original;
      delete button.dataset.busy;
      next();
    },less.matches ? 350 : 780);
  };
})();

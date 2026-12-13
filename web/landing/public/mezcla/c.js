const form = document.querySelector('form');
const submit = form.querySelector('button');
const statusText = form.querySelector('[role=status]');
const signup = document.querySelector('#signup');
const done = signup.querySelector('.done');
const closeSignup = () => signup.close();
signup.querySelector('.close').onclick = done.onclick = closeSignup;
signup.addEventListener('click',event=>{
  if(event.target !== signup) return;
  const r = signup.getBoundingClientRect();
  if(event.clientX < r.left || event.clientX > r.right || event.clientY < r.top || event.clientY > r.bottom) closeSignup();
});
function openSignup(){
  signup.showModal();
  (done.hidden ? form.elements.nombre : done).focus({preventScroll:true});
}
for(const link of document.querySelectorAll('[data-signup]')){
  link.setAttribute('aria-haspopup','dialog');
  link.onclick = event=>{
    event.preventDefault();
    openSignup();
  };
}
submit.disabled = false;
form.addEventListener('submit', async event => {
  event.preventDefault();
  if (submit.disabled) return;
  submit.disabled = true;
  statusText.textContent = 'Guardando…';
  const data = Object.fromEntries(new FormData(form));
  // The community comes from the link people arrive with (?utm_source=nova), not from a question.
  const params = new URLSearchParams(location.search);
  const comunidad = (params.get('utm_source') || '').trim().slice(0,100) || undefined;
  try {
    const response = await fetch('/api/alta', {
      method:'POST', headers:{'Content-Type':'application/json'},
      body:JSON.stringify({...data, comunidad, acepto:data.acepto === 'on', rol:'profesional', ciudad:'Madrid', origen:params.get('utm_campaign') || params.get('src') || 'mezcla'}),
      signal:AbortSignal.timeout?.(12000)
    });
    const result = await response.json();
    if (!response.ok || result.ok !== true) {
      statusText.textContent = response.status === 400 && result.error
        ? result.error : 'No hemos podido guardar tu solicitud. Vuelve a intentarlo.';
      return;
    }
    form.reset();
    form.classList.add('registered');
    statusText.textContent = 'Ya estás en la waitlist. Te avisaremos por correo cuando abramos en Madrid.';
    signup.querySelector('h2').textContent = '¡Ya estás dentro!';
    signup.querySelector('#signup-info').hidden = true;
    done.hidden = false;
    if(signup.open) done.focus({preventScroll:true});
    for(const link of document.querySelectorAll('[data-signup]')) link.textContent = 'Ya estás en la lista ✓';
  } catch {
    statusText.textContent = 'No hemos podido confirmar el alta. Comprueba tu conexión y vuelve a intentarlo.';
  } finally {
    submit.disabled = false;
  }
});
const envelope = document.querySelector('.envelope');
const letter = document.querySelector('#carta');
const hint = document.querySelector('.hint');
function showLetter(opening) {
  if (opening === (envelope.getAttribute('aria-expanded') === 'true')) return;
  envelope.setAttribute('aria-expanded', opening);
  envelope.setAttribute('aria-label', opening ? 'Cerrar el sobre' : 'Abrir el sobre');
  letter.setAttribute('aria-hidden', !opening);
  if (opening) envelope.setAttribute('aria-describedby', 'carta');
  else envelope.removeAttribute('aria-describedby');
  hint.textContent = opening ? 'Toca para cerrar' : 'Toca el sello para abrir';
}
let manualLetter = false;
envelope.onclick = () => {
  manualLetter = true;
  showLetter(envelope.getAttribute('aria-expanded') !== 'true');
};
hint.onclick = () => envelope.click();

const panels = document.querySelectorAll('.stage > div');
const title = document.querySelector('.story h2');
const copy = document.querySelector('.story p');
const next = document.querySelector('#paso');
const steps = [
  [title.textContent, copy.textContent, next.firstChild.data],
  ['Sigue la flecha.', 'Al llegar, la brújula de Kith os guía hasta la misma mesa. Prueba a mover la flecha.', 'Ya nos vemos '],
  ['Ya sois kith.', 'Ahora conoces a Ana. Kith os sugiere cómo romper el hielo y guarda el encuentro en «Tus kith».', 'Repetir el encuentro ']
];
let step = 0;
next.onclick = () => {
  step = (step + 1) % steps.length;
  panels.forEach((panel, i) => { panel.hidden = i !== step; });
  document.querySelectorAll('.progress i').forEach((dot,i) => dot.classList.toggle('active', i <= step));
  [title.textContent, copy.textContent, next.firstChild.data] = steps[step];
  scheduleScroll();
  next.lastElementChild.textContent = step === 2 ? '↻' : '→';
};
const dial = document.querySelector('.dial');
function aim(event) {
  const box = dial.getBoundingClientRect();
  const x = event.clientX - box.left - box.width / 2;
  const y = event.clientY - box.top - box.height / 2;
  if (Math.hypot(x,y) > 5) dial.firstElementChild.style.transform = 'rotate(' + Math.atan2(x,-y) + 'rad)';
}
dial.onpointerdown = event => {
  dial.setPointerCapture(event.pointerId);
  aim(event);
};
dial.onpointermove = aim;
if (location.hash === '#lista') openSignup();

// Un solo fotograma pendiente. Los gestos manuales tienen prioridad sobre la animación.
const motion = matchMedia('(prefers-reduced-motion: reduce)');
const sky = document.querySelector('.sky');
const demo = document.querySelector('.stage');
const footer = document.querySelector('footer');
const path = document.querySelector('.ruta');
const walker = document.querySelector('.walker');
const distance = path.getTotalLength();
const clamp = x => Math.max(0, Math.min(1, x));
let frame = 0;
function renderScroll(){
  frame = 0;
  const height = Math.max(1, innerHeight);
  const hero = sky.getBoundingClientRect();
  const map = demo.getBoundingClientRect();
  const bottom = footer.getBoundingClientRect();
  const still = motion.matches;
  const progress = still ? 0 : clamp(-hero.top / hero.height);
  const enter = still ? 1 : clamp((height - map.top) / (height * .45));
  const travel = still ? 1 : clamp((height - map.top - map.height * .25) / (height * .56));
  const end = still ? 1 : clamp((height - bottom.top) / bottom.height);
  if (!manualLetter && !still && hero.bottom > 0) {
    if (progress > .035) showLetter(true);
    else if (progress < .01) showLetter(false);
  }
  sky.style.setProperty('--sky-y', (50 + progress * 45) + '%');
  sky.style.setProperty('--lift', -32 * progress + 'px');
  demo.style.setProperty('--rise', (1 - enter) * 32 + 'px');
  demo.style.setProperty('--zoom', .94 + .06 * enter);
  demo.style.setProperty('--remaining', 1 - travel);
  const point = path.getPointAtLength(distance * travel);
  walker.setAttribute('cx', point.x);
  walker.setAttribute('cy', point.y);
  walker.style.opacity = travel > .98 ? 0 : 1;
  footer.style.setProperty('--float', 54 * (1 - end) + 'px');
  footer.style.setProperty('--size', .88 + end * .12);
  footer.style.setProperty('--blue-y', end * 100 + '%');
}
function scheduleScroll(){
  if (!frame) frame = requestAnimationFrame(renderScroll);
}
addEventListener('scroll', scheduleScroll, {passive:true});
addEventListener('resize', scheduleScroll);
addEventListener('pageshow', scheduleScroll);
motion.addEventListener('change', scheduleScroll);
document.fonts.ready.then(scheduleScroll);
scheduleScroll();

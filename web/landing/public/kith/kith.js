const story = document.querySelector('.story');
const card = document.querySelector('#carta');
const wide = matchMedia('(min-width:781px)');
const art = story.querySelector('.art');
let mobileOpen = false;
art.addEventListener('click', event => {
  if (wide.matches || mobileOpen) return;
  event.preventDefault();
  mobileOpen = true;
  updateEnvelope();
});
function updateEnvelope() {
  const open = wide.matches ? card.getBoundingClientRect().top < innerHeight * .52 : mobileOpen;
  const state = [wide.matches, open].join('-');
  if (art.dataset.state === state) return;
  story.classList.toggle('open', open);
  art.dataset.state = state;
  art.href = open && wide.matches ? '#mesa' : '#carta';
  art.setAttribute('aria-label', open ? (wide.matches ? 'Ir al café' : 'Leer el motivo') : 'Ver mi propuesta');
}
addEventListener('scroll', updateEnvelope, {passive:true});
addEventListener('resize', updateEnvelope);
updateEnvelope();

const form = document.querySelector('form');
const submit = form.querySelector('button');
const statusText = form.querySelector('[role=status]');
submit.disabled = false;
form.addEventListener('submit', async event => {
  event.preventDefault();
  if (submit.disabled) return;
  submit.disabled = true;
  statusText.textContent = 'Guardando…';
  const data = Object.fromEntries(new FormData(form));
  try {
    const response = await fetch('/api/alta', {
      method:'POST', headers:{'Content-Type':'application/json'},
      body:JSON.stringify({...data, acepto:data.acepto === 'on', rol:'profesional', ciudad:'Madrid', origen:new URLSearchParams(location.search).get('src') || 'kith'}),
      signal:AbortSignal.timeout(12000)
    });
    const result = await response.json();
    if (!response.ok || result.ok !== true) throw new Error();
    form.reset();
    statusText.textContent = 'Ya estás en la lista. Te avisaremos por correo.';
  } catch {
    statusText.textContent = 'No hemos podido confirmar el alta. Revisa el correo y vuelve a intentarlo.';
  } finally {
    submit.disabled = false;
  }
});

const closer = document.querySelector('#acercar');
const finder = document.querySelector('.finder');
const game = document.querySelector('.game');
const reveal = document.querySelector('.reveal');
const person = document.querySelector('.person');
closer.hidden = false;
function showResult(done) {
  game.hidden = finder.hidden = done;
  reveal.hidden = person.hidden = !done;
  (done ? reveal.querySelector('h2') : closer).focus({preventScroll:true});
  document.querySelector('#mesa').scrollIntoView({block:'start'});
}
closer.addEventListener('click', () => {
  if (finder.classList.contains('near')) return kithReveal(() => showResult(true));
  finder.classList.add('near');
  finder.querySelector('span').textContent = 'Aquí';
  closer.textContent = 'Juntar los iPhone';
});
document.querySelector('#otra').addEventListener('click', () => {
  finder.classList.remove('near');
  finder.querySelector('span').textContent = '2,4 m';
  closer.textContent = 'Acercarme';
  showResult(false);
});

const accept = document.querySelector('#confirmar');
accept.addEventListener('click', event => {
  event.preventDefault();
  kithConfirm(accept, () => {
    if (!reveal.hidden) document.querySelector('#otra').click();
    location.hash = 'mesa';
    document.querySelector('#mesa').scrollIntoView();
  });
});

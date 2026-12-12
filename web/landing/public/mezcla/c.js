const form = document.querySelector('form');
const submit = form.querySelector('button');
const statusText = form.querySelector('[role=status]');
const signup = document.querySelector('#signup');
const signupHome = document.querySelector('.signup-home');
const done = signup.querySelector('.done');
const closeSignup = () => signup.close();
signup.querySelector('.close').onclick = done.onclick = closeSignup;
signup.addEventListener('click',event=>{
  if(event.target !== signup) return;
  const r = signup.getBoundingClientRect();
  if(event.clientX < r.left || event.clientX > r.right || event.clientY < r.top || event.clientY > r.bottom) closeSignup();
});
signup.addEventListener('close',()=>signupHome.append(form));
function openSignup(){
  signup.querySelector('.signup-slot').append(form);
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
      signal:AbortSignal.timeout(12000)
    });
    const result = await response.json();
    if (!response.ok || result.ok !== true) throw new Error();
    form.reset();
    form.classList.add('registered');
    statusText.textContent = 'Ya estás en la waitlist. Te avisaremos por correo cuando abramos en Madrid.';
    signup.querySelector('h2').textContent = '¡Ya estás dentro!';
    signup.querySelector('#signup-info').hidden = true;
    done.hidden = false;
    if(signup.open) done.focus({preventScroll:true});
    for(const link of document.querySelectorAll('[data-signup]')) link.textContent = 'Ya estás en la waitlist';
  } catch {
    statusText.textContent = 'No hemos podido confirmar el alta. Revisa el correo y vuelve a intentarlo.';
  } finally {
    submit.disabled = false;
  }
});

const el = selector => document.querySelector(selector);
const story = el('.story');
const art = el('.open-letter');
const card = el('#carta');
const mesa = el('#mesa');
const reduce = matchMedia('(prefers-reduced-motion: reduce)');
const mobile = matchMedia('(max-width:780px) and (min-height:501px)');
// The same scroll position drives the envelope, route and background in both directions.
const intro = el('.intro');
const journey = el('.journey');
const counter = el('.distance span');
const route = el('.ruta');
const walker = el('.walker');
const lengthOfRoute = route.getTotalLength();
const clamp = x => Math.max(0, Math.min(1, x));
function ease(x){
  const n = clamp(x);
  return n*n*(3-2*n);
}
// Alternate left and right steps along the same curve as the blue marker.
const prints = Array.from({length:16}, (_,i) => {
  const t = (i+.5)/16;
  const point = route.getPointAtLength(lengthOfRoute*t);
  const ahead = route.getPointAtLength(lengthOfRoute*t+1);
  const angle = Math.atan2(ahead.y-point.y,ahead.x-point.x)*180/Math.PI+90;
  const shape = document.createElementNS(route.namespaceURI,'path');
  shape.setAttribute('d','M-6 0 a6 9 0 1 0 12 0 a6 9 0 1 0 -12 0');
  shape.setAttribute('transform',`translate(${point.x} ${point.y}) rotate(${angle}) translate(${i%2?9:-9} 0)`);
  el('.pasos').append(shape);
  return {shape,t};
});
let pending = false;
let lastRoute = -1;
const root = document.documentElement;
const written = {};
const ranges = {};
function setRange(key, px){
  if(ranges[key] === px) return;
  ranges[key] = px;
  root.style.setProperty('--'+key, px+'px');
}
const storyTargets = [story];
const journeyTargets = [journey];
const targets = {opening:[story,el('.sky')],flip:journeyTargets,arrive:journeyTargets,approach:journeyTargets};
function renderScroll(){
  pending = false;
  const cardRect = card.getBoundingClientRect();
  const barRect = journey.getBoundingClientRect();
  const height = Math.min(innerHeight, intro.offsetHeight);
  const position = clamp(1 - cardRect.top / intro.offsetHeight);
  const atBar = clamp(1 - barRect.top / height);
  const still = reduce.matches;
  const extra = journey.offsetHeight - mesa.offsetHeight;
  const flip = still ? 1 : ease((atBar-.38)/.35);
  const travel = still ? 1 : clamp((height*.27-barRect.top)/(height*.27+extra));

  // The envelope opens as a timed animation once you start scrolling, not frame by frame with the scroll:
  // on the iPhone scroll-linked updates always land a frame late and the opening looked jerky.
  // Scroll offsets where the envelope sequence (--p0/--p1) and the map sequence (--b0/--b1) start and end,
  // for the CSS scroll-driven animations. Written only when they change (load, resize, toolbar).
  const cardTop = Math.round(cardRect.top + scrollY);
  const barTop = Math.round(barRect.top + scrollY);
  setRange('p0', Math.max(0, cardTop - intro.offsetHeight));
  setRange('p1', cardTop);
  setRange('ih', intro.offsetHeight);
  setRange('b0', Math.max(0, barTop - Math.round(height)));
  setRange('b1', barTop);
  const open = story.classList.contains('open') ? position > .06 : position > .15;
  story.classList.toggle('open',open);
  root.classList.toggle('opened',open);
  intro.inert = mobile.matches && open;
  card.inert = mobile.matches && !open;
  // Each value goes only to the elements that use it, and only when it changes:
  // writing on <html> restyled the whole page on every scroll frame.
  const set = (key,n) => {
    const value = n.toFixed(4);
    if(written[key] === value) return;
    written[key] = value;
    for(const node of targets[key] ?? storyTargets) node.style.setProperty('--'+key,value);
  };
  set('flip',flip);

  set('arrive',still ? 1 : ease((atBar-.53)/.32));
  set('approach',travel);
  syncFloating();
  if(lastRoute !== travel){
    lastRoute = travel;
    counter.textContent = Math.round((1-travel)*35)*10;
    for(const {shape,t} of prints){
      shape.style.opacity = clamp((travel-t)*25);
    }
    const point = route.getPointAtLength(lengthOfRoute*travel);
    walker.setAttribute('cx',point.x);
    walker.setAttribute('cy',point.y);
  }
}
function queueScroll(){
  if(!pending) requestAnimationFrame(renderScroll);
  pending = true;
}
addEventListener('scroll',queueScroll,{passive:true});
addEventListener('resize',queueScroll);
addEventListener('pageshow',queueScroll);
reduce.addEventListener('change',queueScroll);
const sizes = new ResizeObserver(queueScroll);
for(const node of [intro,card,mesa,journey]) sizes.observe(node);
renderScroll();
for(const link of [art,el('.intro a')]){
  link.onclick = event => {
    event.preventDefault();
    const target = card;
    if(target === card && !mobile.matches) card.focus({preventScroll:true});
    target.scrollIntoView({block:'start'});
  };
}
const finder = el('.finder');
const phones = el('.phones');
const next = el('#paso');
const title = el('.game h2');
const description = el('.game p');
const stages = [
  [title.innerHTML,description.textContent,next.textContent],
  ['Sigue la flecha.', matchMedia('(pointer:coarse)').matches ? 'Desliza el dedo sobre la brújula.' : 'Mueve el cursor para guiar la flecha.', 'Ya nos vemos'],
  ['Ya estáis aquí.', 'Juntad los iPhone para ver vuestros nombres.', 'Juntar los iPhone']
];
const dial = el('.dial');
const bearing = el('.bearing');
const meters = finder.querySelector('span');
const ticks = el('.ticks');
for(let i=0;i<36;i++){
  const tick = document.createElementNS(ticks.namespaceURI,'path');
  tick.setAttribute('d','M100 5v7');
  tick.setAttribute('stroke','#ffffffb3');
  tick.setAttribute('stroke-width','1.6');
  tick.setAttribute('stroke-linecap','round');
  tick.setAttribute('transform',`rotate(${i*10} 100 100)`);
  ticks.append(tick);
}

const searchMs = 2400;
const arrivalMs = 900;
let trackingFrame;
let targetAngle = null;
function aim(event){
  if(step !== 1 || !event.isPrimary || finder.classList.contains('here')) return;
  const box = dial.getBoundingClientRect();
  const dx = event.clientX - box.left - box.width/2;
  const dy = event.clientY - box.top - box.height/2;
  if(Math.hypot(dx,dy)>8) targetAngle = Math.atan2(dx,-dy);
}
window.addEventListener('pointermove',aim,{passive:true});
dial.addEventListener('pointerdown',event=>{
  dial.setPointerCapture(event.pointerId);
  aim(event);
});
function search(){
  const start = performance.now();
  let last = start, beat = start, angle = .55;
  targetAngle = null;
  finder.classList.remove('here');
  meters.textContent = '3 m';
  function tick(now){
    if(step !== 1) return;
    const elapsed = Math.max(0,now-start);
    const progress = clamp(elapsed/searchMs);
    if(progress === 1){
      finder.classList.add('here');
      meters.textContent = '0 m';
      title.textContent = '¡Ya os veis!';
      description.textContent = 'Estáis en la misma mesa.';
      timer = setTimeout(finish,arrivalMs);
      return;
    }
    const tenths = Math.ceil(30*(1-progress));
    meters.textContent = String(tenths/10).replace('.',',')+' m';
    // Shortest arc across north, independent of the screen refresh rate.
    const wanted = targetAngle ?? (reduce.matches ? 0 : .55*Math.cos(elapsed/620));
    const delta = wanted-angle;
    angle += Math.atan2(Math.sin(delta),Math.cos(delta))*(reduce.matches ? 1 : 1-Math.exp(-(now-last)/75));
    bearing.style.transform = `rotate(${angle}rad)`;
    last = now;
    if(!reduce.matches && now>=beat){
      beat = now + 990 - 610*progress;
      dial.animate([{scale:1},{scale:1.025,offset:.24},{scale:1}],{duration:360});
      bearing.animate([{scale:1},{scale:1.08,offset:.24},{scale:1}],{duration:360});
    }
    trackingFrame = requestAnimationFrame(tick);
  }
  trackingFrame = requestAnimationFrame(tick);
}

let step = 0;
let timer;
function change(index){
  const rect = mesa.getBoundingClientRect();
  const inView = rect.top < innerHeight && rect.bottom > 0;
  cancelAnimationFrame(trackingFrame);
  step = index;
  if(!reduce.matches && inView){
    el('.game').animate([{opacity:0,transform:'translateY(12px)'},{opacity:1,transform:'none'}],{duration:350,easing:'ease-out'});
  }
  el('.route-view').hidden = step !== 0;
  description.hidden = step === 0;
  journey.classList.toggle('searching',step !== 0);
  finder.hidden = step !== 1;
  phones.hidden = step !== 2;
  el('.game').hidden = step === 3;
  el('.person').hidden = el('.reveal').hidden = step !== 3;
  if(step === 3) {
    el('.reveal h2').focus({preventScroll:true});
  } else {
    title.innerHTML = stages[index][0];
    description.textContent = stages[index][1];
    next.textContent = stages[index][2];
  }
  if(inView && step === 1 && rect.top < innerHeight*.55){
    journey.scrollIntoView({block:'start',behavior:'instant'});
  }
  if(step === 1) search();
  syncFloating();
  if(step === 2) phones.classList.remove('touch');
}
function finish(){
  clearTimeout(timer);
  timer = null;
  // Arriving at the table goes straight to the reveal: the step of joining the phones made the demo too long.
  change(step === 1 ? 3 : step+1);
}
function advance(){
  if(timer && step !== 1) return;
  if(step < 2 || reduce.matches){
    stopTrip();
    return finish();
  }
  phones.classList.add('touch');
  timer = setTimeout(finish,1150);
}
next.onclick = advance;
phones.onclick = advance;
document.addEventListener('keydown',e => {
  if(e.key === 'Escape' && (timer || step === 1)) finish();
});
el('#otra').onclick = () => {
  change(0);
  next.focus({preventScroll:true});
  toBar();
};
// Give the flip and the walk separate beats. Manual scrolling always takes over.
let frame;
function stopTrip(){ cancelAnimationFrame(frame); }
for(const type of ['wheel','touchstart','pointerdown','keydown','resize']){
  addEventListener(type,stopTrip,{passive:true});
}
function toBar(){
  stopTrip();
  const start = scrollY;
  const delta = journey.getBoundingClientRect().top + journey.offsetHeight - mesa.offsetHeight;
  const begin = performance.now();
  function move(now){
    const t = reduce.matches ? 1 : clamp((now-begin)/1850);
    window.scrollTo({top:start + delta*ease(t),behavior:'instant'});
    if(t<1) frame = requestAnimationFrame(move);
  }
  frame = requestAnimationFrame(move);
}
el('#confirmar').onclick = event => {
  event.preventDefault();
  clearTimeout(timer);
  timer = null;
  change(0);
  mesa.focus({preventScroll:true});
  toBar();
};

// Decode both backgrounds up front: the second one first shows on the first scroll, and decoding it then made that scroll stutter.
const wide = matchMedia('(min-aspect-ratio:1/1)').matches;
for(const name of ['cielo-a','cielo-b']){
  const image = new Image();
  image.src = new URL(`../kith/${name}${wide ? '' : '-movil'}.jpg`, document.baseURI).href;
  image.decode().catch(()=>{});
}

// Under its toolbar and past the end Safari shows the html colour: the sky's blue, or the form's colour once the form reaches the bottom.
function edgeColour(){
  document.documentElement.classList.toggle('at-end', el('#lista').getBoundingClientRect().top < innerHeight);
}
addEventListener('scroll', edgeColour, {passive:true});
edgeColour();

// Once the letter's button has left the screen, a copy waits pinned at the top. When the next waitlist
// button (under the map) arrives, the copy flies down onto it and stays there as that button.
// var, not let: renderScroll() calls syncFloating() at load, before this line runs.
var floatState = 'hidden';
var landingFrame = 0;
function syncFloating(){
  const floating = el('.float-cta');
  const skip = el('#mesa .skip');
  const inView = node => {
    if(!node || !node.offsetParent) return false;
    const r = node.getBoundingClientRect();
    return r.bottom > 0 && r.top < innerHeight;
  };
  const letterGone = story.classList.contains('open') ? el('.letter-cta').getBoundingClientRect().bottom < 0 : scrollY > story.offsetHeight;
  const blocked = inView(el('.reveal .btn')) || el('#lista').getBoundingClientRect().top < innerHeight || signup.open;
  const skipRect = skip.offsetParent ? skip.getBoundingClientRect() : null;
  const skipArrived = skipRect && skipRect.top < innerHeight - skipRect.height - 24 && skipRect.bottom > 0;
  let next = 'top';
  if(!letterGone || blocked) next = 'hidden';
  else if(skipArrived) next = floatState === 'top' || floatState === 'landing' ? 'landing' : 'landed';
  if(next === floatState) return;
  const previous = floatState;
  floatState = next;
  if(next === 'landing') return land(floating, skip);
  cancelAnimationFrame(landingFrame);
  skip.style.visibility = '';
  skip.style.opacity = '';
  floating.style.transform = '';
  floating.style.opacity = '';
  floating.style.animation = '';
  if(previous !== 'landing') floating.style.transition = '';
  floating.classList.toggle('show', next === 'top');
  floating.inert = next !== 'top';
  // Coming back from a cancelled landing, let the CSS transition carry it home.
  requestAnimationFrame(() => { floating.style.transition = ''; });
}
function land(floating, skip){
  const rest = floating.getBoundingClientRect();
  const start = performance.now();
  skip.style.visibility = 'hidden';
  floating.style.animation = 'none';
  floating.style.transition = 'none';
  const step = now => {
    const t = reduce.matches ? 1 : clamp((now - start) / 650);
    const e = 1 - Math.pow(1 - t, 3);
    const target = skip.getBoundingClientRect();
    const dx = target.left + target.width/2 - (rest.left + rest.width/2);
    const dy = target.top + target.height/2 - (rest.top + rest.height/2);
    floating.style.transform = `translate(calc(-50% + ${dx*e}px), ${dy*e}px)`;
    // Over the last third of the flight the pill fades into the text link it lands on.
    const melt = clamp((t - .65) / .35);
    floating.style.opacity = 1 - melt;
    skip.style.opacity = melt;
    skip.style.visibility = melt > 0 ? '' : 'hidden';
    if(t < 1) { landingFrame = requestAnimationFrame(step); return; }
    floatState = 'landed';
    skip.style.visibility = '';
    floating.classList.remove('show');
    floating.inert = true;
    floating.style.transform = '';
    floating.style.opacity = '';
    skip.style.opacity = '';
    requestAnimationFrame(() => { floating.style.transition = ''; floating.style.animation = ''; });
  };
  landingFrame = requestAnimationFrame(step);
}
signup.addEventListener('close', syncFloating);
signup.addEventListener('toggle', syncFloating);
syncFloating();

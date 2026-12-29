/* Headless UI smoke test with event/canvas API stubs. Not a real browser layout test. */
const assert=require("node:assert/strict"),vm=require("node:vm"),fs=require("node:fs"),path=require("node:path");
const html=fs.readFileSync(path.join(__dirname,"../SensusBlocks.html"),"utf8");
const ctx2d={fillRect(){},strokeRect(){},clearRect(){},beginPath(){},roundRect(){},fill(){}};
function el(id){return {id,textContent:"",value:id==="difficulty"?"normal":"",hidden:false,disabled:false,listeners:{},dataset:{},getContext(){return ctx2d;},addEventListener(k,f){this.listeners[k]=f;},setPointerCapture(){},emit(k,e={}){if(this.listeners[k])this.listeners[k](e);}}}
const ids={};for(const m of html.matchAll(/id="([^"]+)"/g))ids[m[1]]=el(m[1]);
const controls=["left","rotate","right","drop"].map(x=>{const e=el(x);e.dataset.move=x;return e;});
const document={hidden:false,listeners:{},getElementById(id){assert(ids[id],id);return ids[id];},querySelectorAll(){return controls},addEventListener(k,f){this.listeners[k]=f;}};
const store=new Map();const localStorage={getItem:k=>store.get(k),setItem:(k,v)=>store.set(k,v)};
let scheduled=null;
const sandbox={document,localStorage,console,setTimeout(fn){scheduled=fn;return 1},clearTimeout(){scheduled=null},setInterval(){return 2},clearInterval(){},Math};
vm.createContext(sandbox);vm.runInContext(html.match(/<script>([\s\S]*?)<\/script>/)[1],sandbox);
assert.equal(ids.heading.textContent,"Ułóż pełny rząd");assert.equal(ids.pause.disabled,true);
ids.action.emit("click");assert.equal(ids.overlay.hidden,true);assert.equal(ids.pause.disabled,false);
controls[1].emit("click");controls[3].emit("click");assert(Number(ids.score.textContent)>0);assert(Number(ids.best.textContent)>0);
ids.pause.emit("click");assert.equal(ids.heading.textContent,"Pauza");assert(controls.every(e=>e.disabled));assert.equal(scheduled,null);
ids.action.emit("click");assert.equal(ids.overlay.hidden,true);assert(scheduled);
ids.restart.emit("click");assert.equal(ids.heading.textContent,"Ułóż pełny rząd");ids.action.emit("click");assert.equal(Number(ids.score.textContent),0);assert(Number(ids.best.textContent)>0);
document.hidden=true;document.listeners.visibilitychange();assert.equal(ids.heading.textContent,"Pauza");
console.log("PASS UI event smoke: start, rotate, drop, records, pause, resume, restart, visibility pause (mock DOM / canvas).");

const assert = require("node:assert/strict");
const {Game,COLS,ROWS,SHAPES,rotate,bounds}=require("../src/engine.js");
let passes=0;
function test(name, fn){fn();passes++;console.log("PASS "+name);}
function setPiece(g,id,x,y){g.active={id,cells:SHAPES[id].map(p=>p.slice()),x,y};}
test("board dimensions and initial state",()=>{const g=new Game();assert.equal(g.status,"ready");g.reset("easy");assert.equal(g.board.length,ROWS);assert(g.board.every(r=>r.length===COLS&&r.every(v=>v===0)));assert.equal(g.interval(),1150);});
test("bag contains all eight pieces exactly once",()=>{const g=new Game(()=>.51);g.bag=[];const bag=Array.from({length:8},()=>g.draw());assert.equal(new Set(bag).size,8);});
test("rotation preserves shape cell count",()=>{for(const shape of SHAPES){let c=shape;for(let i=0;i<4;i++){c=rotate(c);assert.equal(c.length,shape.length);assert.equal(new Set(c.map(String)).size,shape.length);}assert.deepEqual(c.map(String).sort(),shape.map(String).sort());}});
test("walls, floor and occupied cells are solid",()=>{const g=new Game().reset("normal");setPiece(g,0,0,0);assert.equal(g.move(-1),false);assert.equal(g.fits(g.active.cells,7,0),false);assert.equal(g.fits(g.active.cells,0,15),false);g.board[1][0]=2;assert.equal(g.fits(g.active.cells,0,1),false);});
test("drop locks at ghost position and awards distance",()=>{const g=new Game().reset("normal");setPiece(g,0,3,0);const y=g.ghostY();assert.equal(y,14);g.drop();assert.equal(g.board[14][3],1);assert.equal(g.board[14][4],1);assert.equal(g.score,28);assert.equal(g.pieces,1);});
test("single row is removed and score increments",()=>{const g=new Game().reset("normal");g.board[14]=[1,1,1,1,1,1,0,0];setPiece(g,0,6,14);g.drop();assert.equal(g.lines,1);assert.equal(g.score,70);assert.equal(g.streak,1);assert(g.board[14].every(v=>v===0));});
test("consecutive clear awards combo bonus",()=>{const g=new Game().reset("normal");for(let i=0;i<2;i++){g.board[14]=[1,1,1,1,1,1,0,0];setPiece(g,0,6,14);g.drop();}assert.equal(g.streak,2);assert.equal(g.score,165);});
test("level increases after six rows",()=>{const g=new Game().reset("normal");for(let i=0;i<6;i++){g.board[14]=[1,1,1,1,1,1,0,0];setPiece(g,0,6,14);g.drop();}assert.equal(g.level,2);assert(g.interval()<760);});
test("pause blocks all movement and score changes",()=>{const g=new Game().reset("normal");g.pause();const before=JSON.stringify(g.frame());g.drop();g.turn();g.step(true);g.move(1);assert.equal(JSON.stringify(g.frame()),before);g.resume();assert.equal(g.status,"playing");});
test("blocked spawn ends the game",()=>{const g=new Game().reset("normal");g.board[0].fill(1);g.spawn();assert.equal(g.status,"over");assert.equal(g.drop(),false);assert.doesNotThrow(()=>g.frame());});
test("random simulated games retain valid grid",()=>{let seed=123456;const rng=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296;};for(let k=0;k<100;k++){const g=new Game(rng).reset("normal");for(let t=0;t<500&&g.status==="playing";t++){const fn=Math.floor(rng()*5);if(fn===0)g.move(-1);if(fn===1)g.move(1);if(fn===2)g.turn();if(fn===3)g.step(false);if(fn===4)g.drop();assert.equal(g.board.length,ROWS);assert(g.board.every(r=>r.length===COLS&&r.every(v=>Number.isInteger(v)&&v>=0&&v<=8)));assert(g.score>=0);assert.doesNotThrow(()=>g.frame());}}});
console.log(passes+" tests passed.");

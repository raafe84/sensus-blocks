/* Sensus Blocks — original falling-piece puzzle. ES5, usable from Qt Quick JS. */
var COLS = 8, ROWS = 15;
var PALETTE = ["#162331","#75ddcb","#f9bf69","#9fa6ff","#ef8c94","#76aef8","#b8df79","#db9cdd","#ebd58a"];
var SHAPES = [
    [[0,0],[1,0]],
    [[0,0],[0,1],[1,1]],
    [[0,0],[1,0],[2,0]],
    [[0,0],[1,0],[1,1],[1,2],[2,2]],
    [[1,0],[0,1],[1,1],[2,1],[1,2]],
    [[0,0],[1,0],[0,1],[1,1]],
    [[0,0],[1,0],[2,0],[0,1],[2,1]],
    [[0,0],[1,0],[2,0],[2,1]]
];
var MODES = {easy:{base:1150,name:"Spokojny"},normal:{base:760,name:"Klasyczny"},hard:{base:470,name:"Szybki"}};
function blankRow(){var r=[];for(var x=0;x<COLS;x++)r.push(0);return r;}
function cloneCells(c){return c.map(function(p){return [p[0],p[1]];});}
function normalize(c){var mx=Infinity,my=Infinity;for(var i=0;i<c.length;i++){mx=Math.min(mx,c[i][0]);my=Math.min(my,c[i][1]);}return c.map(function(p){return [p[0]-mx,p[1]-my];});}
function bounds(c){var w=0,h=0;for(var i=0;i<c.length;i++){w=Math.max(w,c[i][0]+1);h=Math.max(h,c[i][1]+1);}return [w,h];}
function rotate(c){return normalize(c.map(function(p){return [-p[1],p[0]];}));}
function Game(rng){this.rng=rng||Math.random;this.reset("normal");this.status="ready";}
Game.prototype.reset=function(mode){
    this.mode=MODES[mode]?mode:"normal";this.board=[];for(var y=0;y<ROWS;y++)this.board.push(blankRow());
    this.bag=[];this.score=0;this.lines=0;this.level=1;this.streak=0;this.bestStreak=0;this.lastClear=0;this.pieces=0;this.status="playing";this.next=this.draw();this.spawn();return this;
};
Game.prototype.draw=function(){
    if(!this.bag.length){for(var i=0;i<SHAPES.length;i++)this.bag.push(i);
        for(var j=this.bag.length-1;j>0;j--){var k=Math.floor(Math.max(0,Math.min(0.999999,this.rng()))*(j+1));var t=this.bag[j];this.bag[j]=this.bag[k];this.bag[k]=t;}}
    return this.bag.pop();
};
Game.prototype.fits=function(c,x,y){
    for(var i=0;i<c.length;i++){var bx=x+c[i][0],by=y+c[i][1];if(bx<0||bx>=COLS||by<0||by>=ROWS||this.board[by][bx])return false;}return true;
};
Game.prototype.spawn=function(){
    var id=this.next;this.next=this.draw();var c=cloneCells(SHAPES[id]);this.active={id:id,cells:c,x:Math.floor((COLS-bounds(c)[0])/2),y:0};
    if(!this.fits(c,this.active.x,0))this.status="over";
};
Game.prototype.move=function(dx){if(this.status!=="playing"||(dx!==-1&&dx!==1))return false;var p=this.active;if(!this.fits(p.cells,p.x+dx,p.y))return false;p.x+=dx;return true;};
Game.prototype.turn=function(){if(this.status!=="playing")return false;var p=this.active,c=rotate(p.cells),kicks=[0,-1,1,-2,2];for(var i=0;i<kicks.length;i++){if(this.fits(c,p.x+kicks[i],p.y)){p.cells=c;p.x+=kicks[i];return true;}}return false;};
Game.prototype.ghostY=function(){var p=this.active,y=p.y;if(this.status==="over")return y;while(this.fits(p.cells,p.x,y+1))y++;return y;};
Game.prototype.step=function(soft){if(this.status!=="playing")return false;var p=this.active;if(this.fits(p.cells,p.x,p.y+1)){p.y++;if(soft)this.score++;return true;}this.lock();return false;};
Game.prototype.drop=function(){if(this.status!=="playing")return false;var p=this.active,y=this.ghostY();this.score+=(y-p.y)*2;p.y=y;this.lock();return true;};
Game.prototype.lock=function(){
    var p=this.active;if(!this.fits(p.cells,p.x,p.y)){this.status="over";return;}
    for(var i=0;i<p.cells.length;i++)this.board[p.y+p.cells[i][1]][p.x+p.cells[i][0]]=p.id+1;
    this.pieces++;var kept=[],cleared=0;for(var y=0;y<ROWS;y++){if(this.board[y].every(function(v){return v!==0;}))cleared++;else kept.push(this.board[y]);}
    while(kept.length<ROWS)kept.unshift(blankRow());this.board=kept;this.lastClear=cleared;
    if(cleared){this.streak++;this.bestStreak=Math.max(this.streak,this.bestStreak);this.score+=(70*cleared*cleared+25*(this.streak-1))*this.level;this.lines+=cleared;this.level=1+Math.floor(this.lines/6);}else this.streak=0;
    this.spawn();
};
Game.prototype.pause=function(){if(this.status==="playing")this.status="paused";};
Game.prototype.resume=function(){if(this.status==="paused")this.status="playing";};
Game.prototype.toggle=function(){if(this.status==="playing")this.pause();else this.resume();};
Game.prototype.interval=function(){return Math.max(130,Math.round(MODES[this.mode].base*Math.pow(0.86,this.level-1)));};
Game.prototype.frame=function(){
    var cells=this.board.map(function(r){return r.slice();}),ghost=[],p=this.active;
    if(this.status!=="over"){var gy=this.ghostY();if(gy>p.y){for(var i=0;i<p.cells.length;i++)ghost.push([p.x+p.cells[i][0],gy+p.cells[i][1]]);}
        for(var j=0;j<p.cells.length;j++)cells[p.y+p.cells[j][1]][p.x+p.cells[j][0]]=p.id+1;}
    return {board:cells,ghost:ghost,next:cloneCells(SHAPES[this.next]),nextColor:PALETTE[this.next+1],status:this.status,mode:this.mode,score:this.score,level:this.level,lines:this.lines,streak:this.streak,bestStreak:this.bestStreak,lastClear:this.lastClear,pieces:this.pieces};
};
if(typeof module!=="undefined"&&module.exports)module.exports={Game:Game,COLS:COLS,ROWS:ROWS,PALETTE:PALETTE,SHAPES:SHAPES,MODES:MODES,bounds:bounds,rotate:rotate};

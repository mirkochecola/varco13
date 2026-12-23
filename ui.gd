extends Control
var g
var portraits=[]
var icons=[]
func _ready():
	for k in 4:portraits.append(load("res://assets/kit"+str(k)+".png"))
	for k in 9:icons.append(load("res://assets/icon"+str(0 if k==1 else k)+".png"))
var sel=0
var squad=false
var chosen=0
var route=[[],[]]
var next_gps=[0.,0.]
var font=preload("res://assets/BarlowCondensed-Bold.ttf")
var mono=preload("res://assets/IBMPlexMono-Medium.ttf")
var sans=preload("res://assets/SourceSans3.ttf")
const PAPER=Color("f1efe6")
const DIM=Color("b1c6c8")
const FIRE=Color("ff6439")
const INK=Color("0a1419")
const TEAL=Color("80e4d8")
const AMBER=Color("ffc468")
func box(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),c)
func txt(x,y,s,h=17,c=PAPER,f=0,align=0):
	var face=[mono,font,sans][f]
	var p=Vector2(x-face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x*align*.5,y)
	draw_string(face,p+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,h,Color(0,0,0,.68))
	draw_string(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,h,c)
func options():
	match g.mode:
		"menu":return ["DUE GIOCATORI","GIOCATORE SINGOLO","OPERATORI","IMPOSTAZIONI","COMANDI","BODYCAM    "+("DINAMICA" if g.shake else "STABILE"),"ESCI"]
		"paused":return ["RIPRENDI","IMPOSTAZIONI","COMANDI","BODYCAM    "+("DINAMICA" if g.shake else "STABILE"),"ABBANDONA"]
		_:return ["RIPROVA","MENU PRINCIPALE"]
func act(val,pad):
	match val:
		"DUE GIOCATORI":g.start(2)
		"GIOCATORE SINGOLO":g.start(1,pad)
		"RIPRENDI":g.pause(false)
		"ESCI":get_tree().quit()
		"RIPROVA":g.start(g.players.size(),pad)
		"MENU PRINCIPALE","ABBANDONA":g.reset_menu()
		"COMANDI":g.help=true
		"OPERATORI":squad=true;chosen=0
		"IMPOSTAZIONI":g.settings.open=true
		_:g.shake=not g.shake;g.save_record()
func select_skin(index):
	var picks=g.settings.choices
	if picks[1-chosen]==index:picks[1-chosen]=picks[chosen]
	picks[chosen]=index
	g.save_record()
func handle(ev,k,b):
	if g.settings.open:g.settings.handle(ev,k,b);return
	var click=ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT
	var ok=k in [KEY_ENTER,KEY_SPACE] or b==JOY_BUTTON_A
	if squad:
		if ok or k==KEY_ESCAPE or b==JOY_BUTTON_B:squad=false;return
		if b in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN] or k in [KEY_UP,KEY_DOWN,KEY_TAB]:chosen=1-chosen
		if k==KEY_LEFT or b==JOY_BUTTON_DPAD_LEFT:select_skin(posmod(g.settings.choices[chosen]-1,4))
		if k==KEY_RIGHT or b==JOY_BUTTON_DPAD_RIGHT:select_skin((g.settings.choices[chosen]+1)%4)
		if click:
			if ev.position.y>=699 or ev.position.y<=100:squad=false;return
			for i in 2:
				for j in 4:
					if Rect2(86+j*320,209+i*208,304,145).has_point(ev.position):chosen=i;select_skin(j)
		return
	if g.help:
		if click or ok or b==JOY_BUTTON_B or k==KEY_ESCAPE:g.help=false
		return
	if k==KEY_ESCAPE or b in [JOY_BUTTON_START,JOY_BUTTON_B]:
		if g.mode=="paused":g.pause(false)
		elif g.mode!="menu":g.reset_menu()
		return
	var arr=options()
	if k==KEY_UP or b==JOY_BUTTON_DPAD_UP:sel=posmod(sel-1,arr.size())
	if k==KEY_DOWN or b==JOY_BUTTON_DPAD_DOWN:sel=(sel+1)%arr.size()
	if ev is InputEventMouseMotion or click:
		for i in arr.size():
			if Rect2(86,331+50*i,421,44).has_point(ev.position):
				sel=i
				if click:act(arr[i],false)
				return
	if ok:act(arr[sel],b>=0)

func draw_menu():
	for k in 128:
		box(roundi(k*11.25),0,roundi((k+1)*11.25)-roundi(k*11.25),810,Color(.012,.036,.047,.05+.91*(1.-smoothstep(.1,.67,k/128.))))
	box(86,73,11,11,FIRE)
	txt(111,84,"ZONA DI ESCLUSIONE     /     02",16,DIM)
	txt(1350,84,"CHERNOBYL   •   DEPOSITO B3",17,PAPER,0,2)
	for i in 5:box(1280+i*16,100,11,5,TEAL if i<4 else DIM)
	if g.mode=="menu":
		txt(77,237,"VARCO",145,PAPER,1)
		txt(454,237,"13",145,FIRE,1)
		txt(89,287,"F R E Q U E N Z A    Z E R O",20,PAPER)
		txt(89,314,"Disattiva il reattore e raggiungi il SAS 02.",21,PAPER,1)
	else:
		var s={"dead":"SEGNALE PERSO","win":"ESTRAZIONE","paused":"IN PAUSA"}[g.mode]
		txt(82,221,s,85,TEAL if g.mode=="win" else PAPER,1)
		txt(89,272,"ONDATA %02d    /    %d UCCISIONI    /    %d PT"%[g.wave,g.killed,g.players[0].points]+("  /  %d PT"%g.players[1].points if g.players.size()>1 else ""))
		txt(89,314,("Recuperati %d oggetti."%g.picked if g.mode=="win" else ("Il contenuto degli zaini è andato perso." if g.mode=="dead" else g.goal())),23,DIM,2)
	var items=options()
	for i in items.size():
		var y=331+i*50
		var focus=i==sel
		box(86,y,421,44,FIRE if focus else Color(.035,.073,.091,.87))
		box(86,y,3,44,PAPER if focus else Color("506167"))
		txt(107,y+29,"%02d"%(i+1),16,PAPER if focus else DIM)
		txt(155,y+30,items[i],27,PAPER,1)
		if focus:txt(478,y+29,">",20)
	var n=Input.get_connected_joypads().size()
	txt(87,713,["Tastiera condivisa + mouse","Tastiera e mouse + controller","Due controller"][mini(2,n)],22,TEAL,2)
	txt(87,749,"↑ ↓   Seleziona     INVIO   Conferma     F11   Schermo intero",15,DIM)
	txt(1350,749,"RECORD   %02d     /     DEPOSITO   %02d"%( [g.best,g.stash[0].size()+g.stash[1].size()] ),16,DIM,0,2)
	if g.help:
		box(0,0,1440,810,Color("071015f8"))
		txt(95,102,"COMANDI  /  IMPOSTAZIONI INIZIALI",49,PAPER,1)
		var rows=[["AZIONE","ALFA","BRAVO","CONTROLLER"],["Movimento / visuale","WASD / mouse","Frecce / IJKL","Stick sinistro / destro"],["Spara / mira","Sinistro / destro","U / O","RT / LT"],["Usa / rianima 2 s","E","H","A"],["Ricarica / colpisci","R / V","P / M","X / stick destro"],["Corri / torcia","Maiusc / F","Y / N","LS / Su"],["Salta / abbassati / prono","Spazio / C / X","Invio / . / /","LB / B / Giù"],["Cambio / granata / flash","Q / G / T",", / 8 / 9","Y / RB / Destra"],["Zaino / naviga","Tab / WASD","B / frecce","View / croce"],["Usa / sposta / ruota","E / Q / R","H / U / P","A / X / Y"],["Lascia / ritira","G / Z","O / L","B / RB"]]
		for y in rows.size():
			for x in 4:txt(95+x*320,147+y*39,rows[y][x],23,TEAL if not y else PAPER,2)
		txt(95,635,"Portafogli separati. Alla porta, mira e interagisci per proporre il 50/50. Il compagno conferma sul posto.",23,AMBER,2)
		txt(95,677,"A terra puoi essere soccorso. Aprire lo zaino lascia la partita attiva. In due raggiungete insieme l’uscita.",22,DIM,2)
		txt(95,750,"ESC   /   INDIETRO",18)
func operators():
	box(0,0,1440,810,Color("071015f8"))
	txt(87,87,"OPERATORI    /    UNITÀ 13",52,PAPER,1)
	txt(1340,77,"ESC   INDIETRO",17,TEAL,0,2)
	for i in 2:
		var y=209+i*208
		txt(88,y-18,["ALFA   /   GIOCATORE 1","BRAVO   /   GIOCATORE 2"][i],21,AMBER if chosen==i else DIM)
		for j in 4:
			var x=86+j*320
			var active=g.settings.choices[i]==j
			var tint=g.OP.COLORS[j]
			box(x,y,304,145,tint.darkened(.57 if active else .84))
			box(x,y,304,4,AMBER if active else tint.darkened(.48))
			draw_texture_rect(portraits[j],Rect2(x+166,y+5,136,140),false,Color.WHITE if active else Color("b0bcbf"))
			txt(x+16,y+38,["RU","CN","JO","FR"][j]+"  /  0"+str(j+1),16,tint)
			txt(x+16,y+86,g.OP.NAMES[j],39,PAPER,1)
			txt(x+16,y+119,["RUSSO","CINESE","ARABO","FRANCESE"][j],16,AMBER if active else DIM)
			if active:txt(x+149,y+119,"✓",20,AMBER,2,2)
	txt(86,646,"Il primo operatore gioca anche in singolo. Ogni battuta segue il militare scelto.",24,DIM,2)
	txt(86,742,"↑ ↓    Giocatore        ← →    Operatore        INVIO    Conferma",18)
func _draw():
	if g.settings.open:g.settings.draw(self);return
	if squad:operators();return
	if g.mode!="active":
		draw_menu()
		return
	var h=810./g.players.size()
	for p in g.players:
		draw_set_transform(Vector2(0,p.slot*h))
		if p.bag.opened:inventory(p,h)
		else:hud(p,h)
	draw_set_transform(Vector2.ZERO)
	if g.players.size()>1:box(0,403,1440,4,INK)
func flat(v):return Vector2(v.x,v.z)
func gps(p,h,c,target):
	var half=56. if h<500 else 76.
	var origin=Vector2(27,24)
	var middle=origin+Vector2.ONE*half
	var bounds=Rect2(origin,Vector2.ONE*half*2.)
	var ratio=half/15.5
	var offset=middle-flat(p.position)*ratio
	draw_rect(bounds,Color("071619e4"))
	for i in range(-2,3):
		var r=i*half*.37
		draw_line(middle+Vector2(r,-half),middle+Vector2(r,half),Color("42757444"))
		draw_line(middle+Vector2(-half,r),middle+Vector2(half,r),Color("42757444"))
	for wall in g.map.blockers:
		var rect=Rect2(offset+wall.position*ratio,wall.size*ratio)
		if rect.intersects(bounds):draw_rect(rect.intersection(bounds),Color("476268"))
	var marker=flat(target)
	var dest=offset+marker*ratio
	var mark=dest.clamp(origin+Vector2.ONE*6.,bounds.end-Vector2.ONE*6.)
	if next_gps[p.slot]<=g.t:
		next_gps[p.slot]=g.t+.25
		route[p.slot]=g.map.grid.get_point_path(g.map.nearest_cell(p.position),g.map.nearest_cell(target))
	var last=middle
	for point in route[p.slot]:
		var next=offset+point*ratio
		if not bounds.has_point(next):break
		draw_line(last,next,Color("fbc369dd"),2.,true)
		last=next
	for i in [0,1,3,11,12,13,14,15,16,17,18,19,20,21,22]:
		var at=g.map.STOCK[i] if i<17 else g.fx.EXTRA[i-17]
		var xy=offset+flat(at)*ratio
		if bounds.grow(-4).has_point(xy):draw_circle(xy,2.4,TEAL)
	for e in g.mobs:
		if e.fallen:continue
		var point=offset+flat(e.position)*ratio
		if bounds.grow(-4).has_point(point):draw_circle(point,3.8 if e.boss else 2.2,FIRE)
	for q in g.players:
		if p==q:continue
		var dot_=(offset+flat(q.position)*ratio).clamp(origin+Vector2.ONE*3.,bounds.end-Vector2.ONE*3.)
		draw_circle(dot_,4.4,FIRE if q.downed else PAPER)
	draw_circle(mark,7.,INK)
	draw_polyline(PackedVector2Array([mark+Vector2.UP*6,mark+Vector2.RIGHT*6,mark+Vector2.DOWN*6,mark+Vector2.LEFT*6,mark+Vector2.UP*6]),AMBER,2.7,true)
	var tip=Vector2.UP.rotated(-p.yaw)
	draw_colored_polygon(PackedVector2Array([middle+tip*10,middle+tip.rotated(2.42)*7,middle-tip*3,middle+tip.rotated(-2.42)*7]),c)
	draw_rect(bounds,Color("afcfd1a0"),false,1.3)
	txt(middle.x,origin.y+14,"N",12,PAPER,0,1)
	var x=bounds.end.x+15
	txt(x,39,"GPS   /   "+g.map.region_name(p.position),15,c)
	txt(x,65,g.goal(),23,PAPER,1)
	var v=p.basis.inverse()*(target-p.position)
	var angle=atan2(v.x,-v.z)
	var arrow="↓" if absf(angle)>2.57 else ("↑" if absf(angle)<.3 else ("←" if angle<0 else "→"))
	txt(x,88,arrow+" %02d m    "%roundi(v.length())+("NBC  ON" if g.gear else "FASE %02d / 13"%(g.job+1)),15,AMBER)
	for i in 13:box(x+14*i,98,11,3,TEAL if i<g.job else (AMBER if i==g.job else Color("598288")))
	if g.job==1:txt(x,124,"  ›  ".join(g.code.map(func(n):return g.title(n))),14,DIM)
	if g.job==12 or g.job==5:
		box(x,115,180,4,INK)
		box(x,115,180*(g.final_hold/20. if g.job==12 else g.upload/18.),4,AMBER)
func perk(j,at,active):
	var col=g.fx.INK[j] if active else Color("92a6aa98")
	var poly=PackedVector2Array()
	for i in 7:poly.append(at+Vector2.UP.rotated(i*TAU/6.)*19)
	draw_colored_polygon(poly,Color("071117e3"))
	draw_polyline(poly,col,1.9,true)
	var paths=[[[ -8,-7,8,-7,7,3,0,10,-7,3,-8,-7],[0,-3,0,5]], [[-8,-7,-2,0,-8,7],[1,-7,7,0,1,7]],[[4,-10,-6,1,1,1,-4,10,7,-2,0,-2,4,-10]],[[-9,0,9,0],[0,-9,0,9]]][j]
	for path in paths:
		var points=PackedVector2Array()
		for i in range(0,path.size(),2):points.append(at+Vector2(path[i],path[i+1]))
		draw_polyline(points,col,2.6,true)
func hud(p,h):
	var c=TEAL if p.slot==0 else AMBER
	for i in 32:
		var col=Color(.012,.024,.026,.81*(1.-i/32.))
		box(0,3*i,1440,3.04,col)
		box(0,h-3*(i+1),1440,3.04,col)
	var target=g.marker()
	gps(p,h,c,target)
	box(596,0,248,53,Color("091419c5"))
	box(596,51,248,2,Color("c54c29"))
	txt(720,35,"ONDATA  %02d    /    "%g.wave+("TREGUA  %02d"%ceili(g.wait) if g.wait>0 else "%02d INFETTI"%(g.to_spawn+g.active_count())),23,PAPER,1,1)
	if int(g.t*2)%2==0:draw_circle(Vector2(1164,34),4.8,FIRE)
	txt(1180,40,"REC  %02d:%02d"%[int(g.played/60),int(g.played)%60],15)
	txt(1410,43,"%05d PT"%p.points,29,AMBER,1,2)
	if g.voices.mic.playing:
		txt(1410,70,"III  /  "+g.voices.speaking,15,c,0,2)
		if g.voices.speaking==p.label_name:
			var line=g.voices.CAPTIONS.get(int(g.voices.last),"")
			if not line.is_empty():
				var width=sans.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+32
				box(720-width*.5,h-84,width,28,Color("081013c8"))
				txt(720,h-64,line,19,PAPER,2,1)
	if g.players.size()>1:
		var mate=g.players[1-p.slot]
		if mate.downed:txt(720,82,"SOCCORRI "+mate.label_name+"    /    %d m"%roundi(p.position.distance_to(mate.position)),21,FIRE,1,1)
		elif g.split_offer:txt(720,82,"50/50   "+g.title(g.split_offer.door)+"   •   %d s"%ceili(g.split_offer.until-g.played),19,AMBER,1,1)
	if not p.downed:
		var mid=Vector2(720,h*.5)
		draw_circle(mid,2.4,FIRE if p.aim>.42 else PAPER)
		if p.hit>0.:
			for u in [-1,1]:
				for v in [-1,1]:
					var k=Vector2(u,v)
					draw_line(mid+k*5,mid+k*14,FIRE if p.confirm else PAPER,2.3,true)
		if p.hint!="":
			var w=maxf(310,font.get_string_size(p.hint,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+56.)
			box(720-w*.5,h*.5+54,w,37,Color("091114dd"))
			box(720-w*.5,h*.5+54,3,37,AMBER)
			txt(720,h*.5+80,p.hint,22,PAPER,1,1)
		if p.reloading>0:
			box(642,h*.5+32,156,3,INK)
			box(642,h*.5+32,156*(1.-p.reloading/p.reload_duration),3,c)
		elif p.ammo==0:txt(720,h*.5+34,"RICARICA",19,FIRE,1,1)
	else:
		txt(720,h*.46,"A TERRA",47,FIRE,1,1)
		txt(720,h*.46+34,"Attendi il compagno",21,PAPER,2,1)
		box(620,h*.46+54,p.rescue*100,4,c)
	txt(29,h-60,p.label_name+"   /   "+["IN PIEDI","BASSO","PRONO"][p.pose_id],14,c)
	txt(28,h-27,"+ %03d"%p.hp,33,FIRE if p.hp<35 else PAPER,1)
	txt(120,h-30,"%02d ARM"%p.bag.shield,15,DIM)
	box(30,h-17,175,5,INK)
	box(30,h-17,175.*p.hp/p.maxhp,5,c if p.hp>=35 else FIRE)
	for i in 4:perk(i,Vector2(244+i*41,h-35),[11,12,13,17][i] in p.perks)
	if p.bag.food<25 or p.bag.infection>72:txt(232,h-65,"CONTAGIO" if p.bag.infection>72 else "MANGIA",15,FIRE)
	txt(1409,h-62,p.GUNS[p.gun]+("  +" if p.upgraded else ""),18,c,0,2)
	txt(1322,h-15,"%02d"%p.ammo,50,PAPER if p.ammo>2 else FIRE,1,2)
	txt(1409,h-20,"/ %03d"%p.reserve,26,DIM,1,2)
	box(1260,h-75,2,56,c)
	txt(1238,h-53,"FRAG %d   STUN %d"%p.grenades,15,PAPER,0,2)
	var other=p.GUNS[p.weapons[1-p.slot_gun][0]] if p.weapons.size()>1 else "LIBERO"
	txt(1238,h-24,g.settings.key_for(p,"switch")+"   /   "+other,16,DIM,0,2)
	if p.display_time>0:txt(720,h-29,p.notice,20,AMBER,1,1)


func inventory(p,h):
	var b=p.bag
	var y=(h-400)*.5
	box(0,0,1440,h,Color("081013f4"))
	txt(42,y+51,p.label_name+"    /    ZAINO",33,PAPER,1)
	txt(433,y+50,"06 × 04",17,DIM)
	var origin=Vector2(40,y+71)
	for i in 24:
		var a=origin+Vector2(i%6,i/6)*Vector2(91,67)
		box(a.x,a.y,88,64,Color("172529"))
	for o in b.entries:
		var a=origin+Vector2(o.rect.position)*Vector2(91,67)
		var size_=Vector2(o.rect.size)*Vector2(91,67)-Vector2(3,3)
		var c=Color(b.COL[o.id])
		draw_rect(Rect2(a,size_),c.darkened(.84))
		var space=minf(size_.x,size_.y)*.95
		draw_texture_rect(icons[o.id],Rect2(a+size_*.5-Vector2.ONE*space*.5,Vector2.ONE*space),false)
		box(a.x,a.y,size_.x,18,Color(.02,.035,.038,.65))
		box(a.x,a.y,3,size_.y,c)
		txt(a.x+6,a.y+15,b.NAMES[o.id].to_upper(),13,c,1)
		txt(a.x+7,a.y+size_.y-5,"%d×%d"%[o.rect.size.x,o.rect.size.y],12,DIM)
	draw_rect(Rect2(origin+Vector2(b.cursor%6,b.cursor/6)*Vector2(91,67),Vector2(88,64)),FIRE if b.moving else PAPER,false,3)
	var o=b.cell(b.cursor)
	txt(637,y+50,"SPOSTAMENTO" if b.moving else ("CASSELLA LIBERA" if not o else b.NAMES[o.id].to_upper()),31,TEAL,1)
	if o:txt(637,y+85,b.DESC[o.id],22,PAPER,2)
	for i in 4:
		var value=[p.hp*100./p.maxhp,b.food,b.shield*100./55.,b.infection][i]
		txt(637,y+138+i*42,["Salute","Sazietà","Piastra","Contagio"][i],21,DIM,2)
		box(788,y+126+i*42,180,7,Color("354348"))
		box(788,y+126+i*42,1.8*value,7,FIRE if i==3 else TEAL)
		txt(987,y+138+i*42,"%02d%%"%int(value))
	var s=g.stash[p.slot]
	txt(1090,y+54,"DEPOSITO   /   %02d"%s.size(),24,PAPER,1)
	txt(1090,y+95,("Prossimo   "+b.NAMES[s[0]] if s.size() else "Nessun recupero"),20,DIM,2)
	txt(1090,y+133,"Ritiro solo nella prima ondata",19,DIM,2)
	txt(1090,y+207,"PARTITA ATTIVA",19,FIRE)
	txt(1090,y+248,"%d PT  /  %d uccisioni"%[p.points,p.kills],22,AMBER,2)
	if p.display_time>0:txt(637,y+319,p.notice,20,AMBER,1)
	txt(1367,y+320,g.settings.key_for(p,"bag")+"  /  CHIUDI",16,TEAL,0,2)
	txt(40,y+375,("WASD Muovi   E Usa   Q Sposta   R Ruota   G Lascia   Z Ritira" if p.slot==0 else "Frecce Muovi   H Usa   U Sposta   P Ruota   O Lascia   L Ritira") if p.device<0 else "Croce Muovi   A Usa   X Sposta   Y Ruota   B Lascia   RB Ritira",17)


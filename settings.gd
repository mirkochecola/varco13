extends RefCounted
const ACT=["fire","aim","use","reload","run","melee","switch","jump","crouch","prone","frag","stun","lamp","bag","forward","back","left","right","upview","downview","viewleft","viewright"]
const LABEL=["Fuoco","Mira","Interagisci / soccorri","Ricarica","Corri","Coltello","Cambia arma","Salta","Abbassati","Sdraiati","Granata","Stordente","Torcia","Zaino","Avanti","Indietro","Sinistra","Destra","Guarda in alto","Guarda in basso","Ruota a sinistra","Ruota a destra"]
const BASE=[[-1,-2,KEY_E,KEY_R,KEY_SHIFT,KEY_V,KEY_Q,KEY_SPACE,KEY_C,KEY_X,KEY_G,KEY_T,KEY_F,KEY_TAB,KEY_W,KEY_S,KEY_A,KEY_D],
[KEY_U,KEY_O,KEY_H,KEY_P,KEY_Y,KEY_M,KEY_COMMA,KEY_ENTER,KEY_PERIOD,KEY_SLASH,KEY_8,KEY_9,KEY_N,KEY_B,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_I,KEY_K,KEY_J,KEY_L],
[-2,-1,JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_LEFT_STICK,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_Y,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_B,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_BACK]]
const JOY=["A","B","X","Y","View","Guida","Start","LS","RS","LB","RB","Su","Giù","Sinistra","Destra"]
const FLAGS=["ALFA  /  MOUSE","BRAVO  /  TASTIERA","CONTROLLER"]
var sens=[100,100,100]
var bindings=BASE.duplicate(true)
var choices=[0,1]
var page=0
var row=0
var capture=false
var open=false
var g
var conflict=""
func load_cfg(c):
	for k in ["sens","bindings","choices"]:
		var a=c.get_value("controls",k,get(k))
		if a.size()==get(k).size():set(k,a.duplicate(true))
func store_cfg(c):
	for k in ["sens","bindings","choices"]:c.set_value("controls",k,get(k))
func index(p):return 2 if p.device>=0 else p.slot
func scale_look(p):return sens[index(p)]*.01
func caption(device,i):
	var code=bindings[device][i]
	if device==2:
		if code<0:return "LT" if code==-1 else "RT"
		return JOY[code] if code<JOY.size() else "Pad "+str(code)
	return OS.get_keycode_string(code) if code>=0 else "Mouse "+str(-code)
func key_for(p,action):
	return caption(index(p),ACT.find(action))
func read_input(p):
	var d=index(p)
	var a=bindings[d]
	var out={}
	for i in a.size():
		var k=a[i]
		var pressed
		if d==2:
			pressed=p.axis(JOY_AXIS_TRIGGER_LEFT if k==-1 else JOY_AXIS_TRIGGER_RIGHT)>.32 if k<0 else p.pad(k)
		else:pressed=Input.is_mouse_button_pressed(-k) if k<0 else p.key(k)
		out[ACT[i]]=pressed
	out.move=p.dead(Vector2(p.axis(JOY_AXIS_LEFT_X),p.axis(JOY_AXIS_LEFT_Y))) if d==2 else Vector2(int(out.right)-int(out.left),int(out.back)-int(out.forward))
	out.look=p.dead(Vector2(p.axis(JOY_AXIS_RIGHT_X),p.axis(JOY_AXIS_RIGHT_Y))) if d==2 else (Vector2.ZERO if d==0 else Vector2(int(out.viewright)-int(out.viewleft),int(out.downview)-int(out.upview)))
	out.look*=sens[d]*.01
	return out
func rebind(code):
	var a=bindings[page]
	var old=a[row-1]
	if page<2 and bindings[1-page].has(code):
		conflict="In uso dall’altro giocatore"
		return
	var idx=a.find(code)
	if idx!=-1:a[idx]=old
	a[row-1]=code
	capture=false
	conflict=""
	g.save_record()
func adjust(n):
	sens[page]=clampi(sens[page]+n*5,10,250)
	g.save_record()
func handle(ev,k,b):
	var click=ev is InputEventMouseButton and ev.pressed
	if capture:
		if k==KEY_ESCAPE or b==JOY_BUTTON_START:capture=false;conflict="";return
		if page<2:
			if click and ev.button_index not in [4,5]:rebind(-ev.button_index)
			elif k>0 and k!=KEY_F11:rebind(ev.physical_keycode if ev.physical_keycode else k)
		else:
			if b>=0:rebind(b)
			elif ev is InputEventJoypadMotion and ev.axis_value>.72 and ev.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:rebind(-1 if ev.axis==JOY_AXIS_TRIGGER_LEFT else -2)
		return
	if k==KEY_ESCAPE or b==JOY_BUTTON_B:open=false;return
	if k==KEY_TAB or b==JOY_BUTTON_RIGHT_SHOULDER:page=(page+1)%3;row=0
	if b==JOY_BUTTON_LEFT_SHOULDER:page=posmod(page-1,3);row=0
	if k==KEY_BACKSPACE or b==JOY_BUTTON_Y:reset()
	if k==KEY_LEFT or b==JOY_BUTTON_DPAD_LEFT:adjust(-1)
	if k==KEY_RIGHT or b==JOY_BUTTON_DPAD_RIGHT:adjust(1)
	if k==KEY_DOWN or b==JOY_BUTTON_DPAD_DOWN:row=(row+1)%(bindings[page].size()+1)
	if k==KEY_UP or b==JOY_BUTTON_DPAD_UP:row=posmod(row-1,bindings[page].size()+1)
	if (k==KEY_ENTER or b==JOY_BUTTON_A) and row>0:capture=true
	if click:
		var pos=ev.position
		if pos.y<100 and pos.x>1160:open=false
		elif pos.y>706 and pos.x>1050:reset()
		elif pos.y<156 and pos.y>=96:page=clampi(int((pos.x-90)/420),0,2);row=0
		elif pos.y>158 and pos.y<221:adjust(-1 if pos.x<730 else 1);row=0
		elif pos.y>=228 and pos.y<696:
			var id=int((pos.y-228)/42)+(11 if pos.x>720 else 0)
			if id<bindings[page].size():row=id+1;capture=true
func reset():
	bindings=BASE.duplicate(true)
	sens=[100,100,100]
	g.save_record()
func draw(u):
	u.box(0,0,1440,810,Color("071015fd"))
	u.txt(86,71,"IMPOSTAZIONI   /   COMANDI",43,u.PAPER,1)
	u.txt(1343,62,"ESC    INDIETRO",18,u.DIM,0,2)
	for i in 3:
		u.box(89+420*i,100,414,51,u.FIRE if page==i else Color("243238"))
		u.txt(297+420*i,135,FLAGS[i],24,u.PAPER,1,1)
	u.txt(107,201,"Sensibilità visuale",25,u.AMBER if not row else u.PAPER,1)
	u.txt(505,202,"−",27)
	u.box(566,191,320,4,u.DIM)
	u.draw_circle(Vector2(566+(sens[page]-10)/240.*320,193),8,u.FIRE)
	u.txt(920,202,"+",27)
	u.txt(1310,201,str(sens[page])+" %",23,u.AMBER,0,2)
	for i in bindings[page].size():
		var x=90+int(i/11)*640
		var y=228+(i%11)*42
		u.box(x,y,613,39,Color("783822") if i+1==row else Color("172328"))
		u.txt(x+17,y+27,LABEL[i],21,u.PAPER,2)
		u.txt(x+595,y+26,("Premi un tasto" if capture and i+1==row else caption(page,i)),17,u.TEAL,0,2)
	u.txt(90,745,conflict if conflict!="" else "Tab / RB  dispositivo     ← →  sensibilità     Invio / A  assegna",17,u.DIM)
	u.txt(1343,745,"Ripristina   /   Y",18,u.AMBER,0,2)


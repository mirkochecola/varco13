extends RefCounted
const NAMES=["Bende","Garza","Razione","Cartucce","Antidoto","Piastra","Fusibile","Dati","Kit medico"]
const DESC=["+35 salute","+20 salute","+50 sazietà","+40 alla riserva","Riduce il contagio di 60","Assorbe 55 danni","Sconto di 150 punti alla porta","Estrai per ottenere 250 punti","+90 salute"]
const DIMS=[Vector2i(1,1),Vector2i(1,2),Vector2i(2,1),Vector2i(2,1),Vector2i(1,1),Vector2i(2,2),Vector2i(1,1),Vector2i(2,2),Vector2i(2,2)]
const COL=["d5dfd9","69c7e9","e4ae60","b0bba7","80d7ac","a9abbc","ff9859","c2a4d5","ed7361"]
var owner
var opened=false
var cursor=0
var entries=[]

var food=85.
var infection=0.
var shield=0
var moving=null
var taken=false
func setup(actor):
	owner=actor
func issue_kit():
	for k in [0,1,2,3,4]:pickup(k)
func cell(i):
	for o in entries:
		if o.rect.has_point(Vector2i(i%6,i/6)):return o
	return null
func fits(rect,except=null):
	if not Rect2i(0,0,6,4).encloses(rect):return false
	for o in entries:
		if o!=except and o.rect.intersects(rect):return false
	return true
func pickup(id):
	if not owner.g.powered:return false
	for j in 2:
		var s=DIMS[id]
		if j:s=Vector2i(s.y,s.x)
		for i in 24:
			var r=Rect2i(Vector2i(i%6,i/6),s)
			if fits(r):
				entries.append({"id":id,"rect":r})
				return true
	return false
func tick(dt):
	
	food=maxf(0.,food-dt*.055)
	if infection>=100 or food<=0:
		if owner.hp>1 and int(owner.g.t/3.)!=int((owner.g.t-dt)/3.):owner.wound(2)
func find(id):
	for o in entries:
		if o.id==id:return o
	return null
func consume(o):
	if o==null:return
	var p=owner
	match o.id:
		0,8:
			if p.hp>=p.maxhp:p.note("SALUTE AL MASSIMO");return
			p.hp=mini(p.maxhp,p.hp+(35 if o.id==0 else 90))
		1:p.hp=mini(p.maxhp,p.hp+20)
		2:food=minf(100.,food+50.)
		3:p.reserve+=40
		4:infection=maxf(0.,infection-60.)
		5:shield=55
		_:p.note(DESC[o.id]);return
	p.note(NAMES[o.id]+"  /  "+DESC[o.id])
	entries.erase(o)
	p.g.audio("bandage" if o.id in [0,1,8] else "loot",1.,-9)
	p.g.voices.tell(p,"food" if o.id==2 else "med")
func action(code):
	if owner.downed:return
	if code=="bag":
		opened=not opened
		moving=null
		return
	if not opened:return
	if not owner.g.powered:owner.note("RIPRISTINA LA CORRENTE");return
	var o=cell(cursor)
	match code:
		"left":cursor=(cursor+23)%24
		"right":cursor=(cursor+1)%24
		"up":cursor=(cursor+18)%24
		"down":cursor=(cursor+6)%24
		"use":
			if moving!=null:
				var r=Rect2i(Vector2i(cursor%6,cursor/6),moving.rect.size)
				if fits(r,moving):moving.rect=r;moving=null
				else:owner.note("SPAZIO OCCUPATO")
			else:consume(o)
		"move":moving=o if moving==null else null
		"rotate":
			if moving!=null:o=moving
			if o:
				var r=Rect2i(o.rect.position,Vector2i(o.rect.size.y,o.rect.size.x))
				if fits(r,o):o.rect=r
				else:owner.note("SPAZIO OCCUPATO")
		"drop":
			if o:
				owner.g.drop_item(owner.position,o.id)
				entries.erase(o)
				moving=null
		"stash":
			var stash=owner.g.stash[owner.slot]
			if owner.g.wave>1:owner.note("DEPOSITO CHIUSO DOPO L’ONDATA 1")
			elif stash.is_empty():owner.note("DEPOSITO VUOTO")
			elif pickup(stash[0]):
				stash.pop_front()
				owner.g.save_record()
				owner.note("RITIRATO DAL DEPOSITO")
			else:owner.note("ZAINO PIENO")


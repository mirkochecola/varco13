extends Node
var g
var mic=AudioStreamPlayer.new()
var score=AudioStreamPlayer.new()
var last=""
var speaking=""
var cooldown=0.
var timers={}
var tracks=[]
var banter=false
var enabled=true
var previous={}
# Italian captions, shortened to fit a single line in a split viewport.
const CAPTIONS={
0:"Ho bevuto una bottiglia di vodka e questi non mi mollano, accidenti!",
2:"Quel russo è sempre ubriaco.",3:"Quel russo è sempre ubriaco.",
4:"Preghiamo tutti insieme. Dio è grande!",5:"Vuoi un dattero?",6:"Ehi, Lin! Vuoi un dattero?",
7:"Ehi, prendi quell’arma!",
11:"Prima gli sparo, poi mi disinfetto le mani con la vodka.",
12:"Senza fatica non tiri fuori neanche un pesce dallo stagno.",
13:"Se hai paura dei lupi, non andare nel bosco.",
14:"Meglio avere cento amici che cento rubli.",
15:"Volevamo farlo meglio, ma è venuto come al solito.",
16:"Non è mai successo prima, eppure eccoci di nuovo.",
17:"Proprio quello che ci serviva. Anche un po’ di vodka non sarebbe male.",
18:"La vodka va bevuta in due casi, quando c’è da mangiare e quando non c’è.",
19:"Bevo vodka, dottore, ma non funziona!",
20:"Se c’è la vodka, non serve l’intelligenza.",
21:"La salute non si compra. Non risparmiare sulla vodka.",
22:"Se non entri nella tana della tigre, come puoi prendere i cuccioli?",
23:"Poter mangiare molto è una benedizione!",
24:"Il vecchio ha perso il cavallo. Chi può dire che sia una sfortuna?",
25:"Un caricatore vuoto fa molto rumore, ma zero buchi!",
26:"Boom! Questo vale almeno un brindisi!",
27:"Non colpirmi sul braccio buono, lo uso per alzare il bicchiere!",
28:"Più siete, meno devo prendere la mira! È matematica imperiale!",
29:"Indietro, sacchi di ossa! Assaggiate il piombo!",
30:"Non ho paura della morte. Ho superato il Sahara e le urla di tre suocere.",
31:"Fuori dai piedi! Qui comanda chi ha il fucile più grosso e il tè più caldo.",
32:"Preparatevi a ballare al ritmo della mia mitragliatrice!",
33:"Ho finito i colpi! Copritemi mentre ricarico!",
34:"Un fucile scarico è utile quanto un cammello senza gobbe nel deserto.",
35:"Finito il caricatore! Non muovetevi, brutti mostri, torno subito!",
36:"Dritto in mezzo agli occhi! Nemmeno mio nonno con la scimitarra!",
37:"Questo sì che è uno spettacolo! Meglio di una festa al suk!",
38:"Finalmente un po’ di potenza vera. Adesso sì che ragioniamo.",
39:"Mi hanno colpito! Tirami su prima che si freddi il tè!",
40:"Grazie, amico mio. Ti devo un favore e una cena con agnello arrosto.",
45:"Magnifique! Un colpo d’artista, dritto al cuore.",
46:"Au revoir, brutto mostro!",
47:"Ecco cosa succede quando si sottovaluta la finezza francese. Touché!",
48:"Il caricatore è vuoto! Anche i geni hanno bisogno di una pausa.",
49:"Voilà! Adesso sì che si ragiona! Questa potenza è pura poesia!",
50:"Non è un’annata pregiata, ma ha un retrogusto esplosivo.",
51:"Merci, amico mio.",52:"Voi bevete veleno puro. Il vino è cultura, raffinatezza, anima!",
53:"Mon Dieu! Avete osato sfiorare il mio volto! Questa me la pagherete!"
}
const CUES=[
{"rush":[0],"kill":[11],"wave":[12,13,16],"thanks":[14],"bad":[15],"loot":[17],"food":[18],"med":[19,21],"perk":[20]},
{"mate0":[2,3],"wave":[22,28],"food":[23],"bad":[24],"empty":[25],"head":[26],"hurt":[27],"rush":[29]},
{"boss":[4],"food":[5],"mate1":[6],"gift":[7],"wave":[30,32],"rush":[31],"empty":[34,35],"cover":[33],"head":[36],"blast":[37],"upgrade":[38],"down":[39],"thanks":[40]},
{"head":[46,47],"hurt":[53],"kill":[45,46,47],"empty":[48],"upgrade":[49],"perk":[50],"thanks":[51],"mate0":[52]}]

func init(game):
	g=game
	add_child(mic)
	add_child(score)
	score.volume_db=-33.
	mic.volume_db=-3.6
	tracks.resize(54)
	for profile in CUES:
		for group in profile.values():
			for i in group:tracks[i]=load("res://assets/radio/v%02d.ogg"%i)
func round_music(n):
	score.stream=load("res://assets/radio/score%d.wav"%((n-1)%5))
	score.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	score.stream.loop_end=roundi(score.stream.get_length()*score.stream.mix_rate)
	score.pitch_scale=1.+.014*((n-1)/5%7)
	score.play()
func start():
	mic.stop()
	cooldown=0.
	banter=false
	timers.clear()
func choose(p,trigger):
	var ids=CUES[p.skin].get(trigger,[])
	if trigger=="empty" and p.skin==2 and g.players.size()>1 and randf()<.47:ids=[33]
	if trigger=="upgrade" and ids.is_empty():ids=CUES[p.skin].get("loot",[])
	if trigger=="down" and g.players.size()==1:ids=[]
	if trigger in ["gift","thanks","cover"] and g.players.size()<2:ids=[]
	if trigger.begins_with("mate") and (g.players.size()<2 or g.players[1-p.slot].skin!=int(trigger.substr(4))):return []
	return ids
func tell(p,trigger,force=false):
	if not enabled or (not force and (mic.playing or cooldown>0 or timers.get(str(p.skin)+trigger,0)>g.played)):return
	var ids=choose(p,trigger)
	var sender=p.label_name
	if ids.is_empty():return
	var id=ids.pick_random()
	if ids.size()>1 and id==previous.get(trigger,-1):id=ids[(ids.find(id)+1)%ids.size()]
	previous[trigger]=id
	mic.stream=tracks[id]
	mic.play()
	speaking=sender
	last=str(id)
	timers[str(p.skin)+trigger]=g.played+37.
	cooldown=mic.stream.get_length()+3.6
func step(dt):
	cooldown-=dt
	if cooldown<=0 and not mic.playing:
		for p in g.players:
			if p.downed:continue
			var crowd=0
			for e in g.mobs:
				if not e.fallen and e.position.distance_squared_to(p.position)<56.:crowd+=1
			if crowd>=3:tell(p,"rush")
	if not banter and g.played>13. and g.players.size()==2 and cooldown<=0:
		for p in g.players:
			var trigger="mate"+str(g.players[1-p.slot].skin)
			if not choose(p,trigger).is_empty():tell(p,trigger);break
		banter=true
func silence():
	mic.stop()
	score.stop()


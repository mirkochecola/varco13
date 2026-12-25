# Varco 13 – Frequenza Zero | Migrazione UE5
Stato: analisi iniziale; nessuna build Unreal ancora compilata.
Origine: main, Godot 4.6, LEGGIMI.md, project.godot, main.gd, operator.gd, infected.gd.
## Architettura proposta
- C++ per regole di gioco e salvataggi; Blueprint per configurazione, animazioni e presentazione.
- GameMode per ciclo partita e missioni; GameState per ondate e stato condiviso; PlayerState per punti individuali; Character e componenti per movimento, inventario e combattimento.
- Enhanced Input e Local Players per cooperativa orizzontale; verificare separatamente doppia tastiera e controller, non garantiti dal template.
- AIController, NavMesh e animazioni per infetti; UMG per HUD individuale e menu; SaveGame per deposito e impostazioni.
- Mappe Godot costruite da script: esportare geometria e trasformazioni con un passaggio dedicato; conversione assi e metri/centimetri da verificare.
## Parità iniziale
- Ondate: 4+2*round infetti, più 3+round in cooperativa; massimo 12 attivi per spawn ordinari; boss ogni 5 ondate.
- Punti: 100 eliminazione, 150 testa, 500 boss. Porte 750/1250/1750/2500/5000. Acquisto condiviso entro 22 secondi.
- Missioni: radio Delta/Eco/Lima, Custode, nucleo e trasferimento 18 s, pompe, SAS, Prypiat, antenna, ospedale, NBC, reattore, evacuazione dopo almeno 5 ondate e difesa 20 s.
- Inventario 6x4, deposito persistente, quattro operatori, perk, cassa, dialoghi e controller.
## Profilo grafico iniziale
Hardware indicativo: Ryzen datato, Radeon 6 GB, RAM 16 GB. DX11/SM5 come candidato da verificare; niente ray tracing, Lumen o Nanite inizialmente; ombre tradizionali, illuminazione precalcolata e luci locali, texture 1K/2K, editor qualità bassa/media. Profilare 1080p e split-screen separatamente. Nessuna promessa di FPS.
## Milestone
1. Progetto C++ minimo compilabile, input e stanza test.
2. Personaggio, infetti, ondate, punti e HUD.
3. Cooperativa locale e test dispositivi.
4. Missioni, porte, inventario e persistenza.
5. Importazione asset, mappe, animazioni, audio e licenze.
6. Rifinitura realistica e test prestazioni.
Non alterare main. Verificare licenze degli asset prima di distribuire. La versione UE esatta va verificata sul PC prima della compilazione.

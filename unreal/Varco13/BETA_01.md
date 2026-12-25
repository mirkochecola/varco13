# Beta 0.1 — Bunker B3
Stato: sorgenti prototipo, non compilati né collaudati.
1. Installare Unreal e toolchain C++ compatibile tramite Visual Studio Installer.
2. Scaricare ZIP del branch unreal-migration ed estrarlo in un percorso breve.
3. Aprire unreal/Varco13/Varco13.uproject, selezionare la versione installata e consentire la ricompilazione.
4. Se l'editor non apre Entry, creare File > New Level > Empty Level, salvare come BunkerBeta e impostare World Settings > GameMode Override > VarcoBunkerMode. Inserire Player Start a (0,0,110).
5. Play: un solo giocatore nelle impostazioni PIE; il GameMode crea il secondo local player. Tastiera/mouse Alfa, controller Bravo. Per solo, console open /Engine/Maps/Entry?Solo (oppure open BunkerBeta?Solo).
6. WASD, mouse, LMB fuoco, RMB mira, R ricarica, E interagisci, Q cambia arma, F torcia, Shift corsa, Space salto. Controller: stick, RT fuoco, LT mira, X ricarica, B interagisci, Y cambia arma, A salto, LS corsa, D-pad su torcia.
7. Se gli infetti non navigano, aggiungere NavMeshBoundsVolume al livello; il prototipo dispone anche di inseguimento diretto.
8. In caso di errore inviare il primo errore di compilazione dal log Saved/Logs oppure output Visual Studio. Non modificare il progetto Godot.

# Deposito B3: dati recuperati
Coordinate Godot in metri, da convertire in Unreal cm con mapping proposto X=-Z*100, Y=X*100, Z=Y*100. Verificare orientamento mesh e rotazioni.
Spawn iniziale (0,0.05,13.4); otto spawn iniziali da depot.gd; radio (5.4,0,10.65), munizioni (-5.4,0,10.65), quadro 13 (-3.85,0,-7.2), SAS (-3.7,0,-15.08).
Porte: 750,1250,1750,2500,5000. Cassa 950. HUD provvisorio attivo selezionando VarcoDepotMode come GameMode Override nell'arena. VarcoGate espone Purchase a Blueprint; input E e acquisto condiviso provvisorio presenti. Non è ancora una ricostruzione geometrica del deposito.
Per la navigazione aggiungere un NavMeshBoundsVolume che copra i corridoi e le porte. La ricerca percorso usa NavMesh quando disponibile; in assenza torna all'inseguimento diretto. Verificare rigenerazione dopo apertura porte.

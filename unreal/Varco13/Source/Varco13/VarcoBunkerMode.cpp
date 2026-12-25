#include "VarcoBunkerMode.h"
#include "VarcoHUD.h"
#include "VarcoOperator.h"
#include "GameFramework/PlayerController.h"
#include "VarcoWallWeapon.h"
#include "VarcoFusionStation.h"
#include "VarcoHazardZone.h"
#include "VarcoNBCStation.h"
#include "VarcoMission.h"
#include "VarcoMissionStation.h"
#include "VarcoGate.h"
#include "VarcoPowerSwitch.h"
#include "VarcoPerkMachine.h"
#include "VarcoMysteryBox.h"
#include "VarcoWaveDirector.h"
#include "VarcoChaser.h"
#include "Engine/World.h"
#include "Engine/GameInstance.h"
#include "Engine/StaticMeshActor.h"
#include "Engine/StaticMesh.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "Materials/MaterialInterface.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/PointLight.h"
#include "Components/PointLightComponent.h"
#include "GameFramework/PlayerStart.h"
#include "Kismet/GameplayStatics.h"
AVarcoBunkerMode::AVarcoBunkerMode(){HUDClass=AVarcoHUD::StaticClass();}
void AVarcoBunkerMode::BeginPlay(){
 Super::BeginPlay();
 // Imported Kino test level: use editor-placed starts, never generate bunker geometry.
 if(GetWorld()->GetMapName().Contains(TEXT("Kino_Test"))){
  TArray<AActor*> Starts;
  UGameplayStatics::GetAllActorsOfClass(this,APlayerStart::StaticClass(),Starts);
  AActor* Start=nullptr;
  TArray<AActor*> EnemyStarts;
  for(AActor* A:Starts){
   if(A->ActorHasTag(FName(TEXT("ZombieSpawn"))))EnemyStarts.Add(A);
   else if(!Start || A->ActorHasTag(FName(TEXT("KinoPlayer"))))Start=A;
  }
  if(!Start || EnemyStarts.Num()==0){UE_LOG(LogTemp,Warning,TEXT("Kino: place PlayerStart and ZombieSpawn tagged PlayerStarts"));return;}
  if(!UGameplayStatics::HasOption(OptionsString,TEXT("Solo")) && GetGameInstance()->GetNumLocalPlayers()<2)
   UGameplayStatics::CreatePlayer(this,1,true);
  for(int32 I=0;I<GetGameInstance()->GetNumLocalPlayers();++I){
   auto* PC=UGameplayStatics::GetPlayerController(this,I);if(!PC)continue;
   const FVector Pos=Start->GetActorLocation()+Start->GetActorRightVector()*I*100.f;
   if(!PC->GetPawn()){if(auto* P=GetWorld()->SpawnActor<AVarcoOperator>(Pos,Start->GetActorRotation()))PC->Possess(P);}
   else PC->GetPawn()->SetActorLocationAndRotation(Pos,Start->GetActorRotation(),false,nullptr,ETeleportType::TeleportPhysics);
   PC->SetControlRotation(Start->GetActorRotation());
  }
  auto* D=GetWorld()->SpawnActor<AVarcoWaveDirector>();if(!D)return;
  D->EnemyClass=AVarcoChaser::StaticClass();D->bCoop=GetGameInstance()->GetNumLocalPlayers()>1;
  for(AActor* A:EnemyStarts)D->SpawnPoints.Add(A);
  D->StartWaves();return;
 }

 auto* Cube=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube"));if(!Cube)return;
 auto* BaseMaterial=LoadObject<UMaterialInterface>(nullptr,TEXT("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"));
 auto Block=[&](FVector P,FVector S,FLinearColor Tint=FLinearColor(.24f,.25f,.24f)){
 auto* A=GetWorld()->SpawnActor<AStaticMeshActor>(P,FRotator::ZeroRotator);
 if(A){auto* C=A->GetStaticMeshComponent();C->SetMobility(EComponentMobility::Movable);C->SetStaticMesh(Cube);C->SetWorldScale3D(S);C->SetCollisionProfileName(TEXT("BlockAll"));if(BaseMaterial){auto* M=UMaterialInstanceDynamic::Create(BaseMaterial,C);if(M){M->SetVectorParameterValue(TEXT("Color"),Tint);C->SetMaterial(0,M);}}}
 };
 auto Light=[&](FVector P,FLinearColor Color,float Intensity)->APointLight*{
 auto* A=GetWorld()->SpawnActor<APointLight>(P,FRotator::ZeroRotator);
 if(A)if(auto* C=A->FindComponentByClass<UPointLightComponent>()){C->SetMobility(EComponentMobility::Movable);C->SetLightColor(Color);C->SetIntensity(Intensity);C->SetAttenuationRadius(650);C->SetCastShadows(false);}return A;
 };
 // 60 x 40 m single-floor blockout; central corridor along X.
 // Upper floor split around a stairwell at the eastern corridor end.
 Block(FVector(-1200,0,-50),FVector(36,40,1));
 Block(FVector(1500,-1125,-50),FVector(18,17.5,1));
 Block(FVector(1500,1125,-50),FVector(18,17.5,1));
 Block(FVector(2700,0,-50),FVector(6,5,1));
 Block(FVector(2700,-1125,-50),FVector(6,17.5,1));
 Block(FVector(2700,1125,-50),FVector(6,17.5,1));
 // Lower containment level, 60 x 40 m, floor at -600 cm.
 Block(FVector(0,0,-650),FVector(60,40,1));
 for(float Y:{-2000.f,2000.f})Block(FVector(0,Y,-350),FVector(60,.3,5));
 for(float X:{-3000.f,3000.f})Block(FVector(X,0,-350),FVector(.3,40,5));
 // Traversable stairs, 30 steps of 20 cm rise, running along X.
 // Lower landing at X=600; upper landing at X=2400.
 // Opening extended below to provide head clearance.
 for(int32 N=0;N<30;++N){
 float X=630.f+60.f*N;
 float Top=-580.f+20.f*N;
 Block(FVector(X,0,Top-10),FVector(.6,2.4,.2));
 }
 for(float Y:{-350.f,350.f}){
 Block(FVector(-1500,Y,-350),FVector(30,.3,5));
 Block(FVector(1500,Y,-350),FVector(18,.3,5));
 }
 for(float X:{-1000.f,1000.f})for(float Y:{-1175.f,1175.f})Block(FVector(X,Y,-350),FVector(.3,16.5,5));
 for(float X:{-2200.f,0.f,2200.f})for(float Y:{-1300.f,1300.f}){
 Block(FVector(X,Y,-500),FVector(1.2,1.2,2),FLinearColor(.12f,.18f,.15f));
 Light(FVector(X,Y,-180),FLinearColor(.65f,.04f,.025f),160);
 }
 Light(FVector(1500,0,-180),FLinearColor(.8f,.13f,.04f),200);
 for(float Y:{-1300.f,1300.f}){
 auto* Z=GetWorld()->SpawnActor<AVarcoHazardZone>(FVector(-2200,Y,-350),FRotator::ZeroRotator);
 if(Z)Z->Exposure=Y<0?1.5f:2.5f;
 }
 GetWorld()->SpawnActor<AVarcoNBCStation>(FVector(-600,220,-505),FRotator::ZeroRotator);
 auto* Mission=GetWorld()->SpawnActor<AVarcoMission>();if(Mission){
 Mission->Initialize();
 auto Station=[&](FVector Pos,EVarcoObjective Stage,int32 Receiver=7){
 auto* S=GetWorld()->SpawnActor<AVarcoMissionStation>(Pos,FRotator::ZeroRotator);
 if(S){S->Mission=Mission;S->Stage=Stage;S->ReceiverId=Receiver;}
 };
 Station(FVector(-400,-220,60),EVarcoObjective::Radio);
 Station(FVector(-2000,-900,60),EVarcoObjective::Receivers,7);
 Station(FVector(0,-900,60),EVarcoObjective::Receivers,8);
 Station(FVector(2000,-900,60),EVarcoObjective::Receivers,9);
 Station(FVector(2500,220,60),EVarcoObjective::RecoverCore);
 Station(FVector(400,-220,60),EVarcoObjective::InsertCore);
 Station(FVector(400,220,60),EVarcoObjective::Upload);
 Mission->UploadLocation=FVector(400,220,60);
 Station(FVector(-1800,220,-540),EVarcoObjective::Pumps);
 Station(FVector(-2400,-220,60),EVarcoObjective::Antenna);
 Station(FVector(800,1000,60),EVarcoObjective::Hospital);
 Station(FVector(-400,220,-540),EVarcoObjective::NBC);
 Station(FVector(-2600,-220,-540),EVarcoObjective::Reactor);
 Station(Mission->EvacLocation,EVarcoObjective::Evacuation);
 }
 Block(FVector(0,0,350),FVector(60,40,1));
 for(float Y:{-2000.f,2000.f})Block(FVector(0,Y,150),FVector(60,.3,3));
 for(float X:{-3000.f,3000.f})Block(FVector(X,0,150),FVector(.3,40,3));
 // Corridor walls with 3 m door openings centered at X=-2000,0,2000.
 for(float Y:{-350.f,350.f}){
 for(float X:{-2575.f,-1000.f,1000.f,2575.f}){
 float Length=FMath::Abs(X)>2500?850.f:1700.f;
 Block(FVector(X,Y,150),FVector(Length/100.f,.3,3));
 }
 }
 for(float X:{-1000.f,1000.f})for(float Y:{-1175.f,1175.f})Block(FVector(X,Y,150),FVector(.3,16.5,3));
 // Structural columns, storage racks and industrial equipment; keep corridor clear.
 for(float X:{-2400.f,-1200.f,1200.f,2400.f})for(float Y:{-1850.f,1850.f}){
 Block(FVector(X,Y,150),FVector(.55,.55,3));
 Block(FVector(X,Y*.75f,45),FVector(1.5,.65,.9),FLinearColor(.16f,.19f,.15f));
 }
 for(float X:{-2500.f,-1500.f,1500.f,2500.f})for(float Y:{-300.f,300.f})
 Block(FVector(X,Y,285),FVector(8,.12,.12),FLinearColor(.25f,.12f,.07f));
 for(float Y:{-1550.f,1550.f})for(float X:{-700.f,700.f})
 Block(FVector(X,Y,65),FVector(.7,1.8,1.3),FLinearColor(.18f,.21f,.22f));
 int32 Prices[]={750,1250,1750,2500,5000};int32 I=0;
 for(float Y:{-350.f,350.f})for(float X:{-2000.f,0.f,2000.f}){
 if(I<5){auto* G=GetWorld()->SpawnActor<AVarcoGate>(FVector(X,Y,140),FRotator(0,90,0));if(G){G->Price=Prices[I];G->SetActorScale3D(FVector(.25,3,2.8));}++I;}
 }
 for(float X:{-2400.f,-1200.f,0.f,1200.f,2400.f})Light(FVector(X,0,260),FLinearColor(1,.08f,.03f),220);
 Light(FVector(0,200,260),FLinearColor(.65f,.75f,1),450);
 Light(FVector(-2000,-1100,260),FLinearColor(.55f,.65f,.8f),280);
 Light(FVector(2000,1100,260),FLinearColor(.7f,.85f,.65f),180);
 auto* Panel=GetWorld()->SpawnActor<AVarcoPowerSwitch>(FVector(2400,1600,130),FRotator::ZeroRotator);
 if(Panel)for(float X:{-2000.f,0.f,2000.f})for(float Y:{-1100.f,1100.f}){
 auto* L=Light(FVector(X,Y,260),FLinearColor(.65f,.72f,.8f),350);
 if(L){if(auto* C=L->FindComponentByClass<UPointLightComponent>())C->SetVisibility(false);Panel->PoweredLights.Add(L);}
 }
 auto* Fusion=GetWorld()->SpawnActor<AVarcoFusionStation>(FVector(-2100,180,-500),FRotator::ZeroRotator);if(Fusion)Fusion->Power=Panel;
 const int32 PerkIds[]={11,12,13,17,18,19,20,21};
 const FVector PerkPositions[]={FVector(-2000,-1750,90),FVector(0,-1750,90),FVector(2000,-1750,90),FVector(-2000,1750,90),FVector(-1400,-1750,90),FVector(600,-1750,90),FVector(1400,1750,90),FVector(-600,1750,90)};
 for(int32 N=0;N<8;++N){auto* M=GetWorld()->SpawnActor<AVarcoPerkMachine>(PerkPositions[N],FRotator::ZeroRotator);if(M){M->PerkId=PerkIds[N];M->Power=Panel;}}
 const int32 RackIds[]={6,1,2,0,3,4,5};const int32 RackPrices[]={500,1000,1250,1500,2000,2500,3500};
 for(int32 N=0;N<7;++N){auto* Rack=GetWorld()->SpawnActor<AVarcoWallWeapon>(FVector(-2400+800*N,N%2? -280:280,85),FRotator::ZeroRotator);if(Rack){Rack->WeaponId=RackIds[N];Rack->Price=RackPrices[N];}}
 GetWorld()->SpawnActor<AVarcoMysteryBox>(FVector(500,1000,40),FRotator::ZeroRotator);
 if(!UGameplayStatics::HasOption(OptionsString,TEXT("Solo"))&&GetGameInstance()->GetNumLocalPlayers()<2){
 GetWorld()->SpawnActor<APlayerStart>(FVector(200,0,110),FRotator::ZeroRotator);UGameplayStatics::CreatePlayer(this,1,true);
 }
 for(int32 Index=0;Index<GetGameInstance()->GetNumLocalPlayers();++Index){auto* PC=UGameplayStatics::GetPlayerController(this,Index);if(!PC)continue;const FVector Pos(-100.f+Index*200.f,0,110);if(!PC->GetPawn()){if(auto* Pawn=GetWorld()->SpawnActor<AVarcoOperator>(Pos,FRotator::ZeroRotator))PC->Possess(Pawn);}else PC->GetPawn()->SetActorLocation(Pos,false,nullptr,ETeleportType::TeleportPhysics);}
 auto* D=GetWorld()->SpawnActor<AVarcoWaveDirector>();if(!D)return;
 D->EnemyClass=AVarcoChaser::StaticClass();D->bCoop=GetGameInstance()->GetNumLocalPlayers()>1;
 for(float X:{-2600.f,2600.f})for(float Y:{-180.f,180.f}){
 auto* P=GetWorld()->SpawnActor<APlayerStart>(FVector(X,Y,100),FRotator::ZeroRotator);if(P)D->SpawnPoints.Add(P);
 }
 // Lower-level spawn markers are deferred until navigation is verified.
 D->StartWaves();
}
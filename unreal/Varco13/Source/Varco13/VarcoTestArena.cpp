#include "VarcoTestArena.h"
#include "VarcoWaveDirector.h"
#include "VarcoChaser.h"
#include "VarcoGate.h"
#include "VarcoMysteryBox.h"
#include "Components/SceneComponent.h"
#include "Engine/World.h"
#include "Kismet/GameplayStatics.h"
#include "GameFramework/PlayerStart.h"
#include "Engine/GameInstance.h"
#include "Kismet/GameplayStatics.h"
#include "Engine/StaticMeshActor.h"
#include "Engine/StaticMesh.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/PointLight.h"
#include "Components/PointLightComponent.h"
void AVarcoTestArena::BeginPlay(){
 Super::BeginPlay();
 UStaticMesh* Cube=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(!Cube)return;
 auto Block=[&](FVector Pos,FVector Scale){
 auto* A=GetWorld()->SpawnActor<AStaticMeshActor>(Pos,FRotator::ZeroRotator);
 if(!A)return;
 auto* C=A->GetStaticMeshComponent(); C->SetMobility(EComponentMobility::Movable); C->SetStaticMesh(Cube); C->SetWorldScale3D(Scale); C->SetCollisionProfileName(TEXT("BlockAll"));
 };
 Block(FVector(0,0,-50),FVector(24,24,1));
 Block(FVector(1200,0,150),FVector(1,24,3));Block(FVector(-1200,0,150),FVector(1,24,3));
 Block(FVector(0,1200,150),FVector(24,1,3));Block(FVector(0,-1200,150),FVector(24,1,3));
 auto* Light=GetWorld()->SpawnActor<APointLight>(FVector(0,0,270),FRotator::ZeroRotator);
 if(Light){Light->GetPointLightComponent()->SetMobility(EComponentMobility::Movable);Light->GetPointLightComponent()->SetIntensity(15000);Light->GetPointLightComponent()->SetAttenuationRadius(2400);}
 auto* Gate=GetWorld()->SpawnActor<AVarcoGate>(FVector(400,0,140),FRotator::ZeroRotator);
 if(Gate)Gate->Price=750;
 GetWorld()->SpawnActor<AVarcoMysteryBox>(FVector(-400,200,40),FRotator::ZeroRotator);
 auto* Director=GetWorld()->SpawnActor<AVarcoWaveDirector>();
 if(!Director)return;
 if(!UGameplayStatics::HasOption(OptionsString,TEXT("Solo")) && GetGameInstance()->GetNumLocalPlayers()<2){
 GetWorld()->SpawnActor<APlayerStart>(FVector(0,350,110),FRotator::ZeroRotator);
 UGameplayStatics::CreatePlayer(this,1,true);
 }
 Director->bCoop=GetGameInstance()->GetNumLocalPlayers()>1;
 Director->EnemyClass=AVarcoChaser::StaticClass();
 for(FVector P:{FVector(900,900,100),FVector(-900,900,100),FVector(900,-900,100),FVector(-900,-900,100)}){
 auto* Marker=GetWorld()->SpawnActor<AActor>(P,FRotator::ZeroRotator);
 if(Marker){auto* Root=NewObject<USceneComponent>(Marker);Marker->SetRootComponent(Root);Root->RegisterComponent();Marker->SetActorLocation(P);Director->SpawnPoints.Add(Marker);}
 }
 Director->StartWaves();
}
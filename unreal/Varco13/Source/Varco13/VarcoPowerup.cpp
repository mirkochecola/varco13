#include "VarcoPowerup.h"
#include "VarcoOperator.h"
#include "VarcoInfected.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "EngineUtils.h"
#include "Engine/World.h"
AVarcoPowerup::AVarcoPowerup(){
 PrimaryActorTick.bCanEverTick=true;PrimaryActorTick.TickInterval=.15f;
 auto* Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Pickup"));SetRootComponent(Mesh);
 Mesh->SetStaticMesh(LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Sphere.Sphere")));
 Mesh->SetRelativeScale3D(FVector(.35f));Mesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}
void AVarcoPowerup::BeginPlay(){Super::BeginPlay();SetLifeSpan(25.f);}
void AVarcoPowerup::Tick(float DeltaSeconds){
 Super::Tick(DeltaSeconds);
 AVarcoOperator* Collector=nullptr;
 for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It)if(!It->bDowned&&FVector::DistSquared(It->GetActorLocation(),GetActorLocation())<FMath::Square(110.f)){Collector=*It;break;}
 if(!Collector)return;
 if(Kind==3){TArray<TWeakObjectPtr<AVarcoInfected>> Targets;for(TActorIterator<AVarcoInfected> It(GetWorld());It;++It)if(!It->bBoss&&!It->bDead)Targets.Add(*It);for(auto& T:Targets)if(auto* E=T.Get())E->ReceiveShot(Collector,E->Health,false);}
 else for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It)It->ApplyPowerup(Kind);
 Destroy();
}

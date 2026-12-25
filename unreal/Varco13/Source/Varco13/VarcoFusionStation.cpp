#include "VarcoFusionStation.h"
#include "VarcoPowerSwitch.h"
#include "VarcoOperator.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
AVarcoFusionStation::AVarcoFusionStation(){
 auto* Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("FusionMesh"));SetRootComponent(Mesh);
 Mesh->SetStaticMesh(LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube")));
 Mesh->SetRelativeScale3D(FVector(1.2,1.2,2));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}
bool AVarcoFusionStation::Purchase(AVarcoOperator* Player){
 return IsValid(Player)&&IsValid(Power)&&Power->bPowered&&FVector::DistSquared(Player->GetActorLocation(),GetActorLocation())<=FMath::Square(300.f)&&Player->UpgradeWeapon();
}

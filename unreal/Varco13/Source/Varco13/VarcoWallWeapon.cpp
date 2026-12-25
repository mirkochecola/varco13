#include "VarcoWallWeapon.h"
#include "VarcoOperator.h"
#include "VarcoEconomy.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
AVarcoWallWeapon::AVarcoWallWeapon(){
 auto* Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Rack"));SetRootComponent(Mesh);
 Mesh->SetStaticMesh(LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube")));
 Mesh->SetRelativeScale3D(FVector(1.3,.35,1.5));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}
bool AVarcoWallWeapon::Purchase(AVarcoOperator* P){
 if(!IsValid(P)||P->bDowned||WeaponId<0||WeaponId>6||Price<=0||FVector::DistSquared(P->GetActorLocation(),GetActorLocation())>FMath::Square(300.f))return false;
 return P->BuyWallWeapon(WeaponId,Price);
}

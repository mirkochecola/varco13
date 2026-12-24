#include "VarcoNBCStation.h"
#include "VarcoOperator.h"
#include "VarcoSurvival.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AVarcoNBCStation::AVarcoNBCStation(){
 Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Locker"));SetRootComponent(Mesh);
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(Cube.Succeeded())Mesh->SetStaticMesh(Cube.Object);
 Mesh->SetRelativeScale3D(FVector(.6,.9,1.9));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}
bool AVarcoNBCStation::Equip(AVarcoOperator* P){
 if(!IsValid(P)||P->bDowned||!P->Survival||P->Survival->bNBC||FVector::DistSquared(P->GetActorLocation(),GetActorLocation())>FMath::Square(300.f))return false;
 P->Survival->bNBC=true;return true;
}
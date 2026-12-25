#include "VarcoMissionStation.h"
#include "VarcoOperator.h"
#include "VarcoSurvival.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AVarcoMissionStation::AVarcoMissionStation(){
 Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Terminal"));SetRootComponent(Mesh);
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(Cube.Succeeded())Mesh->SetStaticMesh(Cube.Object);
 Mesh->SetRelativeScale3D(FVector(.65,.8,1.2));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}
bool AVarcoMissionStation::Interact(AVarcoOperator* P){
 if(!IsValid(P)||P->bDowned||!IsValid(Mission)||Mission->Objective!=Stage||FVector::DistSquared(P->GetActorLocation(),GetActorLocation())>FMath::Square(300.f))return false;
 if(Stage==EVarcoObjective::Receivers)return Mission->Tune(ReceiverId);
 if(Stage==EVarcoObjective::NBC&&(!P->Survival||!P->Survival->bNBC))return false;
 if(Stage==EVarcoObjective::Evacuation){Mission->bEvacStarted=true;return true;}
 if(Stage==EVarcoObjective::Upload){Mission->bUploadStarted=true;return true;}
 return Mission->Advance(Stage);
}
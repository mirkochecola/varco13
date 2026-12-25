#include "VarcoPerkMachine.h"
#include "VarcoPowerSwitch.h"
#include "VarcoOperator.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AVarcoPerkMachine::AVarcoPerkMachine(){
 Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Machine"));SetRootComponent(Mesh);
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(Cube.Succeeded())Mesh->SetStaticMesh(Cube.Object);
 Mesh->SetRelativeScale3D(FVector(.65,.85,1.8));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}
bool AVarcoPerkMachine::Purchase(AVarcoOperator* Player){
 return IsValid(Player)&&IsValid(Power)&&Power->bPowered&&FVector::DistSquared(Player->GetActorLocation(),GetActorLocation())<=FMath::Square(300.f)&&Player->BuyPerk(PerkId);
}
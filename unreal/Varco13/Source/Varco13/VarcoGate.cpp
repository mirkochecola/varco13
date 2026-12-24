#include "VarcoGate.h"
#include "VarcoOperator.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AVarcoGate::AVarcoGate(){
 Door=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Door"));SetRootComponent(Door);
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(Cube.Succeeded())Door->SetStaticMesh(Cube.Object);
 Door->SetRelativeScale3D(FVector(.25,2.4,2.8));Door->SetCollisionProfileName(TEXT("BlockAll"));
}
bool AVarcoGate::Purchase(AVarcoOperator* Buyer){
 if(!IsValid(Buyer)||Buyer->bDowned||bOpen||Price<0||Buyer->Points<Price||FVector::DistSquared(Buyer->GetActorLocation(),GetActorLocation())>FMath::Square(250.f))return false;
 Buyer->Points-=Price;bOpen=true;Door->SetCollisionEnabled(ECollisionEnabled::NoCollision);Door->SetVisibility(false);return true;
}
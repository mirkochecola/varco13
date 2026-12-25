#include "VarcoGate.h"
#include "EngineUtils.h"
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
 if(!IsValid(Buyer)||Buyer->bDowned||bOpen||Price<0||FVector::DistSquared(Buyer->GetActorLocation(),GetActorLocation())>FMath::Square(250.f))return false;
 int32 Cost=Price;
 if(Buyer->Points<Cost){
 AVarcoOperator* Partner=nullptr;
 for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It){
 auto* P=*It;if(P!=Buyer&&!P->bDowned&&P->Points>=Cost-Buyer->Points&&FVector::DistSquared(P->GetActorLocation(),GetActorLocation())<=FMath::Square(250.f)){Partner=P;break;}
 }
 if(!Partner)return false;
 Partner->Points-=Cost-Buyer->Points;Buyer->Points=0;
 }else Buyer->Points-=Cost;
 bOpen=true;Door->SetCollisionEnabled(ECollisionEnabled::NoCollision);Door->SetVisibility(false);return true;
}
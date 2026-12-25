#include "VarcoHazardZone.h"
#include "Components/BoxComponent.h"
AVarcoHazardZone::AVarcoHazardZone(){
 Bounds=CreateDefaultSubobject<UBoxComponent>(TEXT("Bounds"));SetRootComponent(Bounds);
 Bounds->SetBoxExtent(FVector(600,600,240));
 Bounds->SetCollisionProfileName(TEXT("Trigger"));
 Bounds->SetGenerateOverlapEvents(true);
}
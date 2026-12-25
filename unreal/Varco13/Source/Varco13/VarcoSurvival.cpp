#include "VarcoSurvival.h"
#include "VarcoOperator.h"
#include "VarcoHazardZone.h"
#include "Engine/DamageEvents.h"
UVarcoSurvival::UVarcoSurvival(){PrimaryComponentTick.bCanEverTick=true;}
void UVarcoSurvival::TickComponent(float Delta,ELevelTick TickType,FActorComponentTickFunction* TickFunction){
 Super::TickComponent(Delta,TickType,TickFunction);
 auto* P=Cast<AVarcoOperator>(GetOwner());if(!P||P->bDowned)return;
 P->Food=FMath::Max(0.f,P->Food-Delta*.055f);
 float Rate=FMath::Max(0.f,ExposurePerSecond);
 TArray<AActor*> Zones;P->GetOverlappingActors(Zones,AVarcoHazardZone::StaticClass());
 for(auto* A:Zones)if(auto* Z=Cast<AVarcoHazardZone>(A))if(Z->bActive)Rate=FMath::Max(Rate,Z->Exposure);
 if(!bNBC)P->Infection=FMath::Clamp(P->Infection+Rate*Delta,0.f,100.f);
 if(P->Food<=0||P->Infection>=100){DamageClock+=Delta;if(DamageClock>=3.f){DamageClock-=3.f;if(P->Health>1)P->TakeDamage(FMath::Min(2.f,P->Health-1),FDamageEvent(),nullptr,nullptr);}}else DamageClock=0;
}
#pragma once
#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "VarcoSurvival.generated.h"
UCLASS(ClassGroup=(Varco),meta=(BlueprintSpawnableComponent))
class VARCO13_API UVarcoSurvival:public UActorComponent {
 GENERATED_BODY()
public:
 UVarcoSurvival();
 UPROPERTY(EditAnywhere,BlueprintReadWrite) bool bNBC=false;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) float ExposurePerSecond=0;
 virtual void TickComponent(float Delta,ELevelTick TickType,FActorComponentTickFunction* TickFunction) override;
private: float DamageClock=0;
};
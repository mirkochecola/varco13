#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoHazardZone.generated.h"
class UBoxComponent;
UCLASS()
class VARCO13_API AVarcoHazardZone:public AActor{
 GENERATED_BODY()
public:
 AVarcoHazardZone();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UBoxComponent> Bounds;
 UPROPERTY(EditAnywhere) float Exposure=1.5f;
 UPROPERTY(BlueprintReadWrite) bool bActive=true;
};
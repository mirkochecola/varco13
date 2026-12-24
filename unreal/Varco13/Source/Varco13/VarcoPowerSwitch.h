#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoPowerSwitch.generated.h"
class UStaticMeshComponent;
class APointLight;
UCLASS()
class VARCO13_API AVarcoPowerSwitch:public AActor{
 GENERATED_BODY()
public:
 AVarcoPowerSwitch();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Mesh;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) TArray<TObjectPtr<APointLight>> PoweredLights;
 UPROPERTY(BlueprintReadOnly) bool bPowered=false;
 UFUNCTION(BlueprintCallable) void Activate();
};